import { type Deps, MAX_FARES, MAX_UPSTREAM_BODY_BYTES } from "./config";
import { type Fare, parseFares } from "./fares";
import { ApiError } from "./http";
import type { FareQuery } from "./validation";

const DEFAULT_RETRY_AFTER_SECONDS = 60;
const MAX_RETRY_AFTER_SECONDS = 3600;

export async function searchFares(query: FareQuery, token: string, deps: Deps): Promise<Fare[]> {
  const [items, latestItems] = await Promise.all([
    fetchItems("prices_for_dates", pricesParams(query), query, token, deps),
    // Only adds observation times, so its failure must not lose the fares.
    fetchItems("get_latest_prices", latestParams(query), query, token, deps).catch(() => []),
  ]);
  return parseFares(items, latestItems, query, deps.now());
}

function pricesParams(query: FareQuery): URLSearchParams {
  const params = new URLSearchParams({
    origin: query.origin,
    destination: query.destination,
    departure_at: query.depart,
  });
  if (query.returnDate !== null) params.set("return_at", query.returnDate);
  params.set("one_way", String(query.returnDate === null));
  params.set("direct", String(query.direct));
  params.set("currency", query.currency);
  params.set("sorting", "price");
  params.set("unique", "false");
  params.set("limit", String(MAX_FARES));
  params.set("page", "1");
  return params;
}

function latestParams(query: FareQuery): URLSearchParams {
  return new URLSearchParams({
    origin: query.origin,
    destination: query.destination,
    beginning_of_period: query.depart,
    period_type: "day",
    one_way: String(query.returnDate === null),
    currency: query.currency,
    sorting: "price",
    limit: "100",
    page: "1",
    show_to_affiliates: "false",
  });
}

async function fetchItems(
  method: string,
  params: URLSearchParams,
  query: FareQuery,
  token: string,
  deps: Deps,
): Promise<unknown[]> {
  const signal = AbortSignal.timeout(deps.upstreamTimeoutMs);
  let text: string;
  try {
    const response = await deps.fetch(`${deps.apiOrigin}/aviasales/v3/${method}?${params}`, {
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
