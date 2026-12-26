import { DAY_MS, MAX_MONTH_FARES } from "./config";
import { type FareQuery, isCalendarDate } from "./validation";

export interface Fare {
  /** Calendar dates at the airports; always known. */
  departDate: string;
  returnDate: string | null;
  /** Airport, airline and time are null when only the day's price is known. */
  originAirport: string | null;
  destinationAirport: string | null;
  price: string;
  airline: string | null;
  flightNumber: string | null;
  departureAt: string | null;
  returnAt: string | null;
  transfers: number;
  returnTransfers: number | null;
  durationMinutes: number | null;
  durationToMinutes: number | null;
  durationBackMinutes: number | null;
  foundAt: string | null;
  /** Agency or airline that offered the price. */
  seller: string | null;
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
const MAX_FOUND_AGE_MS = 7 * DAY_MS;

export function parseTickets(items: readonly unknown[], query: FareQuery, now: number): Fare[] {
  const fares: Fare[] = [];
  for (const item of items) {
    if (fares.length === MAX_MONTH_FARES) break;
    const fare = isItem(item) ? parseTicket(item, query, now) : null;
    if (fare !== null) fares.push(fare);
  }
  return fares;
}

/** Cheapest price per day; the flight itself is not named by this method. */
export function parseDays(items: readonly unknown[], query: FareQuery, now: number): Fare[] {
  const fares: Fare[] = [];
  for (const item of items.slice(0, 62)) {
    if (!isItem(item)) continue;
    const departDate = item["depart_date"];
    const price = formatPrice(item["value"]);
    const transfers = integerUpTo(item["number_of_changes"], 0, MAX_TRANSFERS);
    const foundAt = timestamp(item["found_at"]);
    const epochMs = foundAt === null ? null : Date.parse(foundAt);
    if (
      typeof departDate !== "string" ||
      !isCalendarDate(departDate) ||
      departDate.slice(0, 7) !== query.departMonth ||
      // For an airport upstream answers with the whole city: not the same trip.
      item["origin"] !== query.origin ||
      item["destination"] !== query.destination ||
      (item["return_date"] ?? "") !== "" ||
      (item["trip_class"] ?? 0) !== 0 ||
      item["actual"] === false ||
      price === null ||
      transfers === null ||
      epochMs === null ||
      epochMs > now + CLOCK_SKEW_MS ||
      epochMs < now - MAX_FOUND_AGE_MS
    ) {
      continue;
    }
    fares.push({
      departDate,
      returnDate: null,
      originAirport: null,
      destinationAirport: null,
      price,
      airline: null,
      flightNumber: null,
      departureAt: null,
      returnAt: null,
      transfers,
      returnTransfers: null,
      durationMinutes: duration(item["duration"]),
      durationToMinutes: null,
      durationBackMinutes: null,
      foundAt: new Date(Math.min(epochMs, now)).toISOString(),
      seller: sellerName(item["gate"]),
      path: null,
    });
  }
  return fares;
}

/** Adds a day's price unless a named ticket already shows the same offer. */
export function mergeDays(tickets: Fare[], days: Fare[]): Fare[] {
  const known = new Map(tickets.map((t) => [`${t.departDate}|${t.price}|${t.transfers}`, t]));
  const extra: Fare[] = [];
  for (const day of days) {
    const ticket = known.get(`${day.departDate}|${day.price}|${day.transfers}`);
    if (ticket === undefined) extra.push(day);
    else ticket.foundAt ??= day.foundAt;
  }
  return [...tickets, ...extra];
}

/** Returns null for an item that is malformed or answers a different search. */
function parseTicket(item: Item, query: FareQuery, now: number): Fare | null {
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
    localDate(departureAt).slice(0, 7) !== query.departMonth
  ) {
    return null;
  }

  // A round-trip price must never pass for a one-way price, or for other dates.
  const rawReturnAt = item["return_at"];
  const hasReturn = rawReturnAt !== undefined && rawReturnAt !== null && rawReturnAt !== "";
  const returnAt = hasReturn ? timestamp(rawReturnAt) : null;
  const actualReturnDate = returnAt === null ? null : localDate(returnAt);
  if (hasReturn && returnAt === null) return null;
  if ((actualReturnDate?.slice(0, 7) ?? null) !== query.returnMonth) return null;
  if (actualReturnDate !== null && actualReturnDate < localDate(departureAt)) return null;

  const isRoundTrip = returnAt !== null;
  const returnTransfers = isRoundTrip
    ? integerUpTo(item["return_transfers"], 0, MAX_TRANSFERS)
    : null;

  const rawFlightNumber = item["flight_number"];
  const path = safePath(item["link"]);

  return {
    departDate: localDate(departureAt),
    returnDate: actualReturnDate,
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
    foundAt: path === null ? null : foundAtFromPath(path, now),
    seller: sellerName(item["gate"]),
    path,
  };
}

const PRICE_ID = /[?&]expected_price_uuid=([0-9a-f]{8})-([0-9a-f]{4})-[78][0-9a-f]{3}-/;
const SEARCH_DATE = /[?&]search_date=(\d{2})(\d{2})(\d{4})(?:&|$)/;

/**
 * When the price was found. The API has no such field for this method, but the
 * ticket link carries a time-ordered price id and the day of the search. The
 * time is used only if both agree (UTC, one day of tolerance for time zones);
 * otherwise the age is honestly unknown.
 */
export function foundAtFromPath(path: string, now: number): string | null {
  const id = PRICE_ID.exec(path);
  const day = SEARCH_DATE.exec(path);
  if (id === null || day === null) return null;
  const epochMs = Number.parseInt(`${id[1]}${id[2]}`, 16);
  const searchDay = Date.UTC(Number(day[3]), Number(day[2]) - 1, Number(day[1]));
  if (epochMs < searchDay - DAY_MS || epochMs >= searchDay + 2 * DAY_MS) return null;
  if (epochMs > now + CLOCK_SKEW_MS || epochMs < now - MAX_FOUND_AGE_MS) return null;
  return new Date(Math.min(epochMs, now)).toISOString();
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

/** Plain short names only; anything else is dropped. */
function sellerName(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const name = value.trim();
  return /^[\p{L}\p{N}][\p{L}\p{N} .,&'()+-]{0,39}$/u.test(name) ? name : null;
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
