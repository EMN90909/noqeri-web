#!/usr/bin/env bash
# Zero-Node pure-Noqeri web runner and static site builder for noqeri-web.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
NOQERI_SOURCE="${NOQERI_SOURCE:-$ROOT/../Noqeri}"
NOQERI_WEB_BIN="${NOQERI_WEB_BIN:-$NOQERI_SOURCE/build/noqeri-web}"
UI_ROOT="${NOQERI_UI_SOURCE:-$ROOT/../Noqeri-UI}"
MODE="${1:-build}"
DEST="${2:-$ROOT/dist/native}"

if [[ ! -x "$NOQERI_WEB_BIN" ]]; then
  echo "Missing noqeri-web binary: $NOQERI_WEB_BIN" >&2
  exit 1
fi

CORE="$NOQERI_SOURCE/Lib/web/ui.noqeri"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
mkdir -p "$TMP/app"
{
  printf '// Core UI\n'
  sed -E '/^module /d; s/^component ([A-Za-z][A-Za-z_0-9]*)\(/component Core\1(/' "$CORE"
  printf '\n// Noqeri-UI Components\n'
  cat "$UI_ROOT/src/components.noqeri"
} > "$TMP/ui.noqeri"

APP_FILE="$ROOT/app/static.noqeri"
if [[ "$MODE" == "serve" ]]; then
  APP_FILE="$ROOT/app/main.noqeri"
fi

{
  printf 'style """\n'
  cat "$UI_ROOT/styles.css"
  printf '\n"""\n'
  cat "$APP_FILE"
} > "$TMP/app/main.noqeri"

if [[ "$MODE" == "build" ]]; then
  NOQERI_WEB_UI_PATH="$TMP/ui.noqeri" "$NOQERI_WEB_BIN" build "$TMP/app" "$DEST"
elif [[ "$MODE" == "serve" ]]; then
  NOQERI_WEB_REACTIVE=0 NOQERI_WEB_UI_PATH="$TMP/ui.noqeri" "$NOQERI_WEB_BIN" serve-app "$TMP/app" "$DEST" "$TMP/state.nqkv"
else
  echo "Usage: bash scripts/native.sh [build outdir | serve port]" >&2
  exit 2
fi
