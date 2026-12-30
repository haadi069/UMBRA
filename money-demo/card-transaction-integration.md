# UMBRA Money — Automatic Card Transaction Tracking Integration Contract

Status: implementation preparation only · 30 December 2026
Scope: future authorised card programme and secure transaction feed
Cost constraint: £0/month during prototype; no provider, API, hosting, application or contract spend without founder approval.

## Customer outcome

When a customer pays a merchant using an issued UMBRA card, UMBRA should receive the posted card transaction automatically, add it to Activity, and recognise likely recurring subscriptions or bills. Customers should not need to manually enter purchases made with their UMBRA card.

## What is implemented in the public demo

- Cards screen explains the planned automatic transaction tracking and shows that no feed is connected.
- A normalised transaction-ingestion adapter is prepared for future integration.
- Merchant matching uses a normalised merchant key.
- Two observed card purchases from the same merchant can establish a likely weekly, monthly or annual recurring pattern.
- Recognised entries are added to the Subscriptions or Bills tracker, with an estimated next date.
- Repeated event IDs are ignored to prevent duplicate records.
- Card-feed-recognised entries are tracking-only and are excluded from the demo's simulated recurring-payment debit engine.
- The demo adapter listens for a browser custom event for local testing only. This is not a secure integration and does not receive actual card transactions.

## Backend foundation prepared on the feature branch

- `src/index.ts` now contains a provider-neutral `POST /webhooks/card` route.
- Requests require HMAC-SHA256 over `provider.timestamp.rawBody`, a signed timestamp within five minutes, and a canonical event schema. The provider identifier is included in the signature input to prevent header substitution.
- Event receipts are idempotent by provider + provider event ID, with a unique receipt nonce guarding the transaction upsert against duplicate-event payload changes.
- Transaction records are upserted by provider + transaction ID and retain lifecycle state.
- Repeated posted merchant activity can create/update a `likely` recurring candidate. Subscription candidates require matching currency and an amount within a 15% tolerance (or 100 minor units); utility/bill categories may vary in amount and are kept as bill candidates.
- D1 schema is in `migrations/0001_card_tracking.sql`, including the receipt nonce column.
- `CARD_DB` and `CARD_WEBHOOK_SECRET` are optional environment bindings; without both the route returns 503.
- No D1 database, webhook secret, provider adapter, production account mapping or deployment has been configured.

The generic HMAC envelope is an internal adapter contract, not a claim that any card issuer uses this signature format. A provider-specific adapter must verify the issuer's actual webhook signature and translate its event format before forwarding a canonical event. The adapter must derive the internal account mapping from trusted provider programme data, not accept arbitrary client-supplied account IDs.

## Required production architecture

1. Card issuer/processor sends transaction lifecycle events to a UMBRA-controlled HTTPS backend webhook.
2. Backend verifies the provider signature, authenticates the source, validates the programme/account mapping and rejects replayed or malformed events.
3. Backend stores the raw provider event securely with a retention policy, then maps it to a canonical transaction.
4. Canonical transaction is committed idempotently using provider + account + transaction/event identifiers. Pending, authorised, posted, reversed, refunded and chargeback states must be handled distinctly.
5. Posted transactions are sent to the customer transaction service and recurring-payment detector.
6. Recurring detection uses stable merchant identifiers where available (merchant ID, network merchant data, descriptor normalisation), amount tolerance, currency, cadence, historical confidence and exceptions.
7. A candidate is labelled “likely recurring” until confidence is sufficient. Variable utility/direct-debit bills must be distinguished from fixed-price subscriptions. A single purchase must never be called recurring.
8. Customer receives a clear notification or in-app update; customer can correct category, dismiss false positives, pause tracking or mark cancelled.
9. Backend persists the transaction, merchant history, recurrence prediction and audit trail. The mobile/web UI reads authenticated API data; it does not hold provider secrets or serve as the system of record.

## Canonical event contract (backend-to-domain layer)

Required fields:
- providerEventId: unique provider event identifier
- transactionId: stable transaction identifier
- accountId: internal UMBRA account identifier
- cardToken: internal token reference only; never PAN or CVV
- merchantName: provider merchant display name
- merchantId: stable merchant identifier when supplied
- amountMinor: integer minor units (e.g. pence)
- currency: ISO 4217 code
- status: pending | authorised | posted | reversed | refunded | chargeback
- occurredAt: ISO 8601 timestamp
- category: optional provider category / MCC mapping
- cardLast4: optional display-only last four digits

Never ingest or store full card numbers, CVV, PIN, online banking credentials or authentication secrets in the browser or this event model.

## Recurrence rules

- Match merchant identity first; do not rely on display name alone when a stable merchant identifier exists.
- Candidate cadence windows: weekly 6–8 days; monthly 25–35 days; annual 350–380 days. Expand only with evidence and a documented confidence model.
- Compare amounts with a configurable tolerance. Variable bills need a separate classifier and must not be misrepresented as fixed subscriptions.
- Store observed dates, amount history, confidence, source and next expected date.
- Update predictions when a new posted transaction arrives. Do not initiate or simulate a payment from a tracking record.
- Handle refunds, reversals, cancellations, merchant descriptor changes, skipped cycles, free trials and payment failures.
- Ask the customer to confirm ambiguous candidates; never silently create a payment mandate.

## Security, regulatory and launch gates

- This repository's GitHub Pages demo is static and public. It must never receive real card data, customer data, provider webhooks, API secrets or production credentials.
- A production webhook, API, database, identity/access controls, encryption, monitoring, backups, incident response, PCI DSS scope assessment and provider security review are required.
- Card issuing/processing must be provided through an appropriately authorised and contracted programme/provider, or under the permissions and arrangements UMBRA is lawfully entitled to use.
- UMBRA currently has no financial-services permissions. This prototype does not issue cards, provide payment services, hold customer funds or perform live transaction monitoring.
- Provider selection, fees, contracts, applications, external engagement and any deployment with real data require separate founder approval.
- Preserve UMBRA's £0/month constraint; do not assume a provider or production integration can be free.

## Acceptance tests before any live launch

- A posted card purchase appears once in Activity.
- Duplicate and replayed provider events do not duplicate transactions.
- Pending authorisations do not create settled spend or confirmed recurring entries.
- Reversals/refunds update the original transaction correctly.
- Two or more matching historical payments create a labelled recurring candidate with explainable cadence.
- Variable bills are not labelled as fixed subscriptions.
- A new transaction updates next expected date without causing a second debit.
- Tracking-only records never trigger payment execution.
- Customer can correct, dismiss, pause tracking or mark a recurring item cancelled.
- Data persists server-side and is visible across customer devices after secure sign-in.
- No real cardholder data or secrets appear in GitHub Pages, browser storage, logs or client code.
