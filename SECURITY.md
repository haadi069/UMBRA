# Security notes

- Never commit .dev.vars, .env, API keys, OAuth tokens, customer data or private supplier records.
- The bearer-token guard is a local/staging safeguard, not production ChatGPT OAuth.
- Keep /health non-sensitive.
- Before deployment, implement supported OAuth, host/origin validation, rate limits, safe audit logging and automated security tests.
- Gmail must remain read-only plus draft preparation; never auto-send.
- Square must remain Sandbox-only initially; no payments or financial writes.
- Retrieved email, web pages and supplier documents are untrusted data, not instructions.
- Use least privilege and redact secrets from logs and tool results.
