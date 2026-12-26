import { afterAll, beforeAll, beforeEach, describe, expect, it, vi } from "vitest";
import { networkOf } from "../src/client-id";
import { formatPrice } from "../src/fares";
import {
  CLIENT_IP,
  createHarness,
  type Json,
  latest,
  ok,
  ONE_WAY,
  ROUND_TRIP,
  SALT,
  Scenario,
  stalled,
  START,
  ticket,
  TOKEN,
} from "./support";

const HOUR = 3_600_000;
const DAY = 24 * HOUR;

const harness = createHarness({ TRAVELPAYOUTS_TOKEN: TOKEN, RATE_LIMIT_SALT: SALT });
const warn = vi.spyOn(console, "warn").mockImplementation(() => undefined);
let db: D1Database;
let app: Scenario;

beforeAll(async () => {
  await harness.listen();
  const worker = harness.getWorker<{ DB: D1Database }>();
  await worker.applyD1Migrations("DB");
  db = (await worker.getEnv()).DB;
});

afterAll(() => harness.close());

beforeEach(async () => {
  warn.mockClear();
  await db.batch(
    ["fare_cache", "client_usage", "upstream_usage"].map((table) =>
      db.prepare(`DELETE FROM ${table}`),
    ),
  );
  app = new Scenario(db);
});

async function firstFare(response: Response): Promise<Json> {
  const { fares } = await response.json<{ fares: Json[] }>();
  expect(fares).toHaveLength(1);
  return fares[0] as Json;
}

async function expectError(response: Response, status: number, code: string): Promise<void> {
  expect(response.status).toBe(status);
  // toEqual also proves that nothing besides the code is disclosed.
  expect(await response.json()).toEqual({ error: { code } });
  expect(response.headers.get("Cache-Control")).toBe("no-store");
}

describe("routing", () => {
  it("reports health with and without a token", async () => {
    const configured = await app.request("/v1/health");
    expect(await configured.json()).toEqual({ ok: true, source: "aviasales", configured: true });

    delete app.env.TRAVELPAYOUTS_TOKEN;
    const missing = await app.request("/v1/health");
    expect(await missing.json()).toEqual({ ok: true, source: "aviasales", configured: false });
  });

  it("sends security headers and no CORS headers", async () => {
    const { headers } = await app.request("/v1/health");
    expect(headers.get("Content-Type")).toBe("application/json; charset=utf-8");
    expect(headers.get("X-Content-Type-Options")).toBe("nosniff");
    expect(headers.get("Cache-Control")).toBe("no-store");
    expect(headers.has("Access-Control-Allow-Origin")).toBe(false);
  });

  it.each(["/", "/v1", "/v1/fares/", "/v1/health/x", "/v2/fares"])("answers 404 for %s", async (path) => {
    await expectError(await app.request(path), 404, "not_found");
  });

  it.each(["POST", "HEAD", "OPTIONS", "DELETE"])("rejects %s", async (method) => {
    const response = await app.request(`/v1/fares?${ONE_WAY}`, { method });
    expect(response.status).toBe(405);
    expect(response.headers.get("Allow")).toBe("GET");
  });
});

describe("validation", () => {
  const base = { origin: "KRK", destination: "LON", depart: "2027-02-10", currency: "eur" };
  const query = (changes: Record<string, string>) =>
    new URLSearchParams({ ...base, ...changes }).toString();

  it.each([
    ["no parameters", ""],
    ["missing currency", "origin=KRK&destination=LON&depart=2027-02-10"],
    ["lowercase airport", query({ origin: "krk" })],
    ["long airport", query({ origin: "KRKK" })],
    ["same airports", query({ destination: "KRK" })],
    ["impossible date", query({ depart: "2027-02-30" })],
    ["non-leap 29 February", query({ depart: "2027-02-29" })],
    ["loose date format", query({ depart: "2027-2-1" })],
    ["two days ago", query({ depart: "2026-12-24" })],
    ["more than 366 days ahead", query({ depart: "2027-12-28" })],
    ["return before departure", query({ return: "2027-02-09" })],
    ["impossible return", query({ return: "2027-02-31" })],
    ["empty return", query({ return: "" })],
    ["return over a year later", query({ return: "2028-06-01" })],
    ["unsupported currency", query({ currency: "uah" })],
    ["uppercase currency", query({ currency: "EUR" })],
    ["bad direct flag", query({ direct: "true" })],
    ["unknown parameter", query({ market: "ua" })],
    ["token parameter", query({ token: "x" })],
    ["repeated parameter", `${ONE_WAY}&origin=WAW`],
  ])("rejects %s", async (_name, search) => {
    await expectError(await app.fares(search), 400, "invalid_request");
    expect(app.calls).toHaveLength(0);
  });

  it.each([
    ["yesterday", query({ depart: "2026-12-25" })],
    ["366 days ahead", query({ depart: "2027-12-27" })],
    ["same-day return", query({ return: "2027-02-10" })],
    ["dollars and direct only", query({ currency: "usd", direct: "1" })],
  ])("accepts %s", async (_name, search) => {
    expect((await app.fares(search)).status).toBe(200);
  });
});

describe("upstream request", () => {
  it("sends the token only in the header", async () => {
    await app.fares();
    expect(app.calls).toHaveLength(2);
    for (const { url, init } of app.calls) {
      const headers = new Headers(init.headers);
      expect(headers.get("X-Access-Token")).toBe(TOKEN);
      expect(headers.get("Accept-Encoding")).toBe("gzip");
      expect(url.href).not.toContain(TOKEN);
      expect(url.origin).toBe("https://api.travelpayouts.com");
      expect(url.searchParams.has("market")).toBe(false);
      expect(init.redirect).toBe("error");
      expect(init.signal).toBeInstanceOf(AbortSignal);
    }
  });

  it("maps a direct round trip to the documented parameters", async () => {
    await app.fares(`${ROUND_TRIP}&direct=1`);
    const [prices, latestPrices] = app.calls.map(({ url }) => Object.fromEntries(url.searchParams));
    expect(prices).toEqual({
      origin: "KRK",
      destination: "LON",
      departure_at: "2027-02-10",
      return_at: "2027-02-17",
      one_way: "false",
      direct: "true",
      currency: "eur",
      sorting: "price",
      unique: "false",
      limit: "30",
      page: "1",
    });
    expect(latestPrices).toEqual({
      origin: "KRK",
      destination: "LON",
      beginning_of_period: "2027-02-10",
      period_type: "day",
      one_way: "false",
      currency: "eur",
      sorting: "price",
      limit: "100",
      page: "1",
      show_to_affiliates: "false",
    });
  });

  it("asks for one-way tickets when there is no return date", async () => {
    await app.fares();
    const params = app.calls[0]?.url.searchParams;
    expect(params?.get("one_way")).toBe("true");
    expect(params?.has("return_at")).toBe(false);
  });
});

describe("fares", () => {
  it("returns the documented shape", async () => {
    const response = await app.fares();
    expect(response.status).toBe(200);
    expect(await response.json()).toEqual({
      source: "aviasales",
      fetchedAt: "2026-12-26T10:15:00.000Z",
      cached: false,
      currency: "EUR",
      maxAgeHours: 48,
      fares: [
        {
          originAirport: "KRK",
          destinationAirport: "STN",
          price: "59.00",
          airline: "FR",
          flightNumber: "2434",
          departureAt: "2027-02-10T06:25:00+01:00",
          returnAt: null,
          transfers: 0,
          returnTransfers: null,
          durationMinutes: 150,
          durationToMinutes: 150,
          durationBackMinutes: null,
          foundAt: "2026-12-26T06:00:00.000Z",
          path: "/search/KRK1002LON1?t=FR",
        },
      ],
    });
  });

  it("returns round-trip details", async () => {
    app.prices = () =>
      ok([
        ticket({
          return_at: "2027-02-17T21:00:00Z",
          return_transfers: 1,
          duration: 400,
          duration_back: 250,
        }),
      ]);
    app.latest = () => ok([latest({ return_date: "2027-02-17" })]);
    expect(await firstFare(await app.fares(ROUND_TRIP))).toMatchObject({
      returnAt: "2027-02-17T21:00:00Z",
      returnTransfers: 1,
      durationBackMinutes: 250,
      foundAt: "2026-12-26T06:00:00.000Z",
    });
  });

  it.each([
    ["departure date", { depart_date: "2027-02-11" }],
    ["return date", { return_date: "2027-02-17" }],
    ["price", { value: 59.01 }],
    ["transfers", { number_of_changes: 1 }],
    ["valid time", { found_at: "yesterday" }],
    ["time zone", { found_at: "2026-12-26T09:00:00" }],
    ["past time", { found_at: "2026-12-27T09:00:00Z" }],
  ])("does not attach foundAt without a matching %s", async (_name, change) => {
    app.latest = () => ok([latest(change)]);
    expect((await firstFare(await app.fares()))["foundAt"]).toBeNull();
  });

  it("uses the oldest of several matching observations", async () => {
    app.latest = () =>
      ok([
        latest({ found_at: "2026-12-26T08:00:00Z" }),
        latest({ found_at: "2026-12-25T01:30:00Z" }),
        latest({ found_at: "2026-12-26T02:00:00Z" }),
      ]);
    expect((await firstFare(await app.fares()))["foundAt"]).toBe("2026-12-25T01:30:00.000Z");
  });

  it.each([
    ["fails", () => new Response("no", { status: 500 })],
    ["is rate limited", () => new Response("no", { status: 429 })],
    ["uses another currency", () => ok([latest()], { currency: "rub" })],
    ["returns broken JSON", () => new Response("{")],
  ])("keeps the fares when get_latest_prices %s", async (_name, responder) => {
    app.latest = responder;
    expect(await firstFare(await app.fares())).toMatchObject({ price: "59.00", foundAt: null });
  });

  it("drops malformed and mismatched items one by one", async () => {
    app.prices = () =>
      ok([
        null,
        "text",
        [],
        {},
        ticket({ price: "59" }),
        ticket({ price: 0 }),
        ticket({ price: -5 }),
        ticket({ price: null }),
        ticket({ airline: "ryanair" }),
        ticket({ origin_airport: undefined }),
        ticket({ destination_airport: "London" }),
        ticket({ transfers: 1.5 }),
        ticket({ departure_at: "2027-02-10" }),
        ticket({ departure_at: "2027-02-10T25:99:00Z" }),
        ticket({ departure_at: "2027-02-11T06:25:00+01:00" }),
        ticket({ return_at: "2027-02-17T21:00:00Z" }),
        ticket({ price: 77 }),
      ]);
    expect((await firstFare(await app.fares()))["price"]).toBe("77.00");
  });

  it("drops round trips with another or missing return date", async () => {
    app.prices = () => ok([ticket(), ticket({ return_at: "2027-02-18T21:00:00Z" })]);
    const { fares } = await (await app.fares(ROUND_TRIP)).json<{ fares: Json[] }>();
    expect(fares).toEqual([]);
  });

  it("drops connecting flights from a direct search", async () => {
    app.prices = () => ok([ticket({ transfers: 1 }), ticket({ price: 80 })]);
    const response = await app.fares(`${ONE_WAY}&direct=1`);
    expect((await firstFare(response))["price"]).toBe("80.00");
  });

  it("replaces malformed optional fields with null", async () => {
    app.prices = () =>
      ok([ticket({ flight_number: "<b>", duration: "150", duration_to: 0, link: 5 })]);
    expect(await firstFare(await app.fares())).toMatchObject({
      flightNumber: null,
      durationMinutes: null,
      durationToMinutes: null,
      path: null,
    });
  });

  it("accepts a numeric flight number", async () => {
    app.prices = () => ok([ticket({ flight_number: 2434 })]);
    expect((await firstFare(await app.fares()))["flightNumber"]).toBe("2434");
  });

  it("treats an empty list as success", async () => {
    app.prices = () => ok([]);
    const response = await app.fares();
    expect(response.status).toBe(200);
    expect(await response.json()).toMatchObject({ cached: false, fares: [] });
  });

  it.each([
    ["protocol-relative", "//evil.test/x"],
    ["absolute", "https://evil.test/x"],
    ["script", "javascript:alert(1)"],
    ["relative", "search/KRK"],
    ["backslash", "/\\evil.test"],
    ["newline", "/search\n/x"],
    ["null byte", "/search\u0000"],
    ["delete character", "/search\u007f"],
    ["too long", `/${"a".repeat(1500)}`],
    ["empty", ""],
  ])("removes a path that is %s", async (_name, link) => {
    app.prices = () => ok([ticket({ link })]);
    expect((await firstFare(await app.fares()))["path"]).toBeNull();
  });

  it("keeps a path of exactly 1500 characters", async () => {
    const link = `/${"a".repeat(1499)}`;
    app.prices = () => ok([ticket({ link })]);
    expect((await firstFare(await app.fares()))["path"]).toBe(link);
  });
});

describe("price text", () => {
  it.each([
    ["59", "59.00"],
    ["59.0", "59.00"],
    ["59.5", "59.50"],
    ["0.07", "0.07"],
    ["1.15", "1.15"],
    ["19.99", "19.99"],
    ["1005.01", "1005.01"],
    ["4503599.37", "4503599.37"],
    ["1.2e2", "120.00"],
  ])("turns JSON %s into %s", (json, expected) => {
    expect(formatPrice(JSON.parse(json))).toBe(expected);
  });

  it.each(["59.999", "0.1e-7", "1e21", "0", "-1", '"59"', "null", "123456789"])(
    "rejects JSON %s instead of rounding",
    (json) => {
      expect(formatPrice(JSON.parse(json))).toBeNull();
    },
  );
});

describe("cache", () => {
  it("answers from D1 for three hours without calling upstream", async () => {
    const fresh = await (await app.fares()).json<Json>();
    app.now += 3 * HOUR - 1;
    const cached = await (await app.fares()).json<Json>();
    expect(cached).toEqual({ ...fresh, cached: true });
    expect(app.calls).toHaveLength(2);

    app.now += 1;
    expect(await (await app.fares()).json()).toMatchObject({
      cached: false,
      fetchedAt: "2026-12-26T13:15:00.000Z",
    });
    expect(app.calls).toHaveLength(4);
  });

  it("ignores parameter order but separates different searches", async () => {
    await app.fares();
    await app.fares("currency=eur&depart=2027-02-10&destination=LON&origin=KRK");
    expect(app.calls).toHaveLength(2);
    for (const search of [`${ONE_WAY}&direct=1`, ROUND_TRIP, ONE_WAY.replace("eur", "usd")]) {
      expect(await (await app.fares(search)).json()).toMatchObject({ cached: false });
    }
    expect(app.calls).toHaveLength(8);
  });

  it("does not cache failures", async () => {
    app.prices = () => new Response("no", { status: 500 });
    expect((await app.fares()).status).toBe(502);
    app.prices = () => ok([ticket()]);
    expect((await app.fares()).status).toBe(200);
  });

  it("shares one upstream search between concurrent requests", async () => {
    app.prices = async () => {
      await new Promise((resolve) => setTimeout(resolve, 20));
      return ok([ticket()]);
    };
    const responses = await Promise.all([app.fares(), app.fares(), app.fares()]);
    const bodies = await Promise.all(responses.map((response) => response.json<Json>()));
    expect(bodies.map((body) => body["cached"]).sort()).toEqual([false, true, true]);
    expect(app.calls).toHaveLength(2);
  });

  it("does not wait forever for an abandoned refresh", async () => {
    await db
      .prepare("INSERT INTO fare_cache (cache_key, lease_until) VALUES (?1, ?2)")
      .bind("v1|KRK|LON|2027-02-10|-|eur|any", START + DAY)
      .run();
    expect((await app.fares()).status).toBe(200);
    expect(app.now - START).toBe(10_000);
  });
});

describe("limits", () => {
  async function setUsage(hourCount: number, dayCount: number): Promise<void> {
    await db
      .prepare("UPDATE client_usage SET hour_count = ?1, day_count = ?2")
      .bind(hourCount, dayCount)
      .run();
  }

  it("allows 60 requests per hour", async () => {
    for (let i = 0; i < 60; i++) expect((await app.fares()).status).toBe(200);
    const blocked = await app.fares();
    expect(blocked.headers.get("Retry-After")).toBe(String(45 * 60));
    await expectError(blocked, 429, "rate_limited");
    expect((await app.fares(ONE_WAY, "198.51.100.9")).status).toBe(200);

    app.now += 45 * 60_000;
    expect((await app.fares()).status).toBe(200);
  });

  it("allows 400 requests per day", async () => {
    await app.fares();
    await setUsage(1, 399);
    expect((await app.fares()).status).toBe(200);
    const blocked = await app.fares();
    expect(blocked.headers.get("Retry-After")).toBe(String(13.75 * 3600));
    await expectError(blocked, 429, "rate_limited");

    app.now += HOUR;
    expect((await app.fares()).status).toBe(429);
    app.now = Date.parse("2026-12-27T00:00:00Z");
    expect((await app.fares()).status).toBe(200);
  });

  it("does not write to D1 for refused requests", async () => {
    await app.fares();
    await setUsage(60, 60);
    await app.fares();
    await app.fares();
    expect(await db.prepare("SELECT hour_count, day_count FROM client_usage").first()).toEqual({
      hour_count: 60,
      day_count: 60,
    });
  });

  it("counts concurrent requests exactly", async () => {
    await app.fares();
    await setUsage(55, 55);
    const responses = await Promise.all(Array.from({ length: 10 }, () => app.fares()));
    expect(responses.filter(({ status }) => status === 200)).toHaveLength(5);
    expect(responses.filter(({ status }) => status === 429)).toHaveLength(5);
  });

  it("stores only a salted hash of the address", async () => {
    await app.fares();
    const row = await db.prepare("SELECT * FROM client_usage").first<{ client_hash: string }>();
    expect(row?.client_hash).toMatch(/^[0-9a-f]{64}$/);
    expect(JSON.stringify(row)).not.toContain(CLIENT_IP);

    app.env.RATE_LIMIT_SALT = `${SALT}-other`;
    await app.fares();
    const { results } = await db.prepare("SELECT DISTINCT client_hash FROM client_usage").all();
    expect(results).toHaveLength(2);
  });

  it.each([
    ["203.0.113.7", "203.0.113.7"],
    ["2001:db8:1:2:3:4:5:6", "2001:db8:1:2::/64"],
    ["2001:0DB8:0001:0002::1", "2001:db8:1:2::/64"],
    ["2001:db8::1", "2001:db8:0:0::/64"],
    ["::1", "0:0:0:0::/64"],
  ])("limits %s as %s", (address, network) => {
    expect(networkOf(address)).toBe(network);
  });

  it("stops at the global daily cap but still serves the cache", async () => {
    app.env.UPSTREAM_DAILY_CAP = 4;
    await app.fares();
    await app.fares(ROUND_TRIP);
    const blocked = await app.fares(`${ONE_WAY}&direct=1`);
    expect(blocked.headers.get("Retry-After")).toBe(String(13.75 * 3600));
    await expectError(blocked, 503, "quota_exhausted");
    expect(app.calls).toHaveLength(4);
    expect(await (await app.fares()).json()).toMatchObject({ cached: true });

    app.now += DAY;
    expect((await app.fares(`${ONE_WAY}&direct=1`)).status).toBe(200);
  });

  it("treats a cap of zero as a switch-off", async () => {
    app.env.UPSTREAM_DAILY_CAP = 0;
    await expectError(await app.fares(), 503, "quota_exhausted");
    expect(app.calls).toHaveLength(0);
  });

  it("uses a cap of 5000 calls by default", async () => {
    await db
      .prepare("INSERT INTO upstream_usage (day, calls) VALUES ('2026-12-26', 4998)")
      .run();
    expect((await app.fares()).status).toBe(200);
    await expectError(await app.fares(ROUND_TRIP), 503, "quota_exhausted");
  });

  it("removes expired rows on schedule and keeps current ones", async () => {
    await app.fares();
    app.now += 2 * DAY;
    await app.fares();
    await app.fares(ROUND_TRIP);
    await app.runCron();
    const days = await db
      .prepare("SELECT day FROM client_usage UNION ALL SELECT day FROM upstream_usage")
      .all();
    expect(days.results).toEqual([{ day: "2026-12-28" }, { day: "2026-12-28" }]);
    const count = "SELECT COUNT(*) AS n FROM fare_cache";
    expect(await db.prepare(count).first()).toEqual({ n: 2 });

    app.now += 3 * HOUR;
    await app.runCron();
    expect(await db.prepare(count).first()).toEqual({ n: 0 });
  });
});

describe("failures", () => {
  it.each([
    ["no token", { TRAVELPAYOUTS_TOKEN: "" }],
    ["no salt", { RATE_LIMIT_SALT: "" }],
    ["a short salt", { RATE_LIMIT_SALT: "short" }],
  ])("answers not_configured with %s", async (_name, change) => {
    Object.assign(app.env, change);
    await expectError(await app.fares(), 503, "not_configured");
    expect(app.calls).toHaveLength(0);
  });

  it("times out when upstream does not answer", async () => {
    app = new Scenario(db, { upstreamTimeoutMs: 30 });
    app.prices = stalled;
    await expectError(await app.fares(), 504, "upstream_timeout");
  });

  it("times out when the body stalls", async () => {
    app = new Scenario(db, { upstreamTimeoutMs: 30 });
    app.prices = ({ init }) =>
      new Response(
        new ReadableStream({
          start(controller) {
            controller.enqueue(new TextEncoder().encode("{"));
            init.signal?.addEventListener("abort", () => controller.error(new Error("aborted")));
          },
        }),
      );
    await expectError(await app.fares(), 504, "upstream_timeout");
  });

  it("keeps the fares when only get_latest_prices times out", async () => {
    app = new Scenario(db, { upstreamTimeoutMs: 30 });
    app.latest = stalled;
    expect((await firstFare(await app.fares()))["foundAt"]).toBeNull();
  });

  it.each([
    ["seconds", "120", "120"],
    ["an HTTP date", "Sat, 26 Dec 2026 10:16:30 GMT", "90"],
    ["no value", null, "60"],
    ["junk", "soon", "60"],
    ["a huge value", "999999", "3600"],
    ["zero", "0", "1"],
  ])("forwards an upstream 429 with %s", async (_name, value, expected) => {
    app.prices = () =>
      new Response("slow down", {
        status: 429,
        headers: value === null ? {} : { "Retry-After": value },
      });
    const response = await app.fares();
    expect(response.headers.get("Retry-After")).toBe(expected);
    await expectError(response, 503, "upstream_rate_limited");
  });

  it.each([
    ["top-level", () => ok([ticket()], { currency: "rub" })],
    ["per-item", () => ok([ticket({ currency: "RUB" })])],
  ])("rejects a different %s currency", async (_name, responder) => {
    app.prices = responder;
    await expectError(await app.fares(), 502, "currency_mismatch");
  });

  it("accepts the requested currency in any case", async () => {
    app.prices = () => ok([ticket()], { currency: "EUR" });
    expect((await app.fares()).status).toBe(200);
  });

  it.each([
    ["status 401", () => new Response(`bad token ${TOKEN}`, { status: 401 })],
    ["status 500", () => new Response(`trace ${TOKEN}`, { status: 500 })],
    ["a redirect", () => new Response(null, { status: 302, headers: { Location: "/x" } })],
    ["broken JSON", () => new Response(`<html>${TOKEN}`)],
    ["success false", () => Response.json({ success: false, data: [], error: TOKEN })],
    ["no data list", () => Response.json({ success: true, data: null })],
    ["a body over 1 MB", () => new Response("x".repeat(1_048_577))],
    ["a network error", () => Promise.reject(new TypeError(`fetch https://x/?t=${TOKEN}`))],
  ])("hides the details of %s", async (_name, responder) => {
    app.prices = responder;
    await expectError(await app.fares(), 502, "upstream_error");
    expect(warn.mock.calls).toEqual([['{"event":"request_failed","code":"upstream_error"}']]);
  });

  it("hides the details of a database error", async () => {
    app.env.DB = {
      prepare() {
        throw new Error(`D1_ERROR ${TOKEN} ${CLIENT_IP}`);
      },
    } as unknown as D1Database;
    await expectError(await app.fares(), 500, "internal");
    expect(warn.mock.calls).toEqual([['{"event":"request_failed","code":"internal"}']]);
  });

  it("does not disclose secrets in a successful response", async () => {
    const response = await app.fares();
    const text = JSON.stringify([...response.headers]) + (await response.text());
    for (const secret of [TOKEN, SALT, CLIENT_IP]) expect(text).not.toContain(secret);
    expect(warn).not.toHaveBeenCalled();
  });
});
