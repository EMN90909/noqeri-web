#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

bash "$ROOT/scripts/native.sh" build "$TMP/site"
test -s "$TMP/site/index.html"
test -s "$TMP/site/packages/index.html"
test -s "$TMP/site/docs/index.html"
test -s "$TMP/site/security/index.html"
test -s "$TMP/site/theme.css"
grep -q "Zero Node.js" "$TMP/site/index.html"
if grep -RiE '<script|\.mjs|javascript:' "$TMP/site"; then
  echo "Unexpected script found in zero-Node native build" >&2
  exit 1
fi

PORT=40987
bash "$ROOT/scripts/native.sh" serve "$PORT" >"$TMP/server.log" 2>&1 &
PID=$!
trap 'kill "$PID" 2>/dev/null || true; wait "$PID" 2>/dev/null || true; rm -rf "$TMP"' EXIT

READY=0
for i in $(seq 1 50); do
  if curl --max-time 2 -fsS "http://127.0.0.1:$PORT/" -o "$TMP/home.html" 2>/dev/null; then
    READY=1
    break
  fi
  if ! kill -0 "$PID" 2>/dev/null; then break; fi
  sleep 0.2
done
[[ "$READY" == "1" ]] || { cat "$TMP/server.log" >&2; exit 1; }

curl -fsS --cookie-jar "$TMP/c.txt" --cookie "$TMP/c.txt" --dump-header "$TMP/hdr.txt" "http://127.0.0.1:$PORT/" -o "$TMP/home.html"
grep -qi 'x-frame-options: deny' "$TMP/hdr.txt"
grep -qi 'x-content-type-options: nosniff' "$TMP/hdr.txt"
grep -qi 'cross-origin-opener-policy: same-origin' "$TMP/hdr.txt"
grep -qi 'permissions-policy:' "$TMP/hdr.txt"
grep -qi 'content-security-policy:' "$TMP/hdr.txt"

TOKEN="$(grep -oE 'name="_nq_csrf" value="[a-z0-9]+"' "$TMP/home.html" | sed -nE '1s/.*value="([^"]+)".*/\1/p')"
ACTION="$(grep -oE 'name="_nq_action" value="[0-9]+"' "$TMP/home.html" | sed -nE '2s/.*value="([^"]+)".*/\1/p')"
[[ -n "$TOKEN" && -n "$ACTION" ]] || { echo "Missing CSRF or form action" >&2; exit 1; }

CODE="$(curl -s --cookie "$TMP/c.txt" --cookie-jar "$TMP/c.txt" -o /dev/null -w '%{http_code}' \
  --data-urlencode "_nq_csrf=$TOKEN" --data-urlencode "_nq_action=$ACTION" \
  --data-urlencode "contactEmail=sec@noqeri.dev" --data-urlencode "note=XSS <script>alert(1)</script>" \
  "http://127.0.0.1:$PORT/")"
[[ "$CODE" == "303" ]] || { echo "Form POST expected 303 got $CODE" >&2; exit 1; }

curl -fsS --cookie "$TMP/c.txt" "http://127.0.0.1:$PORT/" -o "$TMP/after.html"
grep -Fq 'sec@noqeri.dev' "$TMP/after.html"
grep -Fq '&lt;script&gt;alert(1)&lt;/script&gt;' "$TMP/after.html"

REPLAY="$(curl -s --cookie "$TMP/c.txt" -o /dev/null -w '%{http_code}' \
  --data-urlencode "_nq_csrf=$TOKEN" --data-urlencode "_nq_action=$ACTION" \
  --data-urlencode "contactEmail=sec@noqeri.dev" --data-urlencode "note=replay" \
  "http://127.0.0.1:$PORT/")"
[[ "$REPLAY" == "403" ]] || { echo "Expected 403 on CSRF replay got $REPLAY" >&2; exit 1; }

echo "noqeri-web pure-Noqeri zero-Node website & security test: PASS"
