# Sttar — Free Claude Code on Render

This repository runs the **official Free Claude Code (FCC)** server in a Docker
container on Render. The Dockerfile checks out the official FCC repository at a
pinned commit; it does not fork, vendor, or modify FCC's source.

Official upstream:
https://github.com/Alishahryar1/free-claude-code

## What is configured

- Kilo AI Gateway, using its current OpenAI-compatible API base URL.
- Kilo Auto Free plus selected free catalog entries.
- Empty upstream `api_keys` list. No Kilo API key is configured.
- FCC proxy authentication is enabled. The proxy token is a security credential
  for your own hosted FCC instance, **not** an upstream model API key.
- FCC Admin endpoints remain local-only in upstream FCC and are not exposed for
  remote administration.
- Health check: `GET /health`.

## Models

The OpenCode example includes the real Kilo model IDs:
- `kilo-auto/free`
- `reflection/beam-contributor`
- `upstage/solar-mini-4-5-free`
- `prime-intellect/intellect-4:free`

The optional Claude-style picker names are **aliases only**. They route to Kilo
free models and are not Anthropic Claude models. Do not interpret an alias name
as a claim about the underlying model.

Free model inventory, availability, rate limits, and routing can change. Kilo
Auto Free may route to different upstream models over time. Avoid sending
passwords, private source code, personal information, or other confidential
content through free gateways; review the gateway/provider privacy terms first.

## Render deployment

Deploy this repository's `fcc-render` branch as a Docker web service.

Recommended:
- Region: Singapore
- Plan: Free (may sleep after inactivity and cold-start)
- Dockerfile: `./Dockerfile`
- Health-check path: `/health`

Set these environment variables in Render:

| Name | Value |
| --- | --- |
| `HOST` | `0.0.0.0` |
| `PORT` | `10000` |
| `FCC_OPEN_BROWSER` | `false` |
| `PROXY_AUTH_ENABLED` | `true` |
| `ANTHROPIC_AUTH_TOKEN` | Generate a long random secret in Render |
| `MODEL` | `custom_6b24afde62c881919525bd132f874a3c/kilo-auto/free` |
| `FCC_CUSTOM_PROVIDERS` | The JSON below |

```json
[{"provider_id":"custom_6b24afde62c881919525bd132f874a3c","display_name":"Kilo Free","base_url":"https://ai-gateway.kilo.ai/api/v1","api_keys":[],"api_format":"openai_chat","model_ids":["kilo-auto/free","reflection/beam-contributor","upstage/solar-mini-4-5-free","prime-intellect/intellect-4:free"]}]
```

Never commit the proxy token to GitHub. Do not disable proxy authentication.
Only the client proxy API is intended to be reachable remotely. FCC's Admin
routes are protected by its local-only security check.

## OpenCode

Copy `opencode.json.example` into your OpenCode global config and replace
`YOUR-RENDER-SERVICE.onrender.com` with the Render service hostname.

Set the environment variable `FCC_PROXY_TOKEN` on the device running OpenCode
to the same value as Render's `ANTHROPIC_AUTH_TOKEN`.

Example for a shell session:

```sh
export FCC_PROXY_TOKEN='paste-your-render-proxy-token-here'
```

Do not paste the token into chat, source control, or screenshots.

## Free-plan limitations

Render Free services can spin down when idle, so the first request after sleep
may take time. The container filesystem is ephemeral; FCC config is supplied
through environment variables so the Kilo provider and default model survive a
restart, but local session/database state is not durable on the Free plan.

## License

FCC is distributed under AGPL-3.0-only. See the upstream repository for the
license and notices.
