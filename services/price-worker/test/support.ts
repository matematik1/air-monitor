import { createTestHarness } from "wrangler";
import type { Deps, Env } from "../src/config";
import { createWorker } from "../src/worker";

/** Synthetic values. No test contacts the real API. */
export const TOKEN = "FAKE-token-5f1d";
export const SALT = "FAKE-salt-0123456789abcdef";
export const CLIENT_IP = "203.0.113.7";
export const START = Date.parse("2026-12-26T10:15:00Z");
export const ONE_WAY = "origin=KRK&destination=LON&depart=2027-02&currency=eur";
export const ROUND_TRIP = `${ONE_WAY}&return=2027-02`;

export type Json = Record<string, unknown>;

/** Runs src/index.ts and the D1 migrations in the local Workers runtime. */
export function createHarness(secrets: Record<string, string>) {
  return createTestHarness({ workers: [{ configPath: "wrangler.jsonc", secrets }] });
}

export function ticket(overrides: Json = {}): Json {
  return {
    origin: "KRK",
    destination: "LON",
    origin_airport: "KRK",
    destination_airport: "STN",
    price: 59,
    airline: "FR",
    flight_number: "2434",
    departure_at: "2027-02-10T06:25:00+01:00",
    transfers: 0,
    return_transfers: 0,
    duration: 150,
    duration_to: 150,
    duration_back: 0,
    gate: "Ryanair",
    link: linkFoundAt("2026-12-26T06:00:00.000Z"),
    ...overrides,
  };
}

/** Link of a price found at `at`, in the format Aviasales uses. */
export function linkFoundAt(at: string, searchDate = at.slice(0, 10)): string {
  const hex = Date.parse(at).toString(16).padStart(12, "0");
  const [y, m, d] = searchDate.split("-");
  const id = `${hex.slice(0, 8)}-${hex.slice(8)}-8030-afa6-f8d2c5052c83`;
  return `/search/KRK1002LON1?t=FR&search_date=${d}${m}${y}&expected_price_uuid=${id}&expected_price=59`;
}

/** One day of month-matrix. */
export function day(overrides: Json = {}): Json {
  return {
    depart_date: "2027-02-10",
    return_date: "",
    origin: "KRK",
    destination: "LON",
    gate: "Kiwi.com",
    found_at: "2026-12-24T03:00:00Z",
    trip_class: 0,
    value: 45,
    number_of_changes: 1,
    duration: 400,
    actual: true,
    ...overrides,
  };
}

export function ok(data: unknown, extra: Json = {}): Response {
  return Response.json({ success: true, data, ...extra });
}

export interface UpstreamCall {
  url: URL;
  init: RequestInit;
}

type Responder = (call: UpstreamCall) => Response | Promise<Response>;

/** A worker with a fake upstream and a manual clock, backed by a real local D1. */
export class Scenario {
  readonly calls: UpstreamCall[] = [];
  now = START;
  prices: Responder = () => ok([ticket()]);
  matrix: Responder = () => ok([]);
  env: Env;
  private readonly worker;

  constructor(db: D1Database, overrides: Partial<Deps> = {}) {
    this.env = { DB: db, TRAVELPAYOUTS_TOKEN: TOKEN, RATE_LIMIT_SALT: SALT };
    this.worker = createWorker({
      now: () => this.now,
      sleep: async (ms) => {
        this.now += ms;
        await new Promise((resolve) => setTimeout(resolve, 5));
      },
      fetch: async (url, init) => {
        const call = { url: new URL(url), init };
        this.calls.push(call);
        return call.url.pathname.endsWith("/prices_for_dates")
          ? await this.prices(call)
          : await this.matrix(call);
      },
      ...overrides,
    });
  }

  request(path: string, init: RequestInit = {}, ip = CLIENT_IP): Promise<Response> {
    return this.worker.fetch(
      new Request(`https://prices.test${path}`, {
        ...init,
        headers: { "CF-Connecting-IP": ip },
      }),
      this.env,
    );
  }

  fares(query = ONE_WAY, ip = CLIENT_IP): Promise<Response> {
    return this.request(`/v1/fares?${query}`, {}, ip);
  }

  runCron(): Promise<void> {
    return this.worker.scheduled({}, this.env);
  }
}

/** Resolves only when the caller's abort signal fires, like a stalled server. */
export function stalled(call: UpstreamCall): Promise<Response> {
  return new Promise((_resolve, reject) => {
    const signal = call.init.signal;
    signal?.addEventListener("abort", () => reject(signal.reason));
  });
}
