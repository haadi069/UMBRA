-- UMBRA card transaction webhook schema (synthetic/test integration preparation only).
-- Apply to a D1 database only after separate founder approval and a reviewed provider integration.
CREATE TABLE IF NOT EXISTS card_webhook_events (
  provider TEXT NOT NULL,
  provider_event_id TEXT NOT NULL,
  transaction_id TEXT NOT NULL,
  received_at TEXT NOT NULL,
  receipt_key TEXT NOT NULL,
  PRIMARY KEY (provider, provider_event_id)
);
CREATE TABLE IF NOT EXISTS card_transactions (
  provider TEXT NOT NULL,
  transaction_id TEXT NOT NULL,
  account_id TEXT NOT NULL,
  card_token TEXT NOT NULL,
  merchant_name TEXT NOT NULL,
  merchant_id TEXT,
  merchant_key TEXT NOT NULL,
  amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
  currency TEXT NOT NULL CHECK (length(currency) = 3),
  status TEXT NOT NULL CHECK (status IN ('pending','authorised','posted','reversed','refunded','chargeback')),
  occurred_at TEXT NOT NULL,
  category TEXT,
  card_last4 TEXT,
  updated_at TEXT NOT NULL,
  PRIMARY KEY (provider, transaction_id)
);
CREATE INDEX IF NOT EXISTS idx_card_transactions_recurring
  ON card_transactions(provider, account_id, merchant_key, status, occurred_at);
CREATE TABLE IF NOT EXISTS recurring_candidates (
  provider TEXT NOT NULL,
  account_id TEXT NOT NULL,
  merchant_key TEXT NOT NULL,
  merchant_name TEXT NOT NULL,
  kind TEXT NOT NULL CHECK (kind IN ('subscription','bill')),
  frequency TEXT NOT NULL CHECK (frequency IN ('weekly','monthly','yearly')),
  amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
  currency TEXT NOT NULL,
  next_expected_at TEXT NOT NULL,
  confidence TEXT NOT NULL CHECK (confidence IN ('likely','confirmed','dismissed')),
  updated_at TEXT NOT NULL,
  PRIMARY KEY (provider, account_id, merchant_key)
);
