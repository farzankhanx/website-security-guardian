# 🛠️ Fix Guide — how to close each lock

| # | If it's open… | Fix |
|---|---------------|-----|
| 1 | Key found in code / bundle | Move to server env var (`process.env.X`), call the 3rd-party API from your backend only, **rotate the key** (it is already exposed). |
| 2 | `.env` on GitHub | `git rm --cached .env`, add `.env*` + `!.env.example` to `.gitignore`, **rotate every key inside it**. |
| 3 | Admin open | Middleware `requireUser + requireAdmin` on `/admin` **and** `/api/admin/*`. Admin list from server env (e.g. `ADMIN_EMAILS`), never from the client. |
| 4 | IDOR | Add `AND user_id = ?` (logged-in id from session) to every read/update/delete. Use random UUIDs instead of 1,2,3 ids. |
| 5 | Unvalidated input | Schema validation (zod / Joi / Laravel rules) on server; parameterised queries / ORM. |
| 6 | Weak passwords | Argon2id (`argon2` package) or bcrypt cost 12+. Re-hash on next login for old users. |
| 7 | XSS | Escape output; remove `innerHTML` with user data; DOMPurify for rich text; strict CSP. |
| 8 | No rate limit | `express-rate-limit` / Cloudflare rule: 5 attempts per 15 min on login, OTP, reset; OTPs expire in ≤10 min, single use. |
| 9 | API without check | Put auth middleware at router level so new routes are protected by default. |
| 10 | CORS `*` | Exact origin list; `credentials: true` only with exact origins. |
| 11 | Headers missing | `helmet()` (Node), `.htaccess` / Hostinger headers, or Cloudflare transform rules. Cookies: `HttpOnly; Secure; SameSite=Lax`. |
| 12 | Debug on | `NODE_ENV=production`, `APP_DEBUG=false`, delete `phpinfo.php`, don't upload source maps. |
| 13 | Old packages | `npm audit fix`, update majors carefully, enable Dependabot. |
| 14 | Old code | Delete unused routes/files/zips/test users from server and repo. |
| 15 | Unsafe uploads | Allow-list by magic bytes, 5 MB limit, random name, store outside `public/`, serve via a download route with `Content-Disposition: attachment`. |
| 16 | DB public | Firewall: DB only from `localhost`/app server; separate DB user with only needed rights; strong unique password. |
| 17 | Key in git history | **1. Revoke** at provider → **2. Create new** → **3. Update server env** → 4. `git filter-repo --replace-text` + force-push (optional, after rotation). |
| 18 | Never audited | Run `prompts/claude-security-audit.md`, fix all Critical/High first, re-run until 18/18. |

### Hostinger quick headers (`.htaccess`, Apache/LiteSpeed)
```apache
Header always set Strict-Transport-Security "max-age=31536000; includeSubDomains"
Header always set X-Content-Type-Options "nosniff"
Header always set X-Frame-Options "DENY"
Header always set Referrer-Policy "strict-origin-when-cross-origin"
Header always set Permissions-Policy "camera=(), microphone=(), geolocation=()"
Header always set Content-Security-Policy "default-src 'self'; img-src 'self' data: https:; object-src 'none'; frame-ancestors 'none'"
Header unset X-Powered-By
<FilesMatch "^\.(env|git)|\.(bak|sql|zip|log|map)$">
  Require all denied
</FilesMatch>
```
