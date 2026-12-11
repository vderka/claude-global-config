#!/usr/bin/env bash
# One-line uninstall:
# curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.sh | bash
set -Eeuo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -f "$SCRIPT_PATH" ]]; then
  SCRIPT_DIR="$(cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd -P)"
fi

if [[ -z "$SCRIPT_DIR" || ! -d "$SCRIPT_DIR/.claude/skills" ]]; then
  command -v curl >/dev/null 2>&1 || { echo "Wymagany jest curl." >&2; exit 1; }
  command -v tar >/dev/null 2>&1 || { echo "Wymagany jest tar." >&2; exit 1; }
  TMP_DIR="$(mktemp -d)"
  trap 'rm -rf -- "$TMP_DIR"' EXIT
  ARCHIVE="$TMP_DIR/repository.tar.gz"
  echo "Pobieranie Claude Global Config z GitHuba..."
  curl -fsSL "https://github.com/vderka/claude-global-config/archive/refs/heads/main.tar.gz" -o "$ARCHIVE"
  tar -xzf "$ARCHIVE" --strip-components=1 -C "$TMP_DIR"
  bash "$TMP_DIR/uninstall.sh"
  exit $?
fi

DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
TARGET="$DEST/skills"
MANIFEST="$DEST/.claude-global-config-managed-skills"
PACKAGE_MANIFEST="$DEST/.claude-global-config-manifest.json"

if [[ ! -f "$MANIFEST" ]]; then
  echo "Nie znaleziono manifestu instalacji: $MANIFEST"
  echo "Nie mozna bezpiecznie ustalic, ktore skille naleza do tego pakietu. Niczego nie usunieto."
  exit 0
fi

mapfile -t MANAGED < "$MANIFEST"
declare -A SEEN=()
for name in "${MANAGED[@]}"; do
  [[ "$name" =~ ^[A-Za-z0-9._-]+$ && "$name" != "." && "$name" != ".." ]] || {
    echo "Nieprawidlowa nazwa w manifescie: $name" >&2
    exit 1
  }
  [[ -z "${SEEN[$name]+x}" ]] || { echo "Powtorzona nazwa w manifescie: $name" >&2; exit 1; }
  SEEN["$name"]=1
done

echo "Konfiguracja: $DEST"
echo "Skille zarzadzane przez ten pakiet:"
if (("${#MANAGED[@]}" == 0)); then echo "  (brak)"; fi
for name in "${MANAGED[@]}"; do
  if [[ -d "$TARGET/$name" ]]; then
    echo "  - $name (zostanie usuniety)"
  else
    echo "  - $name (nie istnieje)"
  fi
done
echo
echo "CLAUDE.md nie zostanie usuniety ani zmieniony."
echo "Skille spoza manifestu pozostana nietkniete."
printf 'Usunac wymienione skille i manifest? [t/N] ' > /dev/tty
IFS= read -r answer < /dev/tty || answer=""
[[ "$answer" =~ ^([tT]|[tT][aA][kK]|[yY]|[yY][eE][sS])$ ]] || {
  echo "Anulowano. Nie wykonano zmian."
  exit 0
}

mkdir -p "$DEST"
LOCK="$DEST/.claude-global-config-uninstall.lock"
mkdir "$LOCK" 2>/dev/null || { echo "Inna operacja moze juz dzialac (blokada: $LOCK)." >&2; exit 1; }
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
BACKUP="$DEST/backup-claude-global-config-uninstall-$STAMP"
cleanup() { rmdir "$LOCK" 2>/dev/null || true; }
trap cleanup EXIT
mkdir -m 700 "$BACKUP"

for name in "${MANAGED[@]}"; do
  path="$TARGET/$name"
  if [[ -d "$path" ]]; then
    cp -a -- "$path" "$BACKUP/"
    rm -rf -- "$path"
  fi
done
cp -a -- "$MANIFEST" "$BACKUP/managed-skills-manifest"
rm -f -- "$MANIFEST"
if [[ -f "$PACKAGE_MANIFEST" ]]; then cp -a -- "$PACKAGE_MANIFEST" "$BACKUP/CGC-MANIFEST.json"; rm -f -- "$PACKAGE_MANIFEST"; fi

echo "Deinstalacja zakonczona."
echo "Backup usunietych skilli i manifestu: $BACKUP"
