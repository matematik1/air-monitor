import { afterAll, afterEach, beforeAll, expect, it, vi } from "vitest";
import { createHarness, SALT, ticket, TOKEN } from "./support";

/** Runs the real entry point, wrangler.jsonc and migrations in workerd. */
const harness = createHarness({ TRAVELPAYOUTS_TOKEN: TOKEN, RATE_LIMIT_SALT: SALT });
const depart = new Date(Date.now() + 30 * 86_400_000).toISOString().slice(0, 10);
const fares = (origin: string) =>
  harness.fetch(`/v1/fares?origin=${origin}&destination=LON&depart=${depart.slice(0, 7)}&currency=eur`);

/** The harness passes the outbound requests of the Worker to this global. */
function stubUpstream(respond: () => Response): Request[] {
  const requests: Request[] = [];
  vi.stubGlobal("fetch", async (url: string, init: RequestInit) => {
    requests.push(new Request(url, init));
    return respond();
  });
  return requests;
}

beforeAll(async () => {
  await harness.listen();
  await harness.getWorker<{ DB: D1Database }>().applyD1Migrations("DB");
});

afterEach(() => vi.unstubAllGlobals());
afterAll(() => harness.close());

it("serves live and then cached fares", async () => {
  const body = JSON.stringify({
    success: true,
    data: [ticket({ departure_at: `${depart}T06:25:00+01:00`, price: 59.5 })],
  });
  const requests = stubUpstream(() => new Response(body));

  const live = await fares("KRK");
  expect(live.status).toBe(200);
  expect(await live.json()).toMatchObject({ cached: false, fares: [{ price: "59.50" }] });
  expect(await (await fares("KRK")).json()).toMatchObject({ cached: true });

  expect(requests).toHaveLength(1);
  for (const request of requests) {
    expect(new URL(request.url).host).toBe("api.travelpayouts.com");
    expect(request.headers.get("X-Access-Token")).toBe(TOKEN);
    expect(request.url).not.toContain(TOKEN);
  }
});

it("refuses to follow redirects with the token", async () => {
  const requests = stubUpstream(
    () => new Response(null, { status: 302, headers: { Location: "https://evil.test/" } }),
  );
  const response = await fares("GDN");
  expect(response.status).toBe(502);
  expect(await response.json()).toEqual({ error: { code: "upstream_error" } });
  expect(requests.every(({ url }) => new URL(url).host === "api.travelpayouts.com")).toBe(true);
  expect(JSON.stringify(harness.getLogs())).not.toContain(TOKEN);
});

it("runs the scheduled cleanup", async () => {
  const result = await harness
    .getWorker()
    .scheduled({ cron: "17 3 * * *", scheduledTime: new Date() });
  expect(result.outcome).toBe("ok");
});
