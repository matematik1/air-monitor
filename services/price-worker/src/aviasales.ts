import { type Deps, MARKET, MAX_MONTH_FARES, MAX_UPSTREAM_BODY_BYTES } from "./config";
import { type Fare, parseTickets } from "./fares";
import { ApiError } from "./http";
import type { FareQuery } from "./validation";

const DEFAULT_RETRY_AFTER_SECONDS = 60;
const MAX_RETRY_AFTER_SECONDS = 3600;

/**
 * All tickets of the requested month(s) that travellers really found.
 *
 * Do not add `month-matrix` or the calendar methods here: they fill the days
 * nobody searched for with estimates that look like prices (no agency, zero
 * duration, found exactly at midnight).
 */
export async function searchMonth(query: FareQuery, token: string, deps: Deps): Promise<Fare[]> {
  const items = await fetchItems("/aviasales/v3/prices_for_dates", ticketParams(query), query, token, deps);
  return parseTickets(items, query, deps.now());
}

function ticketParams(query: FareQuery): URLSearchParams {
  const params = new URLSearchParams({
    origin: query.origin,
    destination: query.destination,
    departure_at: query.departMonth,
  });
  if (query.returnMonth !== null) params.set("return_at", query.returnMonth);
  params.set("one_way", String(query.returnMonth === null));
  params.set("currency", query.currency);
  params.set("market", MARKET);
  params.set("sorting", "price");
  params.set("unique", "false");
  params.set("limit", String(MAX_MONTH_FARES));
  params.set("page", "1");
  return params;
}

async function fetchItems(
  path: string,
  params: URLSearchParams,
  query: FareQuery,
  token: string,
  deps: Deps,
): Promise<unknown[]> {
  const signal = AbortSignal.timeout(deps.upstreamTimeoutMs);
  let text: string;
  try {
    const response = await deps.fetch(`${deps.apiOrigin}${path}?${params}`, {
      method: "GET",
      headers: {
        "X-Access-Token": token,
        "Accept-Encoding": "gzip",
        Accept: "application/json",
      },
      redirect: "error",
      signal,
    });
    if (response.status === 429) {
      throw new ApiError(
        "upstream_rate_limited",
        parseRetryAfter(response.headers.get("Retry-After"), deps.now()),
      );
    }
    if (response.status !== 200) throw new ApiError("upstream_error");
    text = await readLimited(response);
  } catch (error) {
    if (error instanceof ApiError) throw error;
    // The original error may mention the URL, so it is replaced, not wrapped.
    throw new ApiError(signal.aborted ? "upstream_timeout" : "upstream_error");
  }

  const body = parseObject(text);
  if (body === null || body["success"] !== true || !Array.isArray(body["data"])) {
    throw new ApiError("upstream_error");
  }
  const items: unknown[] = body["data"];
  assertCurrency(body, query.currency);
  for (const item of items) assertCurrency(item, query.currency);
  return items;
}

function assertCurrency(source: unknown, requested: string): void {
  if (typeof source !== "object" || source === null || !("currency" in source)) return;
  const { currency } = source;
  if (currency === undefined || currency === null || currency === "") return;
  if (typeof currency !== "string" || currency.toLowerCase() !== requested) {
    throw new ApiError("currency_mismatch");
  }
}

/** Counts decoded bytes, so a small compressed body cannot expand without limit. */
async function readLimited(response: Response): Promise<string> {
  if (response.body === null) return "";
  const reader: ReadableStreamDefaultReader<Uint8Array> = response.body.getReader();
  const decoder = new TextDecoder();
  let size = 0;
  let text = "";
  for (;;) {
    const { done, value } = await reader.read();
    if (done) return text + decoder.decode();
    size += value.byteLength;
    if (size > MAX_UPSTREAM_BODY_BYTES) {
      await reader.cancel().catch(() => undefined);
      throw new ApiError("upstream_error");
    }
    text += decoder.decode(value, { stream: true });
  }
}

function parseObject(text: string): Record<string, unknown> | null {
  try {
    const value: unknown = JSON.parse(text);
    return typeof value === "object" && value !== null ? (value as Record<string, unknown>) : null;
  } catch {
    return null;
  }
}

/** Accepts both header forms: delta seconds and an HTTP date. */
function parseRetryAfter(value: string | null, now: number): number {
  if (value === null) return DEFAULT_RETRY_AFTER_SECONDS;
  const seconds = /^\d{1,9}$/.test(value.trim())
    ? Number(value)
    : Math.ceil((Date.parse(value) - now) / 1000);
  if (Number.isNaN(seconds)) return DEFAULT_RETRY_AFTER_SECONDS;
  return Math.min(Math.max(seconds, 1), MAX_RETRY_AFTER_SECONDS);
}
