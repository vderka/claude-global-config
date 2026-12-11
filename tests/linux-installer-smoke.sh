#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/../.." && pwd -P)"
cd "$ROOT"

bash -n install.sh
bash -n uninstall.sh

if command -v jq >/dev/null 2>&1; then
  jq -e '.schema_version == 1 and .package == "claude-global-config"' CGC-MANIFEST.json >/dev/null
fi

TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT
export CLAUDE_CONFIG_DIR="$TEMP_ROOT/claude-config"
bash install.sh --audit
[[ ! -e "$CLAUDE_CONFIG_DIR" ]]

echo "Linux installer checks passed."
