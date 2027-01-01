#!/usr/bin/env bash
# Supports direct execution from a checkout and the single-command curl | bash installer.
SCRIPT_PATH="${BASH_SOURCE[0]:-}"
SCRIPT_DIR=""
if [[ -f "$SCRIPT_PATH" ]]; then
  SCRIPT_DIR="$(cd -- "$(dirname -- "$SCRIPT_PATH")" && pwd -P)"
fi
# A downloaded install.sh may exist locally (for example /tmp/install.sh), but
# it is not a checkout. Bootstrap unless the repository payload is beside it.
if [[ -z "$SCRIPT_DIR" || ! -d "$SCRIPT_DIR/.claude/skills" || ! -f "$SCRIPT_DIR/CLAUDE.md" ]]; then
  set -Eeuo pipefail
  command -v curl >/dev/null 2>&1 || { echo "Wymagany jest curl." >&2; exit 1; }
  command -v tar >/dev/null 2>&1 || { echo "Wymagany jest tar." >&2; exit 1; }
  REF="main"
  BOOTSTRAP_ARGS=()
  while (($#)); do
    case "$1" in
      --ref)
        (($# >= 2)) || { echo "Brak wartosci dla --ref." >&2; exit 2; }
        REF="$2"
        shift 2
        ;;
      *) BOOTSTRAP_ARGS+=("$1"); shift ;;
    esac
  done
  [[ "$REF" =~ ^[A-Za-z0-9._/-]+$ && "$REF" != -* && "$REF" != *..* ]] || { echo "Nieprawidlowa wartosc --ref." >&2; exit 2; }
  TMP_DIR="$(mktemp -d)"
  cleanup_download() { rm -rf -- "$TMP_DIR"; }
  trap cleanup_download EXIT
  ARCHIVE_URL="https://github.com/vderka/claude-global-config/archive/${REF}.tar.gz"
  echo "Pobieranie Claude Global Config z GitHuba..."
  ARCHIVE_FILE="$TMP_DIR/claude-global-config.tar.gz"
  curl -fsSL "$ARCHIVE_URL" -o "$ARCHIVE_FILE"
  tar -xzf "$ARCHIVE_FILE" --strip-components=1 -C "$TMP_DIR"
  if ! bash -n "$TMP_DIR/install.sh"; then
    echo "Pobrany install.sh ma niepoprawna skladnie Bash. Przerwano przed instalacja." >&2
    exit 1
  fi
  bash "$TMP_DIR/install.sh" "${BOOTSTRAP_ARGS[@]}"
  exit $?
fi
set -Eeuo pipefail

ROOT="$SCRIPT_DIR"
DEST="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SOURCE="$ROOT/.claude/skills"
TARGET="$DEST/skills"
SOURCE_AGENTS="$ROOT/.claude/agents"
TARGET_AGENTS="$DEST/agents"
MANIFEST="$DEST/.claude-global-config-managed-skills"
PACKAGE_MANIFEST="$DEST/.claude-global-config-manifest.json"
SOURCE_PACKAGE_MANIFEST="$ROOT/CGC-MANIFEST.json"
AUDIT=0

prompt() {
  local message="$1"
  local answer
  if [[ ! -r /dev/tty ]]; then
    echo "Brak terminala interaktywnego. Uruchom instalator w terminalu albo uzyj --audit." >&2
    return 1
  fi
  printf '\n%s ' "$message" > /dev/tty
  IFS= read -r answer < /dev/tty || answer=""
  printf '%s' "$answer"
}

usage() {
  cat <<'EOF'
Uzycie: ./install.sh [--audit] [--ref REF]
  --audit  Tylko odczyt; pokazuje plan bez zmian na dysku.
  --ref    Branch, tag lub commit do pobrania podczas instalacji bootstrap.
EOF
}
for arg in "$@"; do
  case "$arg" in
    --audit) AUDIT=1 ;;
    --help|-h) usage; exit 0 ;;
    *) echo "Nieznany argument: $arg" >&2; usage >&2; exit 2 ;;
  esac
done
[[ -d "$SOURCE" ]] || { echo "Brak katalogu zrodlowego: $SOURCE" >&2; exit 1; }
[[ -d "$SOURCE_AGENTS" ]] || { echo "Brak katalogu agentow: $SOURCE_AGENTS" >&2; exit 1; }
[[ -f "$ROOT/CLAUDE.md" ]] || { echo "Brak pliku CLAUDE.md." >&2; exit 1; }
[[ -f "$SOURCE_PACKAGE_MANIFEST" ]] || { echo "Brak pliku CGC-MANIFEST.json." >&2; exit 1; }
mapfile -t EXPECTED_AGENTS < <(find "$SOURCE_AGENTS" -maxdepth 1 -type f -name "*.md" -printf "%f\n" | sort)
(("${#EXPECTED_AGENTS[@]}" > 0)) || { echo "Nie znaleziono definicji agentow." >&2; exit 1; }
for name in "${EXPECTED_AGENTS[@]}"; do
  target_agent="$TARGET_AGENTS/$name"
  [[ -f "$target_agent" ]] || continue
  if ! grep -Fq 'owner: CGC' "$target_agent" || ! grep -Fq 'package: claude-global-config' "$target_agent"; then
    # Accept the exact pre-namespace CGC agent as a legacy-owned file.
    # Normalize known old skill references; any other local edit remains a conflict.
    if ! diff -q <(sed '/^metadata:$/,/^  package: claude-global-config$/d' "$SOURCE_AGENTS/$name" | sed -e 's/^  - cgc-backend$/  - backend/' -e 's/^  - cgc-database$/  - database/' -e 's/^  - cgc-design-system$/  - design-system/' -e 's/^  - cgc-devops$/  - devops/' -e 's/^  - cgc-end-session$/  - end-session/' -e 's/^  - cgc-environment-manager$/  - environment-manager/' -e 's/^  - cgc-frontend$/  - frontend/' -e 's/^  - cgc-project-environment-provisioning$/  - project-environment-provisioning/' -e 's/^  - cgc-start-session$/  - start-session/' -e 's/^  - cgc-test-runner$/  - test-runner/' -e 's/^  - cgc-testing$/  - testing/') "$target_agent" >/dev/null; then
      echo "Conflict: unmanaged or locally modified agent '$name' already exists; it will not be overwritten." >&2
      exit 1
    fi
  fi
done
mapfile -t EXPECTED < <(find "$SOURCE" -mindepth 2 -maxdepth 2 -type f -name SKILL.md -printf '%h\n' | sed "s#^$SOURCE/##" | sort -u)
(("${#EXPECTED[@]}" > 0)) || { echo "Nie znaleziono skillow do instalacji." >&2; exit 1; }

PREVIOUS=()
if [[ -e "$MANIFEST" && ! -f "$MANIFEST" ]]; then echo "Manifest nie jest zwyklym plikiem." >&2; exit 1; fi
if [[ -f "$MANIFEST" ]]; then mapfile -t PREVIOUS < "$MANIFEST"; fi
declare -A seen=()
for name in "${PREVIOUS[@]}"; do
  [[ "$name" =~ ^[A-Za-z0-9._-]+$ && "$name" != "." && "$name" != ".." ]] || { echo "Nieprawidlowa nazwa w manifescie: $name" >&2; exit 1; }
  [[ -z "${seen[$name]+x}" ]] || { echo "Powtorzona nazwa w manifescie: $name" >&2; exit 1; }
  seen["$name"]=1
done
# Preserve an unmanaged skill with a colliding functional name.
for name in "${EXPECTED[@]}"; do
  [[ -d "$TARGET/$name" ]] || continue
  managed=0
  for previous in "${PREVIOUS[@]}"; do [[ "$name" == "$previous" ]] && managed=1; done
  if (( managed == 0 )); then
    skill_file="$TARGET/$name/SKILL.md"
    if [[ ! -f "$skill_file" ]] || ! grep -Fq 'owner: CGC' "$skill_file" || ! grep -Fq 'package: claude-global-config' "$skill_file"; then
      echo "Conflict: unmanaged skill '$name' already exists; it will not be overwritten." >&2
      exit 1
    fi
  fi
done
STALE=()
for name in "${PREVIOUS[@]}"; do
  found=0
  for expected in "${EXPECTED[@]}"; do [[ "$name" == "$expected" ]] && found=1; done
  (( found )) || STALE+=("$name")
done
EXTRA=()
if [[ -d "$TARGET" ]]; then
  while IFS= read -r -d '' path; do
    name="${path##*/}"; found=0
    for expected in "${EXPECTED[@]}"; do [[ "$name" == "$expected" ]] && found=1; done
    for managed in "${PREVIOUS[@]}"; do [[ "$name" == "$managed" ]] && found=1; done
    (( found )) || EXTRA+=("$name")
  done < <(find "$TARGET" -mindepth 1 -maxdepth 1 -type d -print0)
fi
TO_INSTALL=()
for name in "${EXPECTED[@]}"; do
  if [[ ! -d "$TARGET/$name" ]] || ! diff -qr "$SOURCE/$name" "$TARGET/$name" >/dev/null 2>&1; then TO_INSTALL+=("$name"); fi
done
AGENTS_TO_INSTALL=()
for name in "${EXPECTED_AGENTS[@]}"; do
  if [[ ! -f "$TARGET_AGENTS/$name" ]] || ! cmp -s "$SOURCE_AGENTS/$name" "$TARGET_AGENTS/$name"; then AGENTS_TO_INSTALL+=("$name"); fi
done
CLAUDE_CHANGED=1
[[ -f "$DEST/CLAUDE.md" ]] && cmp -s "$ROOT/CLAUDE.md" "$DEST/CLAUDE.md" && CLAUDE_CHANGED=0
MANIFEST_CHANGED=0
[[ -f "$MANIFEST" ]] || MANIFEST_CHANGED=1
[[ -f "$PACKAGE_MANIFEST" ]] && cmp -s "$SOURCE_PACKAGE_MANIFEST" "$PACKAGE_MANIFEST" || MANIFEST_CHANGED=1

echo "Zrodlo: $SOURCE"
echo "Cel: $DEST"
echo "Nowe lub aktualizowane skille: ${TO_INSTALL[*]:-(brak)}"
echo "Nieaktualne skille zarzadzane: ${STALE[*]:-(brak)}"
echo "Lokalne skille spoza manifestu (zostana zachowane): ${EXTRA[*]:-(brak)}"
echo "Agenci (dodanie/aktualizacja): ${AGENTS_TO_INSTALL[*]:-(brak)}"
echo "CLAUDE.md: $([[ $CLAUDE_CHANGED == 1 ]] && echo 'wymaga aktualizacji' || echo 'bez zmian')"
[[ -f "$MANIFEST" ]] || echo "Brak manifestu: istniejace skille nie beda uznawane za zarzadzane."
if (( AUDIT )); then echo "AUDYT: tryb tylko do odczytu; nie wykonano zmian."; exit 0; fi

REMOVE=()
for name in "${STALE[@]}"; do
  answer="$(prompt "Usunac nieaktualny skill '$name'? [t/N] ")" || exit 1
  [[ "$answer" =~ ^([tT]|[tT][aA][kK]|[yY]|[yY][eE][sS])$ ]] && REMOVE+=("$name")
done
echo
echo "Plan:"
echo "  Aktualizacja skills: ${TO_INSTALL[*]:-(brak)}"
echo "  Aktualizacja agentow: ${AGENTS_TO_INSTALL[*]:-(brak)}"
echo "  Usuwanie: ${REMOVE[*]:-(brak)}"
echo "  CLAUDE.md: $([[ $CLAUDE_CHANGED == 1 ]] && echo 'aktualizacja' || echo 'bez zmian')"
if ((${#TO_INSTALL[@]} == 0 && ${#AGENTS_TO_INSTALL[@]} == 0 && CLAUDE_CHANGED == 0 && MANIFEST_CHANGED == 0 && ${#REMOVE[@]} == 0)); then echo "Konfiguracja jest aktualna."; exit 0; fi
confirm="$(prompt "Wykonac powyzszy plan? [t/N] ")" || exit 1
[[ "$confirm" =~ ^([tT]|[tT][aA][kK]|[yY]|[yY][eE][sS])$ ]] || { echo "Anulowano. Nie wykonano zmian."; exit 0; }

mkdir -p "$DEST"
LOCK="$DEST/.claude-global-config-install.lock"
mkdir "$LOCK" 2>/dev/null || { echo "Inna instalacja moze juz dzialac (blokada: $LOCK)." >&2; exit 1; }
STAMP="$(date +%Y%m%d-%H%M%S)-$$"
BACKUP="$DEST/backup-claude-global-config-$STAMP"
STAGE="$DEST/.claude-global-config-stage-$STAMP"
OLD_MOVED=0; NEW_MOVED=0; AGENTS_OLD_MOVED=0; AGENTS_NEW_MOVED=0
cleanup() {
  local status=$?
  local rollback_failed=0

  if (( status != 0 )); then
    # Roll back only after the installation started replacing live data.
    if (( NEW_MOVED == 1 )); then
      rm -rf -- "$TARGET" || rollback_failed=1
    fi
    if (( AGENTS_NEW_MOVED == 1 )); then rm -rf -- "$TARGET_AGENTS" || rollback_failed=1; fi
    if (( AGENTS_OLD_MOVED == 1 )); then
      if [[ -d "$BACKUP/agents-original" ]]; then mv -- "$BACKUP/agents-original" "$TARGET_AGENTS" || rollback_failed=1; else rollback_failed=1; fi
    fi
    if (( OLD_MOVED == 1 )); then
      if [[ -d "$BACKUP/skills-original" ]]; then
        mv -- "$BACKUP/skills-original" "$TARGET" || rollback_failed=1
      else
        rollback_failed=1
      fi
    fi

    # These files are replaced only near the end of the transaction.
    if [[ -f "$BACKUP/CLAUDE.md" ]]; then
      cp -a -- "$BACKUP/CLAUDE.md" "$DEST/CLAUDE.md" || rollback_failed=1
    elif [[ -e "$BACKUP/CLAUDE.md.missing" ]]; then
      rm -f -- "$DEST/CLAUDE.md" || rollback_failed=1
    fi
    if [[ -f "$BACKUP/managed-skills" ]]; then
      cp -a -- "$BACKUP/managed-skills" "$MANIFEST" || rollback_failed=1
    elif [[ -e "$BACKUP/managed-skills.missing" ]]; then
      rm -f -- "$MANIFEST" || rollback_failed=1
    fi
    if [[ -f "$BACKUP/package-manifest" ]]; then cp -a -- "$BACKUP/package-manifest" "$PACKAGE_MANIFEST" || rollback_failed=1
    elif [[ -e "$BACKUP/package-manifest.missing" ]]; then rm -f -- "$PACKAGE_MANIFEST" || rollback_failed=1; fi

    if (( OLD_MOVED == 1 || NEW_MOVED == 1 || AGENTS_OLD_MOVED == 1 || AGENTS_NEW_MOVED == 1 )); then
      if (( rollback_failed == 0 )); then
        echo "Instalacja nie powiodla sie. Przywrocono poprzedni stan. Backup: $BACKUP" >&2
      else
        echo "BLAD KRYTYCZNY: instalacja nie powiodla sie, a przywracanie stanu napotkalo kolejny blad. Sprawdz backup: $BACKUP" >&2
      fi
    else
      echo "Instalacja przerwana przed zmiana aktywnej konfiguracji. Oryginalne pliki nie byly podmieniane. Backup diagnostyczny: $BACKUP" >&2
    fi
  fi

  if [[ -d "$STAGE" ]]; then rm -rf -- "$STAGE" || status=1; fi
  if [[ -d "${AGENTS_STAGE:-}" ]]; then rm -rf -- "$AGENTS_STAGE" || status=1; fi
  rmdir "$LOCK" 2>/dev/null || true
  return "$status"
}
trap cleanup EXIT
mkdir -m 700 "$BACKUP"
if [[ -d "$TARGET" ]]; then cp -a "$TARGET" "$BACKUP/skills-backup"; fi
if [[ -d "$TARGET_AGENTS" ]]; then cp -a "$TARGET_AGENTS" "$BACKUP/agents-backup"; fi
if [[ -f "$DEST/CLAUDE.md" ]]; then cp -a "$DEST/CLAUDE.md" "$BACKUP/CLAUDE.md"; else : > "$BACKUP/CLAUDE.md.missing"; fi
if [[ -f "$MANIFEST" ]]; then cp -a "$MANIFEST" "$BACKUP/managed-skills"; else : > "$BACKUP/managed-skills.missing"; fi
if [[ -f "$PACKAGE_MANIFEST" ]]; then cp -a "$PACKAGE_MANIFEST" "$BACKUP/package-manifest"; else : > "$BACKUP/package-manifest.missing"; fi
echo "Backup: $BACKUP"

mkdir "$STAGE"
AGENTS_STAGE="$DEST/.claude-global-config-agents-stage-$STAMP"
mkdir "$AGENTS_STAGE"
[[ ! -d "$TARGET_AGENTS" ]] || cp -a "$TARGET_AGENTS/." "$AGENTS_STAGE/"
for name in "${AGENTS_TO_INSTALL[@]}"; do cp -a "$SOURCE_AGENTS/$name" "$AGENTS_STAGE/$name"; done
[[ ! -d "$TARGET" ]] || cp -a "$TARGET/." "$STAGE/"
for name in "${TO_INSTALL[@]}"; do rm -rf -- "$STAGE/$name"; cp -a "$SOURCE/$name" "$STAGE/$name"; done
for name in "${REMOVE[@]}"; do rm -rf -- "$STAGE/$name"; done
MANAGED=()
for name in "${PREVIOUS[@]}" "${EXPECTED[@]}"; do
  [[ -n "$name" ]] || continue
  remove_name=0
  for removed in "${REMOVE[@]}"; do
    [[ "$name" == "$removed" ]] && remove_name=1
  done
  (( remove_name == 1 )) || MANAGED+=("$name")
done
printf '%s\n' "${MANAGED[@]}" | LC_ALL=C sort -u > "$BACKUP/managed-skills.new"
cp "$ROOT/CLAUDE.md" "$BACKUP/CLAUDE.md.new"
if [[ -e "$TARGET" ]]; then mv -- "$TARGET" "$BACKUP/skills-original"; OLD_MOVED=1; fi
mv -- "$STAGE" "$TARGET"; NEW_MOVED=1
if [[ -e "$TARGET_AGENTS" ]]; then mv -- "$TARGET_AGENTS" "$BACKUP/agents-original"; AGENTS_OLD_MOVED=1; fi
mv -- "$AGENTS_STAGE" "$TARGET_AGENTS"; AGENTS_NEW_MOVED=1
mv -- "$BACKUP/managed-skills.new" "$MANIFEST"
cp "$SOURCE_PACKAGE_MANIFEST" "$BACKUP/package-manifest.new"
mv -- "$BACKUP/package-manifest.new" "$PACKAGE_MANIFEST"
mv -- "$BACKUP/CLAUDE.md.new" "$DEST/CLAUDE.md"
echo "Instalacja zakonczona."
