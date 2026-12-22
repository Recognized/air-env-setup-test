#!/usr/bin/env bash
set -e

ROOT_DIR="$(cd "$(dirname "$0")/../.." && pwd)"

node --version

if [ -z "$SUBPROJECTS_TOKEN" ]; then
    echo "No SUBPROJECTS_TOKEN specified, skip subprojects clone"
    exit 0
fi

ASKPASS_SCRIPT=$(mktemp)
trap 'rm -f "$ASKPASS_SCRIPT"' EXIT
cat > "$ASKPASS_SCRIPT" <<EOF
#!/bin/sh
echo "$SUBPROJECTS_TOKEN"
EOF
chmod +x "$ASKPASS_SCRIPT"

echo "Cloning subprojects"
GIT_ASKPASS="$ASKPASS_SCRIPT" GIT_TERMINAL_PROMPT=0 GIT_URL_PREFIX_OVERRIDE="https://x-access-token@github.com/" \
  "$ROOT_DIR/scripts/clone-subprojects"
