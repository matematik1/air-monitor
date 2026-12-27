import { api, BotApiError } from 'sdk';
import { call } from '../lib/backend.js';

// 403: the user blocked the bot or is gone. 400 also stands for a text that
// Telegram refuses, which is no reason to disconnect anybody.
const isGone = (error) =>
  error.code === 403 || (error.code === 400 && /chat not found|deactivated/i.test(String(error.description ?? error.message)));

/** Sends waiting alerts; unsent ones return to the queue by themselves. */
export default async function () {
  const messages = (await call('bot_claim')) ?? [];
  if (messages.length === 0) return;
  const sent = [];
  const blocked = [];
  const untried = [];
  let failure;
  for (const [i, m] of messages.entries()) {
    try {
      await api.sendMessage({
        chat_id: m.chat_id,
        text: m.body,
        link_preview_options: { is_disabled: true },
      });
      sent.push(m.id);
    } catch (error) {
      if (!(error instanceof BotApiError)) {
        // What was already sent must still be confirmed, or it goes out twice.
        // This one may have arrived, so it waits out its lease; the rest did not.
        failure = error;
        untried.push(...messages.slice(i + 1).map((x) => x.id));
        break;
      }
      if (isGone(error)) blocked.push(m.chat_id);
      else if (error.code === 429) {
        untried.push(...messages.slice(i).map((x) => x.id));
        break;
      }
    }
  }
  const answer = { p_sent: sent, p_blocked: blocked, p_untried: untried };
  try {
    await call('bot_ack', answer);
  } catch {
    await call('bot_ack', answer);
  }
  if (failure) throw failure;
}
