import { fetch, kv } from 'sdk';

// Public values; every function below checks the bot secret.
const URL = 'https://aozjlarzbohjrvgnhgyh.supabase.co/rest/v1/rpc/';
const KEY = 'sb_publishable__m_LJ331CyG6OCfO2rZwzQ_CLL8pz4w';

/** Calls one bot function in Supabase with the secret from kv. */
export async function call(name, params = {}) {
  const secret = await kv.get('bridge_secret');
  if (!secret) throw new Error('bridge secret is not set');
  const response = await fetch(URL + name, {
    method: 'POST',
    headers: { apikey: KEY, 'Content-Type': 'application/json' },
    body: JSON.stringify({ p_secret: secret, ...params }),
  });
  // The body may hold details of the request, so only the status is reported.
  if (!response.ok) throw new Error(`backend ${name}: HTTP ${response.status}`);
  const text = await response.text();
  return text ? JSON.parse(text) : null;
}
