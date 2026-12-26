import { searchFares } from "./aviasales";
import { clientHash } from "./client-id";
import {
  DAY_MS,
  type Deps,
  defaultDeps,
  type Env,
  LEASE_MAX_POLLS,
  LEASE_POLL_MS,
  MAX_AGE_HOURS,
  MIN_SALT_LENGTH,
  UPSTREAM_CALLS_PER_SEARCH,
  upstreamDailyCap,
} from "./config";
import { ApiError, errorResponse, jsonResponse } from "./http";
import {
  acquireLease,
  type CachedFares,
  consumeClientQuota,
  deleteExpired,
  readFreshFares,
  releaseLease,
  reserveUpstreamCalls,
  saveFares,
  secondsUntilNext,
} from "./store";
import { cacheKey, type FareQuery, parseFareQuery } from "./validation";

export interface PriceWorker {
  fetch(request: Request, env: Env): Promise<Response>;
  scheduled(controller: unknown, env: Env): Promise<void>;
}

export function createWorker(overrides: Partial<Deps> = {}): PriceWorker {
  const deps: Deps = { ...defaultDeps, ...overrides };
  return {
    async fetch(request, env) {
      try {
        return await route(request, env, deps);
      } catch (error) {
        const failure = error instanceof ApiError ? error : new ApiError("internal");
        // Only the code is logged: no URL, client address or upstream text.
        if (failure.code !== "invalid_request" && failure.code !== "not_found") {
          console.warn(JSON.stringify({ event: "request_failed", code: failure.code }));
        }
        return errorResponse(failure);
      }
    },
    async scheduled(_controller, env) {
      await deleteExpired(env.DB, deps.now());
    },
  };
}

async function route(request: Request, env: Env, deps: Deps): Promise<Response> {
  const url = new URL(request.url);
  if (url.pathname !== "/v1/health" && url.pathname !== "/v1/fares") {
    throw new ApiError("not_found");
  }
  if (request.method !== "GET") throw new ApiError("method_not_allowed");
  const token = env.TRAVELPAYOUTS_TOKEN?.trim() ?? "";
  if (url.pathname === "/v1/health") {
    return jsonResponse(
      JSON.stringify({ ok: true, source: "aviasales", configured: token !== "" }),
    );
  }

  const query = parseFareQuery(url.searchParams, deps.now());
  const salt = env.RATE_LIMIT_SALT?.trim() ?? "";
  if (token === "" || salt.length < MIN_SALT_LENGTH) throw new ApiError("not_configured");

  const client = await clientHash(request.headers.get("CF-Connecting-IP") ?? "unknown", salt);
  const retryAfter = await consumeClientQuota(env.DB, client, deps.now());
  if (retryAfter !== null) throw new ApiError("rate_limited", retryAfter);

  return await getFares(query, token, env, deps);
}

async function getFares(
  query: FareQuery,
  token: string,
  env: Env,
  deps: Deps,
): Promise<Response> {
  const key = cacheKey(query);
  for (let poll = 0; ; poll++) {
    const cached = await readFreshFares(env.DB, key, deps.now());
    if (cached !== null) return faresResponse(query, cached, true);
    // After the last poll the request stops waiting and fetches by itself.
    if (poll === LEASE_MAX_POLLS || (await acquireLease(env.DB, key, deps.now()))) break;
    await deps.sleep(LEASE_POLL_MS);
  }

  let fares: CachedFares;
  try {
    fares = await fetchFares(query, token, env, deps);
  } catch (error) {
    await releaseLease(env.DB, key).catch(() => undefined);
    throw error;
  }
  // A cache write failure costs a repeated upstream call later, not this answer.
  await saveFares(env.DB, key, fares).catch(() => {
    console.warn(JSON.stringify({ event: "cache_write_failed" }));
  });
  return faresResponse(query, fares, false);
}

async function fetchFares(
  query: FareQuery,
  token: string,
  env: Env,
  deps: Deps,
): Promise<CachedFares> {
  const now = deps.now();
  const cap = upstreamDailyCap(env);
  if (!(await reserveUpstreamCalls(env.DB, UPSTREAM_CALLS_PER_SEARCH, cap, now))) {
    throw new ApiError("quota_exhausted", secondsUntilNext(DAY_MS, now));
  }
  const fares = await searchFares(query, token, deps);
  return { fetchedAt: deps.now(), faresJson: JSON.stringify(fares) };
}

/** The stored JSON is embedded as text: parsing it again would only cost CPU time. */
function faresResponse(query: FareQuery, fares: CachedFares, cached: boolean): Response {
  const head = JSON.stringify({
    source: "aviasales",
    fetchedAt: new Date(fares.fetchedAt).toISOString(),
    cached,
    currency: query.currency.toUpperCase(),
    maxAgeHours: MAX_AGE_HOURS,
  });
  return jsonResponse(`${head.slice(0, -1)},"fares":${fares.faresJson}}`);
}
