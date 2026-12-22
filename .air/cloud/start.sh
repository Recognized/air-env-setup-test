#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../../docker"

healthcheck() {
    timeout 60 bash -c 'until docker compose exec -T cache redis-cli ping | grep -qx PONG; do sleep 1; done'
}

if ! docker info >/dev/null 2>&1; then
    setsid sudo dockerd >/tmp/dockerd.log 2>&1 </dev/null &
    timeout 60 bash -c 'until docker info >/dev/null 2>&1; do sleep 1; done'
fi
timeout 120 docker compose up -d cache
healthcheck
