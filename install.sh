#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "\${BASH_SOURCE[0]}")" && pwd)"
DEST="\${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SOURCE="$ROOT/.claude/skills"
TARGET="$DEST/skills"
MODE="install"; ASSUME_YES=0
for arg in "$@"; do case "$arg" in --audit) MODE="audit";; --sync) MODE="sync";; --yes|-y) ASSUME_YES=1;; *) echo "Nieznany argument: $arg" >&2; exit 2;; esac; done
[[ -d "$SOURCE" ]] || { echo "Brak źródłowego katalogu: $SOURCE" >&2; exit 1; }
[[ -f "$ROOT/CLAUDE.md" ]] || { echo "Brak CLAUDE.md." >&2; exit 1; }
mapfile -t EXPECTED < <(find "$SOURCE" -mindepth 2 -maxdepth 2 -type f -name SKILL.md -printf '%h\n' | xargs -r -n1 basename | sort)
(("\${#EXPECTED[@]}" > 0)) || { echo "Brak skillów w repozytorium." >&2; exit 1; }
if [[ "$MODE" != "audit" ]]; then mkdir -p "$TARGET"; fi
if [[ -d "$TARGET" ]]; then mapfile -t LOCAL < <(find "$TARGET" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort); fi
EXTRA=()
for name in "\${LOCAL[@]}"; do [[ " \${EXPECTED[*]} " =~ " \${name} " ]] || EXTRA+=("$name"); done
echo "Źródło: $SOURCE"; echo "Cel: $TARGET"; echo "Skille repo: \${EXPECTED[*]}"; echo "Dodatkowe lokalne skille: \${EXTRA[*]:-(brak)}"
if [[ "$MODE" == "audit" ]]; then [[ \${#EXTRA[@]} -eq 0 ]] || echo "AUDYT: znaleziono lokalne skille spoza repo."; exit 0; fi
if [[ "$MODE" == "sync" && \${#EXTRA[@]} -gt 0 && "$ASSUME_YES" -ne 1 ]]; then
  read -r -p "Synchronizacja usunie powyższe dodatkowe katalogi po backupie. Kontynuować? [y/N] " answer
  [[ "$answer" == "y" || "$answer" == "Y" ]] || { echo "Anulowano."; exit 0; }
fi
STAMP="$(date +%Y%m%d-%H%M%S)"; BACKUP="$DEST/backup-claude-global-config-$STAMP"
if [[ -d "$TARGET" || -f "$DEST/CLAUDE.md" ]]; then
  mkdir -p "$BACKUP"; [[ ! -d "$TARGET" ]] || cp -a "$TARGET" "$BACKUP/skills"; [[ ! -f "$DEST/CLAUDE.md" ]] || cp -a "$DEST/CLAUDE.md" "$BACKUP/CLAUDE.md"; echo "Backup: $BACKUP"
fi
if [[ "$MODE" == "sync" ]]; then for name in "\${EXTRA[@]}"; do rm -rf -- "$TARGET/$name"; echo "Usunięto dodatkowy skill: $name"; done; fi
for skill_dir in "$SOURCE"/*; do [[ -d "$skill_dir" && -f "$skill_dir/SKILL.md" ]] || continue; name="$(basename "$skill_dir")"; rm -rf -- "$TARGET/$name"; cp -a "$skill_dir" "$TARGET/$name"; echo "Zainstalowano: $name"; done
install -m 0644 "$ROOT/CLAUDE.md" "$DEST/CLAUDE.md"
echo "Zainstalowano: $DEST/CLAUDE.md"; echo "Gotowe. Uruchom nową sesję Claude Code."
