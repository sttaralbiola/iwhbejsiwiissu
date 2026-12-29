#!/bin/sh
set -eu

: "${ANTHROPIC_AUTH_TOKEN:?Render must provide ANTHROPIC_AUTH_TOKEN}"
: "${OPENCODE_PASSWORD:?Render must provide OPENCODE_PASSWORD}"

# Keep FCC private inside this container. The browser reaches only OpenCode.
export FCC_PROXY_TOKEN="$ANTHROPIC_AUTH_TOKEN"

HOST=127.0.0.1 PORT=8082 FCC_OPEN_BROWSER=false fcc-server &
FCC_PID=$!
OPENCODE_PID=""

cleanup() {
  if [ -n "$OPENCODE_PID" ]; then
    kill "$OPENCODE_PID" 2>/dev/null || true
  fi
  kill "$FCC_PID" 2>/dev/null || true
  wait "$OPENCODE_PID" 2>/dev/null || true
  wait "$FCC_PID" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# Do not expose the web UI until the local FCC model gateway is ready.
attempt=0
until curl -fsS http://127.0.0.1:8082/health >/dev/null 2>&1; do
  if ! kill -0 "$FCC_PID" 2>/dev/null; then
    echo "FCC server exited before becoming healthy." >&2
    wait "$FCC_PID" || true
    exit 1
  fi
  attempt=$((attempt + 1))
  if [ "$attempt" -ge 60 ]; then
    echo "FCC server did not become healthy within 60 seconds." >&2
    exit 1
  fi
  sleep 1
done

cd /workspace
opencode serve --hostname 0.0.0.0 --port "${PORT:-10000}" &
OPENCODE_PID=$!
wait "$OPENCODE_PID"
