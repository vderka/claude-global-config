#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SOURCE="$ROOT/.claude/skills"
TARGET="$DEST/skills"
MODE="install"

for arg in "$@"; do
  case "$arg" in
    --audit) MODE="audit" ;;
    --sync) MODE="install"; echo "Informacja: --sync jest zgodnościowym aliasem bezpiecznej instalacji; dodatkowe lokalne skille nie będą usuwane." ;;
    --yes|-y) ;;
    *) echo "Nieznany argument: $arg" >&2; exit 2 ;;
  esac
done

[[ -d "$SOURCE" ]] || { echo "Brak źródłowego katalogu: $SOURCE" >&2; exit 1; }
[[ -f "$ROOT/CLAUDE.md" ]] || { echo "Brak CLAUDE.md." >&2; exit 1; }

mapfile -t EXPECTED < <(find "$SOURCE" -mindepth 2 -maxdepth 2 -type f -name SKILL.md -printf '%h\n' | xargs -r -n1 basename | sort)
(("${#EXPECTED[@]}" > 0)) || { echo "Brak skillów w repozytorium." >&2; exit 1; }

LOCAL=()
if [[ -d "$TARGET" ]]; then
  mapfile -t LOCAL < <(find "$TARGET" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
fi
EXTRA=()
for name in "${LOCAL[@]}"; do
  found=0
  for expected in "${EXPECTED[@]}"; do [[ "$name" == "$expected" ]] && found=1; done
  (( found == 1 )) || EXTRA+=("$name")
done

CHANGED=0
[[ -f "$DEST/CLAUDE.md" ]] && cmp -s "$ROOT/CLAUDE.md" "$DEST/CLAUDE.md" || CHANGED=1
for skill_dir in "$SOURCE"/*; do
  [[ -d "$skill_dir" && -f "$skill_dir/SKILL.md" ]] || continue
  name="$(basename "$skill_dir")"
  if [[ ! -d "$TARGET/$name" ]] || ! diff -qr "$skill_dir" "$TARGET/$name" >/dev/null 2>&1; then CHANGED=1; fi
done

echo "Źródło: $SOURCE"
echo "Cel: $TARGET"
echo "Skille repo: ${EXPECTED[*]}"
echo "Dodatkowe lokalne skille (pozostaną bez zmian): ${EXTRA[*]:-(brak)}"

if [[ "$MODE" == "audit" ]]; then
  [[ "$CHANGED" -eq 0 ]] && echo "AUDYT: konfiguracja jest zgodna." || echo "AUDYT: wykryto brakujące lub różniące się pliki zarządzane."
  exit 0
fi

if [[ "$CHANGED" -eq 0 ]]; then
  echo "Brak zmian — instalacja nie jest potrzebna."
  exit 0
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DEST/backup-claude-global-config-$STAMP"
if [[ -d "$TARGET" || -f "$DEST/CLAUDE.md" ]]; then
  mkdir -p "$BACKUP"
  [[ ! -d "$TARGET" ]] || cp -a "$TARGET" "$BACKUP/skills"
  [[ ! -f "$DEST/CLAUDE.md" ]] || cp -a "$DEST/CLAUDE.md" "$BACKUP/CLAUDE.md"
  echo "Backup: $BACKUP"
fi

mkdir -p "$TARGET"
for skill_dir in "$SOURCE"/*; do
  [[ -d "$skill_dir" && -f "$skill_dir/SKILL.md" ]] || continue
  name="$(basename "$skill_dir")"
  rm -rf -- "$TARGET/$name"
  cp -a "$skill_dir" "$TARGET/$name"
  echo "Zainstalowano skill: $name"
done
install -m 0644 "$ROOT/CLAUDE.md" "$DEST/CLAUDE.md"
echo "Zainstalowano: $DEST/CLAUDE.md"
echo "Dodatkowe lokalne skille pozostawiono bez zmian."
echo "Gotowe. Uruchom nową sesję Claude Code."
