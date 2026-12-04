# ✅ Website Security Checklist — 18 locks

Site: ______________________   Date: __________   Checked by: __________

## A. Basics
- [ ] 1. No API key / secret in frontend or source code (only env vars / secret manager)
- [ ] 2. `.env*` in `.gitignore`; only `.env.example` committed
- [ ] 3. Admin pages + admin APIs require login **and** admin role (checked on server)
- [ ] 4. Every DB query scoped to the logged-in user (no IDOR)
- [ ] 5. All inputs validated on server; SQL is parameterised
- [ ] 6. Passwords hashed with Argon2id or bcrypt (cost ≥ 12)

## B. Hackers' roads
- [ ] 7. XSS: output escaped, no raw HTML from users, DOMPurify for rich text
- [ ] 8. Rate limit on login / OTP / signup / reset
- [ ] 9. Every API route checks auth + permission server-side
- [ ] 10. CORS allows only own domain(s); no `*` with credentials
- [ ] 11. Headers: CSP, HSTS, nosniff, frame-ancestors, Referrer-Policy, Permissions-Policy; cookies HttpOnly + Secure + SameSite
- [ ] 12. Debug off, no stack traces, no source maps / test routes in production
- [ ] 13. `npm audit` (or equivalent) has no high/critical; auto-updates on
- [ ] 14. Unused routes, old panels, backup/zip files, test users deleted
- [ ] 15. Uploads: type allow-list (magic bytes), size limit, random names, outside web root, never executed
- [ ] 16. Database not reachable from internet; least-privilege DB user; strong password

## C. Git history
- [ ] 17. Full git history scanned; every leaked key **revoked + rotated** (not just commit deleted)

## D. Audit
- [ ] 18. Full AI security audit run, all findings fixed, re-run clean

Score: ____ / 18 locks closed
