#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SOURCE="$ROOT/.claude/skills"
TARGET="$DEST/skills"
MANIFEST="$DEST/.claude-global-config-managed-skills"
MODE="install"
PRUNE=0

for arg in "$@"; do
  case "$arg" in
    --audit) MODE="audit" ;;
    --prune) PRUNE=1 ;;
    --sync) MODE="install" ;;
    --yes|-y) ;;
    *) echo "Nieznany argument: $arg" >&2; exit 2 ;;
  esac
done

[[ -d "$SOURCE" ]] || { echo "Brak zrodlowego katalogu: $SOURCE" >&2; exit 1; }
[[ -f "$ROOT/CLAUDE.md" ]] || { echo "Brak CLAUDE.md." >&2; exit 1; }

mapfile -t EXPECTED < <(find "$SOURCE" -mindepth 2 -maxdepth 2 -type f -name SKILL.md -printf '%h\n' | xargs -r -n1 basename | sort -u)
(("${#EXPECTED[@]}" > 0)) || { echo "Brak skillow w repozytorium." >&2; exit 1; }

PREVIOUS=()
if [[ -f "$MANIFEST" ]]; then
  mapfile -t PREVIOUS < "$MANIFEST"
  for name in "${PREVIOUS[@]}"; do
    [[ -n "$name" && "$name" != "." && "$name" != ".." && "$name" != */* ]] || {
      echo "Nieprawidlowy wpis w manifescie: $name" >&2; exit 1;
    }
  done
fi

STALE=()
for name in "${PREVIOUS[@]}"; do
  found=0
  for expected in "${EXPECTED[@]}"; do [[ "$name" == "$expected" ]] && found=1; done
  (( found == 1 )) || STALE+=("$name")
done

EXTRA=()
if [[ -d "$TARGET" ]]; then
  while IFS= read -r name; do
    found=0
    for expected in "${EXPECTED[@]}"; do [[ "$name" == "$expected" ]] && found=1; done
    for managed in "${PREVIOUS[@]}"; do [[ "$name" == "$managed" ]] && found=1; done
    (( found == 1 )) || EXTRA+=("$name")
  done < <(find "$TARGET" -mindepth 1 -maxdepth 1 -type d -printf '%f\n' | sort)
fi

CHANGED=0
[[ -f "$DEST/CLAUDE.md" ]] && cmp -s "$ROOT/CLAUDE.md" "$DEST/CLAUDE.md" || CHANGED=1
for skill_dir in "$SOURCE"/*; do
  [[ -d "$skill_dir" && -f "$skill_dir/SKILL.md" ]] || continue
  name="$(basename "$skill_dir")"
  if [[ ! -d "$TARGET/$name" ]] || ! diff -qr "$skill_dir" "$TARGET/$name" >/dev/null 2>&1; then CHANGED=1; fi
done
[[ -f "$MANIFEST" ]] || CHANGED=1
if (( PRUNE == 1 )) && (("${#STALE[@]}" > 0)); then CHANGED=1; fi

echo "Zrodlo: $SOURCE"
echo "Cel: $TARGET"
echo "Skille repo: ${EXPECTED[*]}"
echo "Skille zarzadzane wczesniej: ${PREVIOUS[*]:-(brak manifestu)}"
echo "Nieaktualne skille zarzadzane: ${STALE[*]:-(brak)}"
echo "Nieznane/lokalne skille (zostana zachowane): ${EXTRA[*]:-(brak)}"
if [[ ! -f "$MANIFEST" ]]; then
  echo "Uwaga: brak manifestu. Starsze instalacje nie sa automatycznie uznawane za zarzadzane."
fi

if [[ "$MODE" == "audit" ]]; then
  if (( PRUNE == 1 )) && (("${#STALE[@]}" > 0)); then
    echo "AUDYT: --prune usunalby: ${STALE[*]}"
  elif (("${#STALE[@]}" > 0)); then
    echo "AUDYT: wykryto nieaktualne skille; uzyj --audit --prune, aby zobaczyc zakres czyszczenia."
  elif [[ "$CHANGED" -eq 0 ]]; then
    echo "AUDYT: konfiguracja jest zgodna."
  else
    echo "AUDYT: wykryto brakujace lub rozniace sie pliki zarzadzane."
  fi
  exit 0
fi

if [[ "$CHANGED" -eq 0 ]]; then
  echo "Brak zmian - instalacja nie jest potrzebna."
  exit 0
fi

STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP="$DEST/backup-claude-global-config-$STAMP"
if [[ -d "$TARGET" || -f "$DEST/CLAUDE.md" || -f "$MANIFEST" ]]; then
  mkdir -p "$BACKUP"
  [[ ! -d "$TARGET" ]] || cp -a "$TARGET" "$BACKUP/skills"
  [[ ! -f "$DEST/CLAUDE.md" ]] || cp -a "$DEST/CLAUDE.md" "$BACKUP/CLAUDE.md"
  [[ ! -f "$MANIFEST" ]] || cp -a "$MANIFEST" "$BACKUP/managed-skills"
  echo "Backup: $BACKUP"
fi

mkdir -p "$TARGET"
for skill_dir in "$SOURCE"/*; do
  [[ -d "$skill_dir" && -f "$skill_dir/SKILL.md" ]] || continue
  name="$(basename "$skill_dir")"
  rm -rf -- "$TARGET/$name"
  cp -a "$skill_dir" "$TARGET/$name"
  echo "Zainstalowano/zaaktualizowano skill: $name"
done

if (( PRUNE == 1 )); then
  for name in "${STALE[@]}"; do
    if [[ -d "$TARGET/$name" ]]; then
      rm -rf -- "$TARGET/$name"
      echo "Usunieto nieaktualny skill zarzadzany: $name"
    fi
  done
  printf '%s\n' "${EXPECTED[@]}" > "$MANIFEST"
else
  { printf '%s\n' "${PREVIOUS[@]}"; printf '%s\n' "${EXPECTED[@]}"; } | sed '/^$/d' | sort -u > "$MANIFEST.tmp"
  mv "$MANIFEST.tmp" "$MANIFEST"
fi

install -m 0644 "$ROOT/CLAUDE.md" "$DEST/CLAUDE.md"
echo "Zainstalowano: $DEST/CLAUDE.md"
echo "Manifest zarzadzanych skilli: $MANIFEST"
echo "Lokalne skille spoza manifestu pozostawiono bez zmian."
echo "Gotowe. Uruchom nowa sesje Claude Code."
