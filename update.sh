#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BRANCH="$(git -C "$ROOT" branch --show-current)"
[[ "$BRANCH" == "main" ]] || { echo "Aktualizacja jest dozwolona tylko na galezi main. Biezaca galaz: $BRANCH" >&2; exit 1; }
[[ -z "$(git -C "$ROOT" status --porcelain)" ]] || { echo "Repozytorium ma lokalne zmiany. Zapisz je lub odloz przed aktualizacja." >&2; exit 1; }
git -C "$ROOT" pull --ff-only origin main
"$ROOT/install.sh" "$@"
