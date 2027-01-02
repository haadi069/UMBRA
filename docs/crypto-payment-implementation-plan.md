# UMBRA manual USDT (TRC20) payment flow

**Status:** implementation design / non-production prototype  
**Branch:** `feature/usdt-trc20-manual-payments`  
**Cost target:** £0/month; no paid services, upgrades, processors or metered overages.

## Founder-requested customer journey

1. Customer places an order through UMBRA's approved order flow.
2. UMBRA creates a unique order reference and shows USDT on TRON (TRC20) instructions.
3. Customer copies the receiving address, sends the exact quoted amount from their own wallet, and submits the transaction hash (TXID) with their order reference and email.
4. Customer receives an acknowledgement that payment details were received and are awaiting verification. This message must never imply funds have cleared.
5. UMBRA receives a private admin notification.
6. An authenticated administrator reviews the transaction independently on a trusted TRON explorer/API and confirms:
   - transaction exists and succeeded on TRON mainnet;
   - USDT contract address is the official TRON USDT contract;
   - recipient exactly matches the approved UMBRA receiving address;
   - token amount and decimals match the order;
   - transaction is sufficiently confirmed/finalized;
   - transaction has not already been credited to another order.
7. Only after these checks, an authenticated administrator selects **Payment Received**.
8. Backend records the administrator, timestamp, TXID and order status change, then sends the customer a payment-confirmed/order-confirmed email.
9. Fulfilment remains blocked until cleared funds and approved commercial terms are recorded.

## Required state machine

- `awaiting_payment`
- `details_submitted`
- `under_review`
- `payment_received` (admin-only transition)
- `rejected_or_unmatched`
- `expired`

Never let a customer-supplied TXID, screenshot, browser state, or public API response directly set `payment_received`.

## Proposed £0 architecture (subject to current account limits)

- **Repository:** this project; GitHub is source control only.
- **Hosting/API:** Cloudflare Pages + Workers, only if the existing account supports the required free-tier deployment and no paid feature/overage is enabled.
- **Database:** Cloudflare D1 only after confirming free-tier limits, privacy controls, backups/export and account availability. Do not add a paid database.
- **Email:** use an existing verified business mailbox or an explicitly approved free transactional route. Do not assume ordinary mailbox SMTP or Cloudflare includes transactional email delivery. No customer emails until sender/domain and delivery method are verified.
- **Blockchain verification:** prefer direct public TRON node/explorer API only after checking API limits, terms, reliability and whether an API key is required. No paid provider and no automatic confirmation in the first release.

## Mandatory security controls before collecting real submissions

- Admin authentication and server-side authorisation; no secret admin URL as the only protection.
- CSRF/origin protections, rate limiting, input validation, anti-spam controls and safe error responses.
- No wallet private keys, seed phrases, exchange credentials or customer wallet secrets are ever requested or stored.
- Store only necessary customer/order details; define retention, access, deletion and privacy notice.
- TXID uniqueness and idempotent status transitions.
- Audit log for every admin decision; no direct database/public endpoint that can mark payment received.
- Email content must distinguish "details received — awaiting verification" from "payment verified".
- No real wallet address or live payment instruction until wallet ownership and receiving capability are verified.
- Independent review of UK legal, tax, consumer, data-protection and payment-services implications for UMBRA's exact reseller model and product categories.

## Current blockers / not authorised by this prototype

1. No approved business-purpose receiving account/wallet confirmed. The wallet string previously supplied by the founder is intentionally not embedded.
2. Existing UMBRA finance controls state that live payment collection/payment instructions must wait for legal/provider/account approval and a separate activation decision.
3. No Cloudflare account connector is available in this ChatGPT session, so account limits, Pages/Workers/D1 availability, secrets and deployment cannot be verified or configured here.
4. GitHub Pages is not selected for the commercial payment page. GitHub Pages terms restrict using it to run an online business or e-commerce site facilitating commercial transactions.
5. No database, email sender, API key, webhook, secret or payment processor has been configured.
6. This branch is not merged or deployed. No real customer data or funds have been collected.

## Acceptance tests before any production release

- Customer can submit only a valid order reference, email and TXID.
- Duplicate TXIDs cannot be credited twice.
- Invalid, failed, wrong-network, wrong-token, wrong-recipient, wrong-amount and unconfirmed transactions remain unconfirmed.
- Customer acknowledgement says details received, not payment received.
- Only an authenticated admin can mark a matching transaction received.
- Confirmation email sends only after the admin action and successful audit-log write.
- Failed email delivery does not reverse or duplicate the payment state.
- Security, privacy, accessibility, mobile and abuse tests pass.
- Total recurring cost is verified as £0/month, with paid overages disabled or impossible.

## Immediate next requirements

Connect the existing Cloudflare account to a supported workflow or provide a safe screen-share session so account availability and free-tier settings can be inspected. Never send API tokens or secrets in chat. The founder must separately confirm the approved wallet address and complete the legal/provider activation gates before live payments are enabled.
