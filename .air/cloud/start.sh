#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

ready() {
    [[ "$(curl --noproxy localhost -fsS --max-time 2 "http://localhost:${PORT:-3000}/" -w '%{http_code}' 2>/dev/null)" == $'ok\n200' ]]
}

healthcheck() {
    local deadline=$((SECONDS + 60))
    until ready; do
        if (( SECONDS >= deadline )); then
            echo "Server failed to start. Check /tmp/acme-web.log" >&2
            return 1
        fi
        sleep 1
    done
}

if ! ready; then
    nohup npm start </dev/null >/tmp/acme-web.log 2>&1 &
fi
healthcheck
