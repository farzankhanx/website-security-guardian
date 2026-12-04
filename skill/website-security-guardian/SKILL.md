---
name: website-security-guardian
description: Website Security Guardian — audit any website/codebase Farzan owns against the 18-lock security checklist (secrets, .env, admin, IDOR, XSS, rate limit, CORS, headers, uploads, DB, git-history keys), cross-check every finding, fix it and re-verify. Use for website security check, hacker se bachao, security audit, site secure karo.
---

# Website Security Guardian

Goal: find every open "lock" on a website Farzan owns, fix it, and prove it is closed.
A hacker needs only ONE open lock out of 18. Never mark a lock closed without evidence (file:line, header output or scan result).

Only audit sites/code Farzan owns or is authorised to test (farzankhan.com, medunityabroad.com, his apps). Live checks are read-only GET requests — no attacks, no brute force, no load tests.

## Inputs
- Codebase (repo, zip, Hostinger File Manager export, or files on his PC) and/or the live URL.
- Ask nothing extra if both are reachable; if code is not available, run live checks only and say which locks could not be verified.

## The 18 locks
A. Basics
1. API keys/secrets only on server (env / secret manager), never in code or frontend bundle
2. `.env` never on GitHub (`.gitignore`, only `.env.example`)
3. Admin pages + admin APIs behind server-side login + role
4. Each user sees only own data (every query scoped to session user id — no IDOR)
5. Every input validated on server; parameterised SQL
6. Passwords hashed — Argon2id or bcrypt cost ≥ 12

B. Hackers' roads
7. XSS blocked (escaped output, no raw user HTML, DOMPurify, CSP)
8. Rate limit on login / OTP / signup / reset
9. Server-side auth + permission check on EVERY API route
10. CORS only own domain(s), never `*` with credentials
11. Security headers on (CSP, HSTS, nosniff, frame-ancestors, Referrer-Policy, Permissions-Policy) + cookie flags HttpOnly/Secure/SameSite + CSRF for cookie sessions
12. Debug off — no stack traces, source maps, test routes, phpinfo
13. Packages updated — no high/critical in `npm audit` / `composer audit`
14. Old code deleted — unused routes, old panels, backup zips, test accounts
15. Uploads checked — content-type allow-list (magic bytes), size limit, random name, outside web root, never executed
16. Database not public — port closed, least-privilege user, strong password

C. 17. Old keys in git history — scan ALL commits; deleting a commit is not enough: revoke key → new key → update server env → optionally purge history

D. 18. Full AI audit — run the audit prompt over the whole codebase, fix, re-run until 18/18

## Workflow
1. **Collect** — get code into the cloud workspace (heavy work runs in cloud, not his laptop). Note stack (Node/Express, PHP, Next.js, Hostinger web app…).
2. **Automated scans** (run in cloud):
   - `bash scripts/scan-secrets.sh <project>` → locks 1, 2, 17
   - `bash scripts/check-live-site.sh https://domain` → locks 3, 10, 11, 12, 14, 16
   - `npm audit --omit=dev` / `composer audit` → lock 13
3. **Code review** — go route by route for locks 3, 4, 5, 6, 7, 8, 9, 15 using `references/audit-prompt.md`. Record file:line for each finding.
4. **Cross-check** — re-verify every finding before reporting (reproduce with a safe GET/curl or point to exact code). Drop false positives.
5. **Report** to Farzan in short Hinglish: score X/18, table (lock | status | where | risk), then fixes in order Critical → Low.
6. **Fix** — apply code fixes (diffs) in the codebase. For leaked keys: list provider + steps; Farzan rotates keys himself (Claude never types passwords/keys into sites). Deploy only with his go-ahead.
7. **Re-verify** — re-run scans + live checks, update score, confirm each lock CLOSED with evidence.
8. Any step that fails or is blocked (no Hostinger access, key rotation pending) → add to `/areas/pending-tasks.md` right away.

## Safety rules
- Never print full secrets in chat — mask after 4 characters.
- Never commit real keys; never push `.env`.
- No destructive actions on live server/DB without Farzan's explicit yes; take a backup first.

## Files
- `scripts/scan-secrets.sh` — secrets in files, bundle and full git history
- `scripts/check-live-site.sh` — HTTPS, headers, cookies, exposed files, admin, CORS, debug, DB ports
- `references/audit-prompt.md` — full 18-lock audit prompt + output format
- `references/fix-guide.md` — fix for each lock (Express + Hostinger .htaccess)
- Public repo: github.com/farzankhanx/website-security-guardian
