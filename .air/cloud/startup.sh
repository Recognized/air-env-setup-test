#!/usr/bin/env bash
set -e

if ! command -v jq >/dev/null; then
    sudo apt-get update -q
    sudo apt-get install -y -q jq
fi

# A snapshot keeps no process, so the daemon starts in a session and not in a warm-up.
if [ "$AIR_STARTUP_MODE" != warmup ]; then
    docker info >/dev/null 2>&1 || (setsid sudo dockerd >/tmp/dockerd.log 2>&1 &)
    timeout 30 sh -c 'until docker info >/dev/null 2>&1; do sleep 1; done' ||
        { echo "dockerd did not start in 30 seconds:"; cat /tmp/dockerd.log; exit 1; }
    if [ -n "$REGISTRY_PASSWORD" ]; then
        echo "$REGISTRY_PASSWORD" | docker login ghcr.io -u "$REGISTRY_USERNAME" --password-stdin
    fi
fi

if [ -z "$ACME_BOT_TOKEN" ]; then
    echo "No ACME_BOT_TOKEN specified, skip subprojects clone"
    exit 0
fi

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"

ASKPASS_SCRIPT=$(mktemp)
trap 'rm -f "$ASKPASS_SCRIPT"' EXIT
cat > "$ASKPASS_SCRIPT" <<EOF
#!/bin/sh
echo "$ACME_BOT_TOKEN"
EOF
chmod +x "$ASKPASS_SCRIPT"

echo "Cloning subprojects"
GIT_ASKPASS="$ASKPASS_SCRIPT" \
GIT_TERMINAL_PROMPT=0 \
GIT_URL_PREFIX_OVERRIDE="https://x-access-token@github.com/" \
  "$ROOT_DIR/scripts/clone-subprojects"
