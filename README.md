# Sttar — Free Claude Code Web

This repository runs two processes in one Render web service:

1. The official Free Claude Code (FCC) gateway, bound only to localhost.
2. The official OpenCode v2 server, which serves the browser-based coding UI.

Open the Render service URL in a browser. OpenCode protects the website with HTTP Basic Authentication:
- Username: `opencode`
- Password: the generated `OPENCODE_PASSWORD` value in Render → service → Environment.

The FCC API token stays server-side. The entrypoint maps Render's `ANTHROPIC_AUTH_TOKEN` to `FCC_PROXY_TOKEN` for OpenCode and connects OpenCode to FCC over localhost. Do not place either token in frontend code or GitHub.

## Website deployment

- Service: `sttar-free-claude-code`
- Branch: `fcc-render`
- Region: Singapore
- Plan: Free
- Public web port: Render's `PORT` (10000)
- Private FCC port: `127.0.0.1:8082`
- Working directory: `/workspace`

OpenCode v2 is installed from the official installer during the Docker build. Its browser UI and server are served by `opencode serve`.

## Free models

The OpenCode configuration offers the following models:

| OpenCode model | Upstream model |
| --- | --- |
| `kilo-auto/free` | Kilo Auto Free |
| `reflection/beam-contributor` | Reflection Beam Contributor |
| `upstage/solar-mini-4-5-free` | Upstage Solar Mini 4.5 |
| `prime-intellect/intellect-4:free` | Prime Intellect INTELLECT-4 |

It also exposes FCC picker aliases:
| Alias | Actual upstream |
| --- | --- |
| `claude-fable-5-2` | Kilo Auto Free |
| `claude-opus-5-6` | Prime Intellect INTELLECT-4 Free |
| `claude-sonnet-5-6` | Reflection Beam Contributor |
| `claude-haiku-5-5` | Upstage Solar Mini 4.5 Free |

These Claude names are routing aliases, not Anthropic Claude inference. Free access, rate limits, and model inventory can change. Do not submit private or sensitive data to free providers.

## Notes and limitations

- Render Free services may sleep after inactivity, so the first open/request can take longer.
- The OpenCode workspace and session database live in the container filesystem. On Render Free, they are not durable across rebuilds or instance replacement. Treat this as a temporary workspace; keep important code in GitHub.
- No upstream Kilo API key is configured; the custom provider is set up with an empty `api_keys` list.
- FCC's Admin UI remains local-only and is not exposed publicly.

## OpenCode config examples

- `opencode.json.example` is for a separate OpenCode client connecting to the public FCC API.
- `opencode.web.json` is the internal configuration used by the Render-hosted browser UI.

Official projects:
- FCC: https://github.com/Alishahryar1/free-claude-code
- OpenCode: https://github.com/anomalyco/opencode
