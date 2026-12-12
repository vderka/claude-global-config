#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
TEMP_ROOT="$(mktemp -d)"
trap 'rm -rf -- "$TEMP_ROOT"' EXIT

CONFIG_ROOT="$TEMP_ROOT/claude-config"
export CLAUDE_CONFIG_DIR="$CONFIG_ROOT"

# Seed unrelated user data. The installer and uninstaller must preserve it.
mkdir -p "$CONFIG_ROOT/skills/local-user-skill" "$CONFIG_ROOT/agents"
printf '%s\n' '# Local user skill' > "$CONFIG_ROOT/skills/local-user-skill/SKILL.md"
printf '%s\n' '# Local user agent' > "$CONFIG_ROOT/agents/local-user-agent.md"
printf '%s\n' '# User-owned instructions' > "$CONFIG_ROOT/CLAUDE.md.user-backup"

run_interactive() {
  local command="$1"
  # script(1) supplies the controlling TTY required by the explicit confirmation prompts.
  printf 't\n' | script -q -e -c "$command" /dev/null
}

cd "$ROOT"
bash -n install.sh
bash -n uninstall.sh

# Install into an isolated configuration directory.
run_interactive "bash '$ROOT/install.sh'"

test -f "$CONFIG_ROOT/.claude-global-config-managed-skills"
test -f "$CONFIG_ROOT/.claude-global-config-manifest.json"
test -f "$CONFIG_ROOT/CLAUDE.md"
test -d "$CONFIG_ROOT/skills/cgc-backend"
test -f "$CONFIG_ROOT/agents/code-reviewer.md"
test -f "$CONFIG_ROOT/skills/local-user-skill/SKILL.md"
test -f "$CONFIG_ROOT/agents/local-user-agent.md"
test -f "$CONFIG_ROOT/CLAUDE.md.user-backup"

# Uninstall only CGC-owned content; preserve unrelated user data.
run_interactive "bash '$ROOT/uninstall.sh'"

test ! -e "$CONFIG_ROOT/.claude-global-config-managed-skills"
test ! -e "$CONFIG_ROOT/.claude-global-config-manifest.json"
test ! -e "$CONFIG_ROOT/skills/cgc-backend"
test ! -e "$CONFIG_ROOT/agents/code-reviewer.md"
test -f "$CONFIG_ROOT/skills/local-user-skill/SKILL.md"
test -f "$CONFIG_ROOT/agents/local-user-agent.md"
test -f "$CONFIG_ROOT/CLAUDE.md"
test -f "$CONFIG_ROOT/CLAUDE.md.user-backup"

echo "Linux install/uninstall lifecycle smoke test passed."
