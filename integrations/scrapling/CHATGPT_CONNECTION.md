# Connecting UMBRA Python tools to ChatGPT

Status checked: 25 December 2026.

## Important account limitation

The current ChatGPT account is on the Free plan. OpenAI's current Help Center states that custom MCP server connections are available on ChatGPT Business and Enterprise/Edu workspaces, on ChatGPT web. It does not list Free or individual personal plans as eligible for custom MCP connections.

OpenAI also states that custom MCP servers cannot be connected directly from ChatGPT mobile. The setup flow is web-only.

Official source: https://help.openai.com/en/articles/12584461-connecting-custom-mcp-servers-in-chatgpt

Therefore, this repository cannot currently be installed as a custom MCP app in the user's ChatGPT Free account. This is an account/product eligibility limitation, not a missing Python package or GitHub setting. Do not promise that installing Scrapling locally or adding files to GitHub will make its tools appear in ChatGPT.

## What exists now

- The TypeScript Cloudflare Worker remains the main UMBRA application.
- Scrapling is documented as an optional Python sidecar under this directory.
- The current Scrapling example launches a local stdio MCP process. That does not automatically create a remote ChatGPT connection.
- No Python package is installed in a live runtime.
- No MCP endpoint is hosted, deployed, or connected to ChatGPT.

## Requirements before a future ChatGPT connection

1. An account/workspace eligible to create custom MCP connections, and access to ChatGPT web.
2. A remote MCP endpoint reachable over public HTTPS, or an available Secure MCP Tunnel.
3. A transport and protocol implementation supported by the ChatGPT custom MCP connection flow.
4. Strong authentication and least-privilege access. Prefer OAuth where appropriate; never put secrets in GitHub.
5. A deliberately restricted UMBRA tool surface. Do not expose Scrapling's entire upstream browser/action toolset. Start with public-data-only, read-only search/fetch operations.
6. Prompt-injection handling, request limits, audit logging that excludes secrets, tests, and a clear privacy notice.
7. A hosting/runtime arrangement that is genuinely £0/month and whose quotas and dependencies have been verified.

## Safe future connection procedure

When all prerequisites are satisfied:

1. Review the server source, dependencies, license, tool schemas and security tests.
2. Obtain separate approval before any external deployment or hosting.
3. Deploy only after confirming that the chosen free tier has no mandatory payment method, paid add-on, or metered overage risk.
4. In ChatGPT web, open Plugins, choose Add custom MCP server, provide the HTTPS endpoint or Secure MCP Tunnel, configure authentication, review the risk warning, and create the plugin.
5. Test only read-only tools first. Keep any write, browser interaction, messaging, payment, account creation or remote mutation tools disabled.
6. Verify that the tool list appears in a new ChatGPT conversation and document the exact working setup.

## Current decision

Keep the UMBRA target at £0/month. Do not upgrade the ChatGPT plan, buy hosting, create a paid API account, deploy a public endpoint, expose credentials, or change permissions without explicit approval. Until the account eligibility and hosting constraints change, use the existing GitHub connection to inspect and edit source code; do not claim that ChatGPT can execute the Python sidecar from this repository.
