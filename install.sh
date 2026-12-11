#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SOURCE="$ROOT/.claude/skills"

if [[ ! -d "$SOURCE" ]]; then
  echo "Nie znaleziono katalogu skills: $SOURCE" >&2
  exit 1
fi

copy_with_backup() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" ]]; then
    local backup="${dst}.backup.$(date +%Y%m%d%H%M%S)"
    cp -a "$dst" "$backup"
    echo "Backup: $backup"
  fi
  cp -a "$src" "$dst"
  echo "Installed: $dst"
}

while IFS= read -r -d '' skill_file; do
  skill_dir="$(dirname "$skill_file")"
  skill_name="$(basename "$skill_dir")"
  copy_with_backup "$skill_dir" "$DEST/skills/$skill_name"
done < <(find "$SOURCE" -mindepth 2 -maxdepth 2 -type f -name SKILL.md -print0)

echo
echo "Skills installed in: $DEST/skills"
echo "Uruchom ponownie Claude Code lub rozpocznij nową sesję."
