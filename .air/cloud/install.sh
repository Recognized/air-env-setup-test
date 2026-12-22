#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
if ! timeout 5 docker info >/dev/null 2>&1; then
    setsid sudo dockerd >/tmp/dockerd.log 2>&1 </dev/null &
    timeout 60 bash -c 'until docker info >/dev/null 2>&1; do sleep 1; done'
fi
(cd docker && docker compose pull cache)

if ! command -v jq >/dev/null; then
    sudo apt-get update
    sudo apt-get install -y jq
fi

if [[ -n ${ACME_GITHUB_TOKEN:-} ]]; then
    GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0='' \
    GIT_CONFIG_KEY_1=credential.https://github.com.helper \
    GIT_CONFIG_VALUE_1='!f() { if [ "$1" = get ]; then echo username=x-access-token; echo "password=$ACME_GITHUB_TOKEN"; fi; }; f' \
    GIT_TERMINAL_PROMPT=0 ./scripts/clone-subprojects
fi
for service in orders billing users; do
    if [[ -d $service ]]; then
        (cd "$service" && npm ci && npm test)
    else
        echo "Skipping $service (no checkout or ACME_GITHUB_TOKEN)"
    fi
done
node --test scripts/*.test.js
