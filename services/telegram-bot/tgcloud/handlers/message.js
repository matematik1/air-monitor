import { api, cache } from 'sdk';
import { call } from '../lib/backend.js';
import { textsFor } from '../lib/texts.js';

const NONCE = /^\/start(?:@\w+)?\s+([A-Za-z0-9_-]{40})$/;

export default async function (message) {
  // Codes and alerts are personal: groups and channels are ignored.
  if (message.chat?.type !== 'private') return;
  const chat_id = message.chat.id;
  const t = textsFor(message.from?.language_code);
  const say = (text) => api.sendMessage({ chat_id, text, parse_mode: 'HTML' });

  if ((await cache.incr(`flood:${chat_id}`, 1, { ttl: 60 })) > 10) return;

  const text = (message.text ?? '').trim();
  try {
    const nonce = NONCE.exec(text)?.[1];
    if (nonce) {
      const code = await call('bot_start', { p_nonce: nonce, p_chat_id: chat_id });
      await say(code ? t.code(code) : t.badLink);
    } else if (/^\/stop(?:@\w+)?$/.test(text)) {
      await say((await call('bot_stop', { p_chat_id: chat_id })) ? t.stopped : t.notLinked);
    } else {
      await say(t.hello);
    }
  } catch (error) {
    console.error(error.message);
    await say(t.busy);
  }
}
