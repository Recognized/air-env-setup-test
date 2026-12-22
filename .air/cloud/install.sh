#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

for service in orders billing users; do
    if [[ -f "$service/package.json" ]]; then
        (cd "$service" && npm ci && npm test)
    fi
done

.air/cloud/start.sh
node --test scripts/*.test.js
