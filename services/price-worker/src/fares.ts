import { MAX_FARES } from "./config";
import { type FareQuery, isCalendarDate } from "./validation";

export interface Fare {
  originAirport: string;
  destinationAirport: string;
  price: string;
  airline: string;
  flightNumber: string | null;
  departureAt: string;
  returnAt: string | null;
  transfers: number;
  returnTransfers: number | null;
  durationMinutes: number | null;
  durationToMinutes: number | null;
  durationBackMinutes: number | null;
  foundAt: string | null;
  path: string | null;
}

type Item = Record<string, unknown>;

const AIRPORT = /^[A-Z]{3}$/;
const AIRLINE = /^[A-Z0-9]{2,3}$/;
const FLIGHT_NUMBER = /^[A-Z0-9]{1,8}$/i;
const PRICE = /^\d{1,8}(?:\.\d{1,2})?$/;
const TIMESTAMP = /^(\d{4}-\d{2}-\d{2})T\d{2}:\d{2}(?::\d{2}(?:\.\d{1,9})?)?(?:Z|[+-]\d{2}:\d{2})$/;
const UNSAFE_PATH_CHARS = /[\\\u0000-\u001f\u007f-\u009f\u2028\u2029]/;
const MAX_PATH_LENGTH = 1500;
const MAX_TRANSFERS = 10;
const MAX_DURATION_MINUTES = 20_000;
const CLOCK_SKEW_MS = 5 * 60_000;

export function parseFares(
  items: readonly unknown[],
  latestItems: readonly unknown[],
  query: FareQuery,
  now: number,
): Fare[] {
  const foundAtByFare = indexFoundAt(latestItems, now);
  const fares: Fare[] = [];
  for (const item of items) {
    if (fares.length === MAX_FARES) break;
    const fare = isItem(item) ? parseFare(item, query, foundAtByFare) : null;
    if (fare !== null) fares.push(fare);
  }
  return fares;
}

/** Returns null for an item that is malformed or answers a different search. */
function parseFare(
  item: Item,
  query: FareQuery,
  foundAtByFare: ReadonlyMap<string, number>,
): Fare | null {
  const originAirport = matching(item["origin_airport"], AIRPORT);
  const destinationAirport = matching(item["destination_airport"], AIRPORT);
  const airline = matching(item["airline"], AIRLINE);
  const price = formatPrice(item["price"]);
  const transfers = integerUpTo(item["transfers"], 0, MAX_TRANSFERS);
  const departureAt = timestamp(item["departure_at"]);
  if (
    originAirport === null ||
    destinationAirport === null ||
    airline === null ||
    price === null ||
    transfers === null ||
    departureAt === null ||
    localDate(departureAt) !== query.depart
  ) {
    return null;
  }

  // A round-trip price must never pass for a one-way price, or for other dates.
  const rawReturnAt = item["return_at"];
  const hasReturn = rawReturnAt !== undefined && rawReturnAt !== null && rawReturnAt !== "";
  const returnAt = hasReturn ? timestamp(rawReturnAt) : null;
  const actualReturnDate = returnAt === null ? null : localDate(returnAt);
  if (hasReturn && returnAt === null) return null;
  if (actualReturnDate !== query.returnDate) return null;

  const isRoundTrip = returnAt !== null;
  const returnTransfers = isRoundTrip
    ? integerUpTo(item["return_transfers"], 0, MAX_TRANSFERS)
    : null;
  if (query.direct && (transfers !== 0 || (isRoundTrip && returnTransfers !== 0))) return null;

  const rawFlightNumber = item["flight_number"];
  const foundAt = foundAtByFare.get(fareKey(query.depart, query.returnDate, price, transfers));

  return {
    originAirport,
    destinationAirport,
    price,
    airline,
    flightNumber: matching(
      typeof rawFlightNumber === "number" ? String(rawFlightNumber) : rawFlightNumber,
      FLIGHT_NUMBER,
    ),
    departureAt,
    returnAt,
    transfers,
    returnTransfers,
    durationMinutes: duration(item["duration"]),
    durationToMinutes: duration(item["duration_to"]),
    durationBackMinutes: isRoundTrip ? duration(item["duration_back"]) : null,
    foundAt: foundAt === undefined ? null : new Date(foundAt).toISOString(),
    path: safePath(item["link"]),
  };
}

/**
 * When several observations share a key they cannot be told apart, so the
 * oldest one is kept: a fare must not look fresher than it may be.
 */
function indexFoundAt(items: readonly unknown[], now: number): Map<string, number> {
  const index = new Map<string, number>();
  for (const item of items) {
    if (!isItem(item)) continue;
    const depart = item["depart_date"];
    const returnDate = item["return_date"] || null;
    const price = formatPrice(item["value"]);
    const transfers = integerUpTo(item["number_of_changes"], 0, MAX_TRANSFERS);
    const foundAt = timestamp(item["found_at"]);
    if (
      typeof depart !== "string" ||
      (returnDate !== null && typeof returnDate !== "string") ||
      price === null ||
      transfers === null ||
      foundAt === null
    ) {
      continue;
    }
    const epochMs = Date.parse(foundAt);
    if (epochMs > now + CLOCK_SKEW_MS) continue;
    const key = fareKey(depart, returnDate, price, transfers);
    const known = index.get(key);
    if (known === undefined || epochMs < known) index.set(key, epochMs);
  }
  return index;
}

function fareKey(
  depart: string,
  returnDate: string | null,
  price: string,
  transfers: number,
): string {
  return `${depart}|${returnDate ?? ""}|${price}|${transfers}`;
}

/**
 * Pads the shortest decimal form of the JSON number to two fraction digits.
 * Amounts finer than a cent are rejected, because EUR and USD could hold them
 * only after rounding.
 */
export function formatPrice(value: unknown): string | null {
  if (typeof value !== "number" || !(value > 0)) return null;
  const text = String(value);
  if (!PRICE.test(text)) return null;
  const [whole, fraction = ""] = text.split(".");
  return `${whole}.${fraction.padEnd(2, "0")}`;
}

export function safePath(value: unknown): string | null {
  if (
    typeof value !== "string" ||
    value.length > MAX_PATH_LENGTH ||
    !value.startsWith("/") ||
    value.startsWith("//") ||
    UNSAFE_PATH_CHARS.test(value)
  ) {
    return null;
  }
  return value;
}

function isItem(value: unknown): value is Item {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function matching(value: unknown, pattern: RegExp): string | null {
  return typeof value === "string" && pattern.test(value) ? value : null;
}

function integerUpTo(value: unknown, min: number, max: number): number | null {
  return typeof value === "number" && Number.isInteger(value) && value >= min && value <= max
    ? value
    : null;
}

function duration(value: unknown): number | null {
  return integerUpTo(value, 1, MAX_DURATION_MINUTES);
}

function timestamp(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const date = TIMESTAMP.exec(value)?.[1];
  return date !== undefined && isCalendarDate(date) && !Number.isNaN(Date.parse(value))
    ? value
    : null;
}

/** The calendar date at the airport, which is what the traveller searched for. */
function localDate(value: string): string {
  return value.slice(0, 10);
}
