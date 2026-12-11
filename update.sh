#!/usr/bin/env bash
set -Eeuo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
AUDIT=0

for arg in "$@"; do
  case "$arg" in
    --audit) AUDIT=1 ;;
    --help|-h)
      echo "Uzycie: ./update.sh [--audit]"
      echo "  --audit  Audyt lokalnego klona bez git pull i bez zmian na dysku."
      exit 0
      ;;
    *) echo "Nieznany argument: $arg" >&2; exit 2 ;;
  esac
done

BRANCH="$(git -C "$ROOT" branch --show-current)"
[[ "$BRANCH" == "main" ]] || {
  echo "Aktualizacja jest dozwolona tylko na galezi main. Biezaca galaz: $BRANCH" >&2
  exit 1
}
[[ -z "$(git -C "$ROOT" status --porcelain)" ]] || {
  echo "Repozytorium ma lokalne zmiany. Zapisz je lub odloz przed aktualizacja." >&2
  exit 1
}

if (( AUDIT )); then
  echo "AUDYT lokalnego klona: repozytorium nie bedzie aktualizowane (git pull nie zostanie wykonany)."
  exec "$ROOT/install.sh" --audit
fi

git -C "$ROOT" pull --ff-only origin main
exec "$ROOT/install.sh"
