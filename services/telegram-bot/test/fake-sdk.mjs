export class BotApiError extends Error {
  constructor(code, description = '') { super(`telegram ${code}`); this.code = code; this.description = description; }
}
export const state = { sent: [], rpc: [], answers: {}, status: 200, failFor: {}, kv: new Map(), counters: new Map() };
export function reset() {
  Object.assign(state, { sent: [], rpc: [], answers: {}, status: 200, failFor: {} });
  state.kv = new Map([['bridge_secret', 's'.repeat(43)]]);
  state.counters = new Map();
}
export const api = {
  async sendMessage(m) {
    const code = state.failFor[m.chat_id];
    if (code === 'network') throw new TypeError('fetch failed');
    if (code) throw new BotApiError(...[code].flat());
    state.sent.push(m);
  },
  async getMe() { return { username: 'air_test_bot' }; },
  async setMyCommands() {},
};
export const kv = { get: async (k) => state.kv.get(k) ?? null, set: async (k, v) => void state.kv.set(k, v) };
export const cache = {
  async incr(k) { const n = (state.counters.get(k) ?? 0) + 1; state.counters.set(k, n); return n; },
};
export async function fetch(url, init) {
  const name = url.split('/').pop();
  state.rpc.push({ name, body: JSON.parse(init.body) });
  const answer = state.answers[name];
  return { ok: state.status === 200, status: state.status, text: async () => (answer === undefined ? '' : JSON.stringify(answer)) };
}
