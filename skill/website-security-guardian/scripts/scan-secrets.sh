#!/usr/bin/env bash
# Website Security Guardian — lock 1, 2 and 17
# Scans a project for hard-coded secrets in the current files AND in the full git history.
# Usage: bash scan-secrets.sh <project-folder>
# Use only on code you own.
set -uo pipefail
DIR="${1:-.}"
cd "$DIR" || { echo "Folder not found: $DIR"; exit 1; }

RED=$'\e[31m'; GRN=$'\e[32m'; YEL=$'\e[33m'; RST=$'\e[0m'
FOUND=0

PATTERN='(AKIA[0-9A-Z]{16}|sk-[A-Za-z0-9_-]{20,}|sk-ant-[A-Za-z0-9_-]{20,}|ghp_[A-Za-z0-9]{36}|github_pat_[A-Za-z0-9_]{40,}|AIza[0-9A-Za-z_-]{35}|xox[baprs]-[A-Za-z0-9-]{10,}|rzp_(live|test)_[A-Za-z0-9]{10,}|sk_live_[A-Za-z0-9]{20,}|-----BEGIN (RSA |EC |OPENSSH )?PRIVATE KEY-----|(api[_-]?key|secret|password|passwd|token|auth)["'"'"' ]*[:=][ ]*["'"'"'][^"'"'"' ]{8,}["'"'"'])'
EXCLUDE='--exclude-dir=node_modules --exclude-dir=.git --exclude-dir=vendor --exclude-dir=dist --exclude-dir=build --exclude-dir=.next'

echo "== 1) .env files tracked by git (lock 2) =="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  TRACKED=$(git ls-files | grep -E '(^|/)\.env($|\.)' | grep -v '\.example$' || true)
  if [ -n "$TRACKED" ]; then echo "${RED}✗ Tracked env files:${RST}"; echo "$TRACKED"; FOUND=1
  else echo "${GRN}✓ No .env file tracked${RST}"; fi
  grep -qE '^\.env' .gitignore 2>/dev/null && echo "${GRN}✓ .env is in .gitignore${RST}" || { echo "${YEL}! Add '.env*' to .gitignore${RST}"; }
else
  echo "${YEL}! Not a git repo — skipping git checks${RST}"
fi

echo; echo "== 2) Secrets in current files (lock 1) =="
HITS=$(grep -rInE $EXCLUDE "$PATTERN" . 2>/dev/null | grep -vE '\.example|scan-secrets\.sh' | head -50)
if [ -n "$HITS" ]; then echo "${RED}✗ Possible secrets:${RST}"; echo "$HITS" | sed -E 's/(["'"'"'][^"'"'"']{4})[^"'"'"']{6,}/\1••••••/g'; FOUND=1
else echo "${GRN}✓ No obvious secrets in files${RST}"; fi

echo; echo "== 3) Secrets anywhere in git history (lock 17) =="
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  if command -v gitleaks >/dev/null 2>&1; then
    gitleaks detect --source . --redact --no-banner || FOUND=1
  else
    HIST=$(git log -p --all --no-color 2>/dev/null | grep -E '^\+' | grep -E "$PATTERN" | head -30)
    if [ -n "$HIST" ]; then
      echo "${RED}✗ Secrets found in old commits:${RST}"; echo "$HIST" | sed -E 's/(["'"'"'=][^"'"'"' ]{4})[^"'"'"' ]{6,}/\1••••••/g'; FOUND=1
      echo "${YEL}→ Deleting the commit is NOT enough. Revoke each key at its provider, create a new one, update the server env.${RST}"
      echo "${YEL}→ Then optionally clean history: git filter-repo --replace-text secrets.txt && force-push.${RST}"
    else echo "${GRN}✓ No obvious secrets in history${RST}"; fi
    echo "(Tip: install gitleaks for a deeper scan — https://github.com/gitleaks/gitleaks)"
  fi
fi

echo; echo "== 4) Secrets shipped to the browser bundle =="
for d in dist build .next/static public; do
  [ -d "$d" ] && grep -rIlE "$PATTERN" "$d" 2>/dev/null | head -10 | sed "s/^/${RED}✗ in bundle: ${RST}/" && FOUND=1
done
grep -rIhoE 'NEXT_PUBLIC_[A-Z_]*(SECRET|KEY|TOKEN)[A-Z_]*|VITE_[A-Z_]*(SECRET|PRIVATE)[A-Z_]*' --exclude-dir=node_modules . 2>/dev/null | sort -u | sed "s/^/${YEL}! Public env var looks secret: ${RST}/"

echo
[ $FOUND -eq 0 ] && echo "${GRN}All secret checks passed.${RST}" || echo "${RED}Fix the items above, then run again.${RST}"
exit $FOUND
