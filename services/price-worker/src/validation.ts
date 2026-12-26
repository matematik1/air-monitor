import { DAY_MS } from "./config";
import { ApiError } from "./http";

export interface FareQuery {
  origin: string;
  destination: string;
  depart: string;
  /** null means a one-way search. */
  returnDate: string | null;
  currency: "eur" | "usd";
  direct: boolean;
}

const ALLOWED_PARAMS = new Set([
  "origin",
  "destination",
  "depart",
  "return",
  "currency",
  "direct",
]);
const IATA = /^[A-Z]{3}$/;
const CALENDAR_DATE = /^\d{4}-\d{2}-\d{2}$/;
const MAX_DAYS_AHEAD = 366;

export function utcDay(epochMs: number): string {
  return new Date(epochMs).toISOString().slice(0, 10);
}

export function isCalendarDate(value: string): boolean {
  if (!CALENDAR_DATE.test(value)) return false;
  const epochMs = Date.parse(`${value}T00:00:00Z`);
  // Date.parse may roll 31 February over to March, hence the round trip.
  return !Number.isNaN(epochMs) && utcDay(epochMs) === value;
}

export function parseFareQuery(params: URLSearchParams, now: number): FareQuery {
  const values = new Map<string, string>();
  for (const [name, value] of params) {
    if (!ALLOWED_PARAMS.has(name) || values.has(name)) throw invalid();
    values.set(name, value);
  }

  const origin = values.get("origin") ?? "";
  const destination = values.get("destination") ?? "";
  if (!IATA.test(origin) || !IATA.test(destination) || origin === destination) throw invalid();

  // YYYY-MM-DD strings compare in calendar order.
  const depart = values.get("depart") ?? "";
  if (
    !isCalendarDate(depart) ||
    depart < utcDay(now - DAY_MS) ||
    depart > utcDay(now + MAX_DAYS_AHEAD * DAY_MS)
  ) {
    throw invalid();
  }

  const returnDate = values.get("return") ?? null;
  if (returnDate !== null) {
    const latest = utcDay(Date.parse(`${depart}T00:00:00Z`) + MAX_DAYS_AHEAD * DAY_MS);
    if (!isCalendarDate(returnDate) || returnDate < depart || returnDate > latest) throw invalid();
  }

  const currency = values.get("currency");
  if (currency !== "eur" && currency !== "usd") throw invalid();

  const direct = values.get("direct");
  if (direct !== undefined && direct !== "1") throw invalid();

  return { origin, destination, depart, returnDate, currency, direct: direct === "1" };
}

export function cacheKey(query: FareQuery): string {
  return [
    "v1",
    query.origin,
    query.destination,
    query.depart,
    query.returnDate ?? "-",
    query.currency,
    query.direct ? "direct" : "any",
  ].join("|");
}

function invalid(): ApiError {
  return new ApiError("invalid_request");
}
