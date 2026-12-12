#!/usr/bin/env bash
# One-line uninstall:
# curl -fsSL https://raw.githubusercontent.com/vderka/claude-global-config/main/uninstall.sh | bash
set -Eeuo pipefail

SCRIPT_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -f "$SCRIPT_PATH" ]]; then SCRIPT_DIR="$(cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd -P)"; fi
if [[ -z "$SCRIPT_DIR" || ! -d "$SCRIPT_DIR/.claude/skills" || ! -f "$SCRIPT_DIR/CGC-MANIFEST.json" ]]; then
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
TARGET_AGENTS="$DEST/agents"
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
  [[ "$name" =~ ^[A-Za-z0-9._-]+$ && "$name" != "." && "$name" != ".." ]] || { echo "Nieprawidlowa nazwa w manifescie: $name" >&2; exit 1; }
  [[ -z "${SEEN[$name]+x}" ]] || { echo "Powtorzona nazwa w manifescie: $name" >&2; exit 1; }
  SEEN["$name"]=1
done
# Resolve managed agent names from the package manifest. In addition to
# current ownership metadata, accept an exact legacy CGC definition whose
# only differences are the metadata block and pre-cgc skill names.
mapfile -t EXPECTED_AGENTS < <(sed -n '/"agents"[[:space:]]*:[[:space:]]*\\[/,/\\]/p' "$SCRIPT_DIR/CGC-MANIFEST.json" | sed -n 's/^[[:space:]]*"\\([^"]*\\)"[[:space:]]*,*$/\\1/p')
normalize_legacy_agent() {
  sed '/^metadata:$/,/^  package: claude-global-config$/d' "$1" |
    sed -e 's/^  - cgc-backend$/  - backend/' \
        -e 's/^  - cgc-database$/  - database/' \
        -e 's/^  - cgc-design-system$/  - design-system/' \
        -e 's/^  - cgc-devops$/  - devops/' \
        -e 's/^  - cgc-end-session$/  - end-session/' \
        -e 's/^  - cgc-environment-manager$/  - environment-manager/' \
        -e 's/^  - cgc-frontend$/  - frontend/' \
        -e 's/^  - cgc-project-environment-provisioning$/  - project-environment-provisioning/' \
        -e 's/^  - cgc-start-session$/  - start-session/' \
        -e 's/^  - cgc-test-runner$/  - test-runner/' \
        -e 's/^  - cgc-testing$/  - testing/'
}
AGENTS=()
for name in "${EXPECTED_AGENTS[@]}"; do
  file="$TARGET_AGENTS/$name.md"
  [[ -f "$file" ]] || continue
  if grep -Fq 'owner: CGC' "$file" && grep -Fq 'package: claude-global-config' "$file"; then
    AGENTS+=("$name.md")
  elif diff -q <(normalize_legacy_agent "$SCRIPT_DIR/.claude/agents/$name.md") "$file" >/dev/null; then
    AGENTS+=("$name.md")
  fi
done

echo "Konfiguracja: $DEST"
echo "Skille zarzadzane przez ten pakiet:"
if (("${#MANAGED[@]}" == 0)); then echo "  (brak)"; fi
for name in "${MANAGED[@]}"; do
  if [[ -d "$TARGET/$name" ]]; then echo "  - $name (zostanie usuniety)"; else echo "  - $name (nie istnieje)"; fi
done
echo "Agenci oznaczeni jako zarzadzani przez CGC:"
if (("${#AGENTS[@]}" == 0)); then echo "  (brak; pozostale definicje zostana zachowane)"; fi
for name in "${AGENTS[@]}"; do echo "  - $name"; done
echo "CLAUDE.md nie zostanie usuniety ani zmieniony."
echo "Skille i agenci spoza pakietu pozostana nietkniete."
[[ -r /dev/tty ]] || { echo "Brak terminala interaktywnego; niczego nie usunieto." >&2; exit 1; }
printf 'Usunac wymienione skille, agenty i manifesty CGC? [t/N] ' > /dev/tty
IFS= read -r answer < /dev/tty || answer=""
[[ "$answer" =~ ^([tT]|[tT][aA][kK]|[yY]|[yY][eE][sS])$ ]] || { echo "Anulowano. Nie wykonano zmian."; exit 0; }

mkdir -p "$DEST"
LOCK="$DEST/.claude-global-config-uninstall.lock"
mkdir "$LOCK" 2>/dev/null || { echo "Inna operacja moze juz dzialac (blokada: $LOCK)." >&2; exit 1; }
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
BACKUP="$DEST/backup-claude-global-config-uninstall-$STAMP"
REMOVED_SKILLS=()
REMOVED_AGENTS=()
MANIFEST_REMOVED=0
PACKAGE_MANIFEST_REMOVED=0
rollback_uninstall() {
  local status=$?
  local failed=0
  if (( status != 0 )); then
    for name in "${REMOVED_SKILLS[@]}"; do
      if [[ -d "$BACKUP/$name" ]]; then mkdir -p "$TARGET"; cp -a "$BACKUP/$name" "$TARGET/" || failed=1; fi
    done
    for name in "${REMOVED_AGENTS[@]}"; do
      if [[ -f "$BACKUP/agents/$name" ]]; then mkdir -p "$TARGET_AGENTS"; cp -a "$BACKUP/agents/$name" "$TARGET_AGENTS/" || failed=1; fi
    done
    if (( MANIFEST_REMOVED == 1 )) && [[ -f "$BACKUP/managed-skills-manifest" ]]; then cp -a "$BACKUP/managed-skills-manifest" "$MANIFEST" || failed=1; fi
    if (( PACKAGE_MANIFEST_REMOVED == 1 )) && [[ -f "$BACKUP/CGC-MANIFEST.json" ]]; then cp -a "$BACKUP/CGC-MANIFEST.json" "$PACKAGE_MANIFEST" || failed=1; fi
    if (( failed == 0 )); then echo "Deinstalacja przerwana; przywrocono usuniete elementy. Backup: $BACKUP" >&2
    else echo "BLAD KRYTYCZNY: rollback niepelny. Reczna weryfikacja wymagana. Backup: $BACKUP" >&2; fi
  fi
  rmdir "$LOCK" 2>/dev/null || true
  return "$status"
}
trap rollback_uninstall EXIT
mkdir -m 700 "$BACKUP"
mkdir -p "$BACKUP/agents"
for name in "${MANAGED[@]}"; do
  path="$TARGET/$name"
  if [[ -d "$path" ]]; then
    cp -a "$path" "$BACKUP/"
    REMOVED_SKILLS+=("$name")
    rm -rf -- "$path"
  fi
done
for name in "${AGENTS[@]}"; do
  path="$TARGET_AGENTS/$name"
  cp -a "$path" "$BACKUP/agents/"
  REMOVED_AGENTS+=("$name")
  rm -f -- "$path"
done
cp -a "$MANIFEST" "$BACKUP/managed-skills-manifest"
rm -f -- "$MANIFEST"
MANIFEST_REMOVED=1
if [[ -f "$PACKAGE_MANIFEST" ]]; then
  cp -a "$PACKAGE_MANIFEST" "$BACKUP/CGC-MANIFEST.json"
  rm -f -- "$PACKAGE_MANIFEST"
  PACKAGE_MANIFEST_REMOVED=1
fi
echo "Deinstalacja zakonczona."
echo "Backup usunietych skilli, agentow i manifestow: $BACKUP"
