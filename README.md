# 🔒 Website Security Guardian

![Website Security Guardian](assets/cover.jpg)

**18 locks between your website and a hacker.** A hacker doesn't need all of them open — just one.
This repo is a practical checklist, a set of quick scanner scripts and a ready-made AI audit prompt to cross-check a website, find every open lock and fix it.

Built especially for **vibe-coded / AI-built websites** (Node/Express, Next.js, PHP, Hostinger, Vercel…), where secrets, open admin pages and missing headers are the most common holes.

> Maintained by **Farzan Khan** — [farzankhan.com](https://farzankhan.com)

---

## ⚡ Quick start

```bash
git clone https://github.com/farzankhanx/website-security-guardian.git
cd your-website-project

# 1. Find hard-coded secrets in code AND in git history
bash ../website-security-guardian/scripts/scan-secrets.sh .

# 2. Check the live site: headers, HTTPS, exposed .env/.git, debug pages
bash ../website-security-guardian/scripts/check-live-site.sh https://your-domain.com

# 3. Full code review with AI: paste prompts/claude-security-audit.md into Claude
```

---

## 🧱 The 18 locks

### Part A — The basics (locks 1–6)

| # | Lock | What "closed" looks like |
|---|------|--------------------------|
| 1 | **API keys out of code** | Keys live only on the server — in environment variables or a secret manager. Nothing secret is shipped to the browser bundle. |
| 2 | **`.env` never on GitHub** | `.env*` is in `.gitignore`; only a `.env.example` with empty values is committed. |
| 3 | **Admin behind login** | Every `/admin` page *and* every admin API checks the session + role on the server. Hidden URLs are not protection. |
| 4 | **Each user sees only their own data** | Every query is scoped by the logged-in user's id (`WHERE user_id = ?`). Changing an id in the URL must never show someone else's record (IDOR). |
| 5 | **Every form input cleaned & validated** | Schema validation on the server (type, length, format), parameterised SQL queries — never string-joined SQL. |
| 6 | **Passwords hashed** | Argon2id (preferred) or bcrypt (cost ≥ 12). Never plain text, never MD5/SHA1. |

### Part B — Close the hackers' roads (locks 7–16)

| # | Lock | What "closed" looks like |
|---|------|--------------------------|
| 7 | **XSS blocked** | Output is escaped by default; no `innerHTML` / `dangerouslySetInnerHTML` with user text; user HTML is sanitised (DOMPurify). |
| 8 | **Rate limit on login** | Login, OTP, signup and password-reset are limited per IP + per account (e.g. 5 tries / 15 min) with lock-out or captcha after that. |
| 9 | **Server-side check on every API** | Auth + permission checked inside every API route — not only in the frontend. |
| 10 | **CORS only for your own domain** | `Access-Control-Allow-Origin` is your exact domain(s), never `*` together with cookies/credentials. |
| 11 | **Security headers on** | CSP, HSTS, X-Content-Type-Options, X-Frame-Options / frame-ancestors, Referrer-Policy, Permissions-Policy. Cookies `HttpOnly; Secure; SameSite`. |
| 12 | **Debug mode off** | `NODE_ENV=production`, no stack traces to users, no `/debug`, `phpinfo()`, source maps or test routes on the live site. |
| 13 | **Packages updated** | `npm audit` / `composer audit` clean of high & critical; Dependabot or Renovate turned on. |
| 14 | **Old code deleted** | Unused routes, old admin panels, backup files (`.bak`, `.zip`, `old/`) and test accounts removed from the server. |
| 15 | **Uploads checked** | Allow-list of file types (check real content, not just extension), size limit, random file names, stored outside the code folder, never executed. |
| 16 | **Database not public** | DB port closed to the internet, strong unique DB password, app uses a least-privilege DB user, backups encrypted. |

### Part C — The lock most people leave open (lock 17)

| # | Lock | What "closed" looks like |
|---|------|--------------------------|
| 17 | **Old keys in git history** | Scan the *whole* history, not just the latest code. A key that was ever committed is leaked — **deleting the commit is not enough: revoke the key, create a new one**, then clean history if needed. |

> Public GitHub commits are scanned by bots within minutes. Millions of new hard-coded secrets are found in public commits every year — treat any committed key as already stolen.

### Part D — The last lock (lock 18)

| # | Lock | What "closed" looks like |
|---|------|--------------------------|
| 18 | **Full AI security audit** | Run the prompt in [`prompts/claude-security-audit.md`](prompts/claude-security-audit.md) on the whole codebase, fix every finding, re-run until clean. Repeat after every big change. |

---

## 📂 What's inside

```
website-security-guardian/
├── README.md                      ← this checklist
├── docs/CHECKLIST.md              ← printable tick-box version
├── docs/FIX-GUIDE.md              ← how to fix each lock (with code)
├── scripts/scan-secrets.sh        ← secrets in code + full git history
├── scripts/check-live-site.sh     ← headers, HTTPS, exposed files, CORS
├── prompts/claude-security-audit.md ← copy-paste AI audit prompt
├── examples/express-hardening.js  ← Node/Express secure starter
└── skill/website-security-guardian/ ← Claude skill (SKILL.md + scripts)
```

![18 locks](assets/locks-grid.jpg)

## 🤖 Use it as a Claude skill

The folder `skill/website-security-guardian/` is a ready Claude skill. Add it to Claude and say
*"website security check karo"* / *"audit my site for security"* — Claude will run all 18 checks, cross-check every finding and fix them one by one.

![Secret scan](assets/secret-scan.jpg)

## ⚠️ Disclaimer

Use these scripts **only on websites and code you own or are authorised to test.** This checklist reduces risk; it does not guarantee a site can never be hacked. For payment or medical data, also get a professional penetration test.

## License

MIT — free to use, share and improve.
