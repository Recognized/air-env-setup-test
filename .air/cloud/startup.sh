#!/usr/bin/env bash
# Startup script for air-env-setup-test (invoked by the primary repo's startup script).
# Starts the secret-gated Node server in the background on port 8000
# (port 3000 is used by air-env-setup-e2e-sample).
set -euo pipefail

if [ "${AIR_STARTUP_MODE:-}" = warmup ]; then WARMUP=1; else WARMUP=; fi

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
TEST_PORT="${AIR_ENV_SETUP_TEST_PORT:-8000}"
LOG=/tmp/air-env-setup-test.log
cd "$REPO_DIR"

log() { echo "[air-env-setup-test] $*"; }

if ! command -v node >/dev/null 2>&1; then
  log "ERROR: node is not installed (the primary repo's startup script installs it)"; exit 1
fi

if [ -z "${API_KEY:-}" ] || [ -z "${DATABASE_PASSWORD:-}" ]; then
  log "ERROR: secrets API_KEY and/or DATABASE_PASSWORD are empty."
  log "Fill them on the environment configuration page (personal secrets) and restart."
  exit 1
fi

healthcheck() {
  local n=0
  log "waiting for http://127.0.0.1:${TEST_PORT}/ ..."
  until body="$(curl -fsS "http://127.0.0.1:${TEST_PORT}/" 2>/dev/null)" && [ "$body" = "ok" ]; do
    if ! kill -0 "$(cat /tmp/air-env-setup-test.pid 2>/dev/null)" 2>/dev/null; then
      log "ERROR: server process exited; last log lines:"; tail -n 20 "$LOG" || true; return 1
    fi
    n=$((n+1)); [ $((n % 10)) -eq 0 ] && log "still waiting (${n}s)..."
    sleep 1
  done
  log "healthcheck ok: GET / -> $body"
}

if curl -fsS "http://127.0.0.1:${TEST_PORT}/" >/dev/null 2>&1; then
  log "server already answering on port ${TEST_PORT}"
else
  log "starting server on 0.0.0.0:${TEST_PORT} (log: $LOG)"
  PORT="$TEST_PORT" nohup node app.js >"$LOG" 2>&1 &
  echo $! > /tmp/air-env-setup-test.pid
fi

if [ -n "${WARMUP:-}" ]; then healthcheck; fi
log "done"
