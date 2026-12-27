import {
  CACHE_TTL_MS,
  CLIENT_DAILY_LIMIT,
  CLIENT_HOURLY_LIMIT,
  DAY_MS,
  HOUR_MS,
  LEASE_MS,
} from "./config";
import { utcDay } from "./validation";

export interface CachedFares {
  fetchedAt: number;
  faresJson: string;
}

/**
 * Counts the request and returns null, or returns the seconds to wait when the
 * client is over a limit. A refused request changes no row, so a client that
 * keeps retrying cannot use up the D1 write quota.
 */
export async function consumeClientQuota(
  db: D1Database,
  client: string,
  now: number,
  factor = 1,
): Promise<number | null> {
  const hourly = CLIENT_HOURLY_LIMIT * factor;
  const daily = CLIENT_DAILY_LIMIT * factor;
  const day = utcDay(now);
  const hour = Math.floor((now % DAY_MS) / HOUR_MS);
  const accepted = await db
    .prepare(
      `INSERT INTO client_usage (client_hash, day, hour, hour_count, day_count)
       VALUES (?1, ?2, ?3, 1, 1)
       ON CONFLICT (client_hash, day) DO UPDATE SET
         hour_count = CASE WHEN hour = excluded.hour THEN hour_count + 1 ELSE 1 END,
         hour = excluded.hour,
         day_count = day_count + 1
       WHERE day_count < ?4 AND (hour <> excluded.hour OR hour_count < ?5)
       RETURNING day_count`,
    )
    .bind(client, day, hour, daily, hourly)
    .first<{ day_count: number }>();
  if (accepted !== null) return null;
  return (await clientQuotaWait(db, client, now, factor)) ?? secondsUntilNext(HOUR_MS, now);
}

/** Seconds until a client whose quota is spent may ask again; changes nothing. */
export async function clientQuotaWait(
  db: D1Database,
  client: string,
  now: number,
  factor = 1,
): Promise<number | null> {
  const usage = await db
    .prepare("SELECT hour, hour_count, day_count FROM client_usage WHERE client_hash = ?1 AND day = ?2")
    .bind(client, utcDay(now))
    .first<{ hour: number; hour_count: number; day_count: number }>();
  if (usage === null) return null;
  if (usage.day_count >= CLIENT_DAILY_LIMIT * factor) return secondsUntilNext(DAY_MS, now);
  const isSpent =
    usage.hour === Math.floor((now % DAY_MS) / HOUR_MS) &&
    usage.hour_count >= CLIENT_HOURLY_LIMIT * factor;
  return isSpent ? secondsUntilNext(HOUR_MS, now) : null;
}

/**
 * Atomically reserves upstream calls in one period: a UTC day or, with its
 * hour, a part of it. False when the cap would be exceeded.
 */
export async function reserveUpstreamCalls(
  db: D1Database,
  calls: number,
  cap: number,
  period: string,
): Promise<boolean> {
  if (calls > cap) return false;
  const reserved = await db
    .prepare(
      `INSERT INTO upstream_usage (day, calls) VALUES (?1, ?2)
       ON CONFLICT (day) DO UPDATE SET calls = calls + excluded.calls
       WHERE calls + excluded.calls <= ?3
       RETURNING calls`,
    )
    .bind(period, calls, cap)
    .first<{ calls: number }>();
  return reserved !== null;
}

export async function readFreshFares(
  db: D1Database,
  key: string,
  now: number,
): Promise<CachedFares | null> {
  const row = await db
    .prepare(
      "SELECT fetched_at, fares_json FROM fare_cache WHERE cache_key = ?1 AND expires_at > ?2",
    )
    .bind(key, now)
    .first<{ fetched_at: number; fares_json: string }>();
  return row === null ? null : { fetchedAt: row.fetched_at, faresJson: row.fares_json };
}

/** True when this request should refresh the key; false when another one already is. */
export async function acquireLease(db: D1Database, key: string, now: number): Promise<boolean> {
  const row = await db
    .prepare(
      `INSERT INTO fare_cache (cache_key, lease_until) VALUES (?1, ?2)
       ON CONFLICT (cache_key) DO UPDATE SET lease_until = excluded.lease_until
       WHERE lease_until <= ?3 AND expires_at <= ?3
       RETURNING cache_key`,
    )
    .bind(key, now + LEASE_MS, now)
    .first();
  return row !== null;
}

export async function releaseLease(db: D1Database, key: string): Promise<void> {
  await db.prepare("UPDATE fare_cache SET lease_until = 0 WHERE cache_key = ?1").bind(key).run();
}

export async function saveFares(db: D1Database, key: string, fares: CachedFares): Promise<void> {
  await db
    .prepare(
      `INSERT INTO fare_cache (cache_key, fetched_at, expires_at, lease_until, fares_json)
       VALUES (?1, ?2, ?3, 0, ?4)
       ON CONFLICT (cache_key) DO UPDATE SET
         fetched_at = excluded.fetched_at,
         expires_at = excluded.expires_at,
         lease_until = 0,
         fares_json = excluded.fares_json`,
    )
    .bind(key, fares.fetchedAt, fares.fetchedAt + CACHE_TTL_MS, fares.faresJson)
    .run();
}

/** Row that pauses every search; its key cannot be a real search. */
const PAUSE_KEY = "pause";

/** Seconds until the source may be asked again; null when it may be now. */
export async function pausedFor(db: D1Database, now: number): Promise<number | null> {
  const row = await db
    .prepare("SELECT lease_until FROM fare_cache WHERE cache_key = ?1 AND lease_until > ?2")
    .bind(PAUSE_KEY, now)
    .first<{ lease_until: number }>();
  return row === null ? null : Math.ceil((row.lease_until - now) / 1000);
}

export async function pauseUntil(db: D1Database, until: number): Promise<void> {
  await db
    .prepare(
      `INSERT INTO fare_cache (cache_key, lease_until) VALUES (?1, ?2)
       ON CONFLICT (cache_key) DO UPDATE SET lease_until = MAX(lease_until, excluded.lease_until)`,
    )
    .bind(PAUSE_KEY, until)
    .run();
}

export async function deleteExpired(db: D1Database, now: number): Promise<void> {
  const lastExpiredDay = utcDay(now - 2 * DAY_MS);
  await db.batch([
    db.prepare("DELETE FROM fare_cache WHERE expires_at <= ?1 AND lease_until <= ?1").bind(now),
    db.prepare("DELETE FROM client_usage WHERE day <= ?1").bind(lastExpiredDay),
    db.prepare("DELETE FROM upstream_usage WHERE substr(day, 1, 10) <= ?1").bind(lastExpiredDay),
  ]);
}

/** Windows are aligned to UTC, as are the counters. */
export function secondsUntilNext(windowMs: number, now: number): number {
  return Math.ceil((windowMs - (now % windowMs)) / 1000);
}
