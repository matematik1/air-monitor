import { api, kv } from 'sdk';

/**
 * One-off setup, started by `tgcloud run tasks/setup` from setup.ps1.
 * Stores the secret shared with Supabase and returns the bot's user name.
 */
export default async function (input) {
  if (typeof input.secret !== 'string' || input.secret.length < 40) throw new Error('secret is too short');
  await kv.set('bridge_secret', input.secret);
  await api.setMyCommands({ commands: [{ command: 'stop', description: 'Вимкнути сповіщення' }] });
  return { username: (await api.getMe()).username };
}
