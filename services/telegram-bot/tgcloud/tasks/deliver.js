import { api, BotApiError } from 'sdk';
import { call } from '../lib/backend.js';

/** Sends waiting alerts; unsent ones return to the queue by themselves. */
export default async function () {
  const messages = (await call('bot_claim')) ?? [];
  if (messages.length === 0) return;
  const sent = [];
  const blocked = [];
  let failure;
  for (const m of messages) {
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
        failure = error;
        break;
      }
      // 403: the user blocked the bot. 400: the chat no longer exists.
      if (error.code === 403 || error.code === 400) blocked.push(m.chat_id);
      else if (error.code === 429) break;
    }
  }
  const answer = { p_sent: sent, p_blocked: blocked };
  try {
    await call('bot_ack', answer);
  } catch {
    await call('bot_ack', answer);
  }
  if (failure) throw failure;
}
