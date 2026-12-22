#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/../.."

node --version

if [ -z "$SENTRY_AUTH_TOKEN" ]; then
    echo "No SENTRY_AUTH_TOKEN specified, skip registering the release in Sentry"
else
    npx --yes @sentry/cli releases new "$(git rev-parse HEAD)"
fi

npm test
