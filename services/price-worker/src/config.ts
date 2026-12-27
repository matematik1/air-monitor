export interface Env {
  DB: D1Database;
  /** Secret. Absent until `wrangler secret put` has been run. */
  TRAVELPAYOUTS_TOKEN?: string;
  /** Secret. Absent until `wrangler secret put` has been run. */
  RATE_LIMIT_SALT?: string;
  UPSTREAM_DAILY_CAP?: number | string;
}

/** Replaceable side effects; production uses `defaultDeps`. */
export interface Deps {
  fetch: (url: string, init: RequestInit) => Promise<Response>;
  now: () => number;
  sleep: (ms: number) => Promise<void>;
  apiOrigin: string;
  upstreamTimeoutMs: number;
}

export const defaultDeps: Deps = {
  fetch: (url, init) => fetch(url, init),
  now: () => Date.now(),
  sleep: (ms) => new Promise((resolve) => setTimeout(resolve, ms)),
  apiOrigin: "https://api.travelpayouts.com",
  upstreamTimeoutMs: 12_000,
};

export const HOUR_MS = 3_600_000;
export const DAY_MS = 24 * HOUR_MS;

/** Short, so a search just made on the Aviasales site soon shows here too. */
export const CACHE_TTL_MS = 20 * 60_000;
/** Upstream keeps fares that travellers found within the last seven days. */
export const MAX_AGE_HOURS = 168;
/** The Aviasales site whose searches are preferred. */
export const MARKET = "ua";

export const CLIENT_HOURLY_LIMIT = 60;
export const CLIENT_DAILY_LIMIT = 400;
/** One subscriber may own a whole IPv6 /48; it gets this many /64 shares. */
export const SITE_LIMIT_FACTOR = 4;

export const DEFAULT_UPSTREAM_DAILY_CAP = 8_000;
/**
 * Keeps one bad hour from using up the day, and the stored answers of two
 * hours (the clean-up is hourly) well below the 500 MB of a free database.
 */
export const UPSTREAM_HOURLY_CAP = 1_000;
export const MAX_UPSTREAM_BODY_BYTES = 1_048_576;
/** Fares kept per month; a month of single dates needs 31. */
export const MAX_MONTH_FARES = 200;

/** Longer than the upstream timeout, so a lease outlives the call it protects. */
export const LEASE_MS = 15_000;
export const LEASE_POLL_MS = 1_000;
export const LEASE_MAX_POLLS = 10;

export const MIN_SALT_LENGTH = 16;

export function upstreamDailyCap(env: Env): number {
  const cap = Number(env.UPSTREAM_DAILY_CAP ?? DEFAULT_UPSTREAM_DAILY_CAP);
  return Number.isSafeInteger(cap) && cap >= 0 ? cap : DEFAULT_UPSTREAM_DAILY_CAP;
}
