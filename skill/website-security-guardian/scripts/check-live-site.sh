#!/usr/bin/env bash
# Website Security Guardian — live checks for locks 3, 10, 11, 12, 14, 16
# Usage: bash check-live-site.sh https://your-domain.com
# Only run against websites you own or are authorised to test. Read-only GET requests.
set -uo pipefail
URL="${1:?Usage: check-live-site.sh https://your-domain.com}"; URL="${URL%/}"
HOST=$(echo "$URL" | sed -E 's#https?://([^/:]+).*#\1#')
RED=$'\e[31m'; GRN=$'\e[32m'; YEL=$'\e[33m'; RST=$'\e[0m'
PASS=0; FAIL=0
ok(){ echo "${GRN}✓ $*${RST}"; PASS=$((PASS+1)); }
bad(){ echo "${RED}✗ $*${RST}"; FAIL=$((FAIL+1)); }
warn(){ echo "${YEL}! $*${RST}"; }

echo "== HTTPS =="
CODE=$(curl -s -o /dev/null -w '%{http_code} %{redirect_url}' "http://$HOST/" --max-time 15)
echo "$CODE" | grep -q 'https://' && ok "HTTP redirects to HTTPS" || bad "HTTP does not redirect to HTTPS ($CODE)"

echo; echo "== Security headers (lock 11) =="
H=$(curl -sI "$URL/" --max-time 15 | tr -d '\r')
chk(){ echo "$H" | grep -qi "^$1:" && ok "$1" || bad "$1 missing — $2"; }
chk strict-transport-security "add: max-age=31536000; includeSubDomains"
chk content-security-policy "add a CSP (start with default-src 'self')"
chk x-content-type-options "add: nosniff"
echo "$H" | grep -qiE '^x-frame-options:|frame-ancestors' && ok "clickjacking protection" || bad "X-Frame-Options / frame-ancestors missing"
chk referrer-policy "add: strict-origin-when-cross-origin"
chk permissions-policy "add: camera=(), microphone=(), geolocation=()"
echo "$H" | grep -qiE '^x-powered-by:' && bad "X-Powered-By reveals tech stack — remove it" || ok "No X-Powered-By"
echo "$H" | grep -iE '^set-cookie:' | while read -r c; do
  echo "$c" | grep -qi httponly && echo "$c" | grep -qi secure && echo "$c" | grep -qi samesite \
    && echo "${GRN}✓ cookie flags OK${RST}" || echo "${RED}✗ cookie missing HttpOnly/Secure/SameSite: ${c%%=*}${RST}"
done

echo; echo "== Exposed files (locks 2, 12, 14) =="
for p in .env .env.local .env.production .git/config .git/HEAD config.php.bak backup.zip site.zip db.sql dump.sql phpinfo.php .DS_Store server.js.map main.js.map composer.lock package.json debug; do
  c=$(curl -s -o /tmp/wsg_body -w '%{http_code}' "$URL/$p" --max-time 10)
  if [ "$c" = "200" ] && ! grep -qiE '<html|<!doctype' /tmp/wsg_body; then bad "/$p is publicly readable"
  fi
done
ok "exposed-file probe finished"

echo; echo "== Admin pages behind login (lock 3) =="
for p in admin admin/ dashboard api/admin api/users wp-admin phpmyadmin; do
  c=$(curl -s -o /dev/null -w '%{http_code}' "$URL/$p" --max-time 10)
  case "$c" in 200) warn "/$p returns 200 without login — confirm it shows only a login screen";; 401|403|302|301|404) ;; esac
done

echo; echo "== CORS (lock 10) =="
A=$(curl -sI -H "Origin: https://evil-example.com" "$URL/" --max-time 10 | tr -d '\r' | grep -i '^access-control-allow-origin' || true)
if echo "$A" | grep -qE '\*|evil-example'; then bad "CORS allows any origin: $A"; else ok "CORS does not reflect foreign origins"; fi

echo; echo "== Debug / errors (lock 12) =="
B=$(curl -s "$URL/this-page-should-not-exist-$RANDOM" --max-time 10)
echo "$B" | grep -qiE 'stack trace|at .*\.js:[0-9]+|Traceback|Fatal error|SQLSTATE|Exception in' && bad "Error page leaks stack trace / debug info" || ok "404 page leaks no stack trace"

echo; echo "== Database port (lock 16) =="
for port in 3306 5432 27017 6379; do
  (timeout 3 bash -c "echo > /dev/tcp/$HOST/$port") 2>/dev/null && bad "Port $port open to internet — close it in firewall" || true
done
ok "DB port probe finished"

echo; echo "Result: ${GRN}$PASS passed${RST}, ${RED}$FAIL to fix${RST}"
