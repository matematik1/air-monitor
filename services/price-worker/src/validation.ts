import { DAY_MS } from "./config";
import { ApiError } from "./http";
import { isKnownPlace } from "./places";

export interface FareQuery {
  origin: string;
  destination: string;
  /** YYYY-MM. */
  departMonth: string;
  /** YYYY-MM; null means a one-way search. */
  returnMonth: string | null;
  currency: "uah" | "eur" | "usd";
}

const ALLOWED_PARAMS = new Set([
  "origin",
  "destination",
  "depart",
  "return",
  "currency",
]);
const IATA = /^[A-Z]{3}$/;
const CALENDAR_DATE = /^\d{4}-\d{2}-\d{2}$/;
const CALENDAR_MONTH = /^\d{4}-(?:0[1-9]|1[0-2])$/;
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
  if (!isKnownPlace(origin) || !isKnownPlace(destination)) throw invalid();

  // YYYY-MM strings compare in calendar order.
  const departMonth = values.get("depart") ?? "";
  const first = utcDay(now - DAY_MS).slice(0, 7);
  const last = utcDay(now + MAX_DAYS_AHEAD * DAY_MS).slice(0, 7);
  if (!CALENDAR_MONTH.test(departMonth) || departMonth < first || departMonth > last) throw invalid();

  const returnMonth = values.get("return") ?? null;
  if (
    returnMonth !== null &&
    (!CALENDAR_MONTH.test(returnMonth) || returnMonth < departMonth || returnMonth > last)
  ) {
    throw invalid();
  }

  const currency = values.get("currency");
  if (currency !== "uah" && currency !== "eur" && currency !== "usd") throw invalid();

  return { origin, destination, departMonth, returnMonth, currency };
}

export function cacheKey(query: FareQuery): string {
  return [
    "v4",
    query.origin,
    query.destination,
    query.departMonth,
    query.returnMonth ?? "-",
    query.currency,
  ].join("|");
}

function invalid(): ApiError {
  return new ApiError("invalid_request");
}
