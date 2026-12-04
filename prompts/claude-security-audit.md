# 🤖 Full AI Security Audit Prompt (Lock 18)

Copy everything inside the box into Claude (or Claude Code) together with your project files / repo.

```
You are a senior application-security engineer. Audit this website's full codebase
(frontend, backend, config, deployment files, git history if available) for security
holes. I own this code and want every weakness found and fixed.

Check ALL 18 locks and give each one a status: CLOSED / OPEN / NOT APPLICABLE.

BASICS
1. Secrets/API keys anywhere in code or in the frontend bundle (must be server env/secret manager only)
2. .env or other secret files committed or not in .gitignore
3. Admin pages AND admin API routes protected by server-side login + role check
4. Every data query scoped to the logged-in user (look for IDOR: ids taken from URL/body without ownership check)
5. Server-side validation of every input; SQL/NoSQL queries parameterised (no string concatenation)
6. Password storage: Argon2id or bcrypt (cost >= 12); no plain/MD5/SHA1; secure reset & OTP flow

HACKER ROADS
7. XSS: raw HTML rendering, innerHTML, dangerouslySetInnerHTML, template |safe, unsanitised markdown
8. Rate limiting + lock-out on login, OTP, signup, password reset, contact forms
9. Auth/permission check inside EVERY API route (list each route with its check)
10. CORS: only own domains, never * with credentials
11. Security headers (CSP, HSTS, nosniff, frame-ancestors, Referrer-Policy, Permissions-Policy) and cookie flags (HttpOnly, Secure, SameSite); CSRF protection for cookie sessions
12. Debug mode, stack traces, source maps, test/debug routes in production
13. Vulnerable or outdated dependencies (run/inspect npm audit, composer audit, pip-audit)
14. Dead code, unused routes, old admin panels, backup files, test accounts
15. File uploads: type allow-list by content, size limit, random names, stored outside web root, never executed, no path traversal
16. Database exposure: public port, weak/shared credentials, over-privileged DB user, unencrypted backups

GIT HISTORY
17. Secrets in ANY past commit. For each: which key, which provider, and the rotation steps
    (revoke -> create new -> update server env -> optionally purge history with git filter-repo).

ALSO CHECK
- SSRF, open redirects, path traversal, command injection, insecure deserialisation
- JWT/session handling (expiry, signature algorithm, storage in localStorage)
- Payment / webhook signature verification
- Logging of sensitive data (passwords, OTPs, tokens)

OUTPUT FORMAT
1. Score: X / 18 locks closed
2. Table: # | Lock | Status | File:line | Risk (Critical/High/Medium/Low)
3. For every OPEN item: exact fix as a code diff, in order of risk (Critical first)
4. List of keys that must be rotated today
5. After I apply fixes, re-audit and confirm each lock is CLOSED. Do not mark anything
   CLOSED without pointing to the code that proves it.
```

Run it again after every big change or before every launch.
