-- One row per normalized search. lease_until lets one request refresh a key
-- while concurrent requests for the same key wait for its result.
CREATE TABLE fare_cache (
  cache_key TEXT PRIMARY KEY NOT NULL,
  fetched_at INTEGER NOT NULL DEFAULT 0,
  expires_at INTEGER NOT NULL DEFAULT 0,
  lease_until INTEGER NOT NULL DEFAULT 0,
  fares_json TEXT NOT NULL DEFAULT '[]'
);

-- client_hash is a salted HMAC of the client address; the address itself is never stored.
CREATE TABLE client_usage (
  client_hash TEXT NOT NULL,
  day TEXT NOT NULL,
  hour INTEGER NOT NULL,
  hour_count INTEGER NOT NULL,
  day_count INTEGER NOT NULL,
  PRIMARY KEY (client_hash, day)
) WITHOUT ROWID;

CREATE TABLE upstream_usage (
  day TEXT PRIMARY KEY NOT NULL,
  calls INTEGER NOT NULL
) WITHOUT ROWID;
