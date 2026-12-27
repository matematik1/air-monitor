import { searchMonth } from "./aviasales";
import { clientHash, isIpv6, networkOf } from "./client-id";
import {
  DAY_MS,
  type Deps,
  defaultDeps,
  type Env,
  LEASE_MAX_POLLS,
  LEASE_POLL_MS,
  MAX_AGE_HOURS,
  HOUR_MS,
  MIN_SALT_LENGTH,
  SITE_LIMIT_FACTOR,
  UPSTREAM_HOURLY_CAP,
  upstreamDailyCap,
} from "./config";
import { ApiError, errorResponse, jsonResponse } from "./http";
import {
  acquireLease,
  type CachedFares,
  clientQuotaWait,
  consumeClientQuota,
  deleteExpired,
  pausedFor,
  pauseUntil,
  readFreshFares,
  releaseLease,
  reserveUpstreamCalls,
  saveFares,
  secondsUntilNext,
} from "./store";
import { cacheKey, type FareQuery, parseFareQuery, utcDay } from "./validation";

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

  // Before any write: a full database must not take stored answers down too.
  const cached = await readFreshFares(env.DB, cacheKey(query), deps.now());
  if (cached !== null) return faresResponse(query, cached, true);

  const address = request.headers.get("CF-Connecting-IP") ?? "unknown";
  // One network must not use up the site by its refused requests, nor write
  // anything once the site is spent.
  const site = isIpv6(address) ? await clientHash(networkOf(address, 48), salt) : null;
  if (site !== null) refuseFor(await clientQuotaWait(env.DB, site, deps.now(), SITE_LIMIT_FACTOR));
  const network = await clientHash(networkOf(address), salt);
  refuseFor(await consumeClientQuota(env.DB, network, deps.now()));
  if (site !== null) refuseFor(await consumeClientQuota(env.DB, site, deps.now(), SITE_LIMIT_FACTOR));

  return await getFares(query, token, env, deps);
}

function refuseFor(retryAfter: number | null): void {
  if (retryAfter !== null) throw new ApiError("rate_limited", retryAfter);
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
  const paused = await pausedFor(env.DB, now);
  if (paused !== null) throw new ApiError("upstream_rate_limited", paused);
  const day = utcDay(now);
  const hour = `${day}T${new Date(now).toISOString().slice(11, 13)}`;
  if (!(await reserveUpstreamCalls(env.DB, 1, UPSTREAM_HOURLY_CAP, hour))) {
    throw new ApiError("quota_exhausted", secondsUntilNext(HOUR_MS, now));
  }
  if (!(await reserveUpstreamCalls(env.DB, 1, upstreamDailyCap(env), day))) {
    throw new ApiError("quota_exhausted", secondsUntilNext(DAY_MS, now));
  }
  let fares;
  try {
    fares = await searchMonth(query, token, deps);
  } catch (error) {
    if (error instanceof ApiError && error.code === "upstream_rate_limited") {
      // The source asked everyone behind this key to wait, not one search.
      await pauseUntil(env.DB, deps.now() + (error.retryAfterSeconds ?? 60) * 1000).catch(() => undefined);
    }
    throw error;
  }
  return { fetchedAt: deps.now(), faresJson: JSON.stringify(fares) };
}

/** The stored JSON is embedded as text, so prices are never parsed again. */
function faresResponse(query: FareQuery, month: CachedFares, cached: boolean): Response {
  const meta = JSON.stringify({
    source: "aviasales",
    fetchedAt: new Date(month.fetchedAt).toISOString(),
    cached,
    currency: query.currency.toUpperCase(),
    maxAgeHours: MAX_AGE_HOURS,
  });
  return jsonResponse(`${meta.slice(0, -1)},"fares":${month.faresJson}}`);
}
