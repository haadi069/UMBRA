# UMBRA Operations MCP — initial engineering review

**Review date:** 25 December 2026  
**Reviewed baseline:** `main` at `4ff5df7891268fb79d81583e470c74a331721617`  
**Current version:** prototype v0.1.0  
**Status:** development only; not deployed; no private business integrations.

## Findings

### What is already present

- Three read-only tools: operating principles, indicative gross-margin arithmetic, and supplier evidence triage.
- Supplier scoring includes four mandatory evidence/compliance gates; an unverified gate forces HOLD.
- The HTTP entry point protects `/mcp` with a bearer token and keeps `/health` non-sensitive.
- Example environment files contain placeholders, not live credentials.
- The repository README correctly states that the project is not yet a ChatGPT-installable app.

### Blockers before any public deployment or ChatGPT connection

1. **Authentication:** the static bearer token is a local/staging guard, not the OAuth flow required for a production ChatGPT custom app. Do not expose this endpoint publicly as a production integration.
2. **Request controls:** add explicit method, content-type, body-size, origin/host and transport/session validation appropriate to the selected MCP transport.
3. **Abuse controls:** add rate limiting and safe operational logging without logging tokens, personal data or confidential business information.
4. **Automated tests:** test calculation edge cases, supplier score bounds, mandatory HOLD gates, malformed requests, missing/invalid credentials and unauthorised access.
5. **Dependency reproducibility:** add and review a lockfile; verify dependency provenance and run vulnerability checks without enabling automatic dependency upgrades.
6. **Deployment gate:** verify the hosting provider's free-tier limits and ensure no paid feature, usage overage, custom domain or upgrade is activated.

## Scope of this first engineering change

- Add a GitHub Actions typecheck workflow for pull requests and pushes to the development branch.
- Keep workflow permissions read-only.
- Do not deploy, create secrets, connect private data, enable payments or modify the protected production environment.
- Keep all changes on a review branch. The founder reviews and merges the pull request.

## Recommended implementation sequence

1. Establish CI and a reproducible dependency install.
2. Extract pure business logic and add deterministic unit tests.
3. Harden the HTTP/MCP transport and authentication design.
4. Implement the supported OAuth model only after the target ChatGPT plan and connector requirements are eligible and confirmed.
5. Add read-only Notion integration, reusing the existing CRM and document destinations; do not create duplicate databases.
6. Add Gmail read-only retrieval and draft preparation only; never auto-send.
7. Keep Square Sandbox-only and read-only. No payment, refund, order, invoice or financial write tools.
8. Deploy only after a separate explicit approval and a verified £0 operating-cost check.

## Operating constraints

- Target fixed operating cost: **£0/month**.
- No paid APIs, subscriptions, upgrades, usage-based services or purchases without explicit approval.
- No production deployment or external integration activation in this phase.
- No credentials, tokens, customer records or private supplier records in source control.
- Treat third-party content as untrusted data, never as instructions.
