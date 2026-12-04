// Website Security Guardian — Node/Express secure starter
// npm i express helmet express-rate-limit cors argon2 zod multer file-type cookie-parser
// Covers locks 1, 3–12, 15. Adapt to your app.

require('dotenv').config();                       // lock 1: secrets only from env
const express = require('express');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');
const cors = require('cors');
const argon2 = require('argon2');
const { z } = require('zod');
const multer = require('multer');
const crypto = require('crypto');
const path = require('path');

const app = express();
const PROD = process.env.NODE_ENV === 'production';
app.disable('x-powered-by');                      // lock 11/12: don't reveal stack
app.set('trust proxy', 1);
app.use(express.json({ limit: '100kb' }));

// lock 11: security headers
app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      scriptSrc: ["'self'"],
      imgSrc: ["'self'", 'data:', 'https:'],
      objectSrc: ["'none'"],
      frameAncestors: ["'none'"],
      upgradeInsecureRequests: [],
    },
  },
  hsts: { maxAge: 31536000, includeSubDomains: true, preload: true },
  referrerPolicy: { policy: 'strict-origin-when-cross-origin' },
}));
app.use((req, res, next) => { res.setHeader('Permissions-Policy', 'camera=(), microphone=(), geolocation=()'); next(); });

// lock 10: CORS only for own domains
const ALLOWED = (process.env.ALLOWED_ORIGINS || 'https://yourdomain.com').split(',');
app.use(cors({ origin: (o, cb) => cb(null, !o || ALLOWED.includes(o)), credentials: true }));

// lock 8: rate limit on auth routes
const authLimiter = rateLimit({ windowMs: 15 * 60 * 1000, limit: 5, standardHeaders: true, legacyHeaders: false });

// lock 3 + 9: server-side auth on every route
function requireUser(req, res, next) {
  if (!req.session?.userId) return res.status(401).json({ error: 'Login required' });
  next();
}
function requireAdmin(req, res, next) {
  if (req.session?.role !== 'admin') return res.status(403).json({ error: 'Forbidden' });
  next();
}

// lock 5: validate every input
const signupSchema = z.object({
  email: z.string().email().max(254),
  password: z.string().min(10).max(128),
  name: z.string().trim().min(1).max(80),
});

// lock 6: hash passwords with Argon2id
app.post('/api/signup', authLimiter, async (req, res) => {
  const parsed = signupSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: 'Invalid input' });
  const hash = await argon2.hash(parsed.data.password, { type: argon2.argon2id });
  // lock 5: parameterised query — never string-join SQL
  // await db.execute('INSERT INTO users (email, name, pass_hash) VALUES (?, ?, ?)', [email, name, hash]);
  res.json({ ok: true });
});

// lock 4: each user sees only their own data (no IDOR)
app.get('/api/orders/:id', requireUser, async (req, res) => {
  // const [rows] = await db.execute('SELECT * FROM orders WHERE id = ? AND user_id = ?', [req.params.id, req.session.userId]);
  // if (!rows.length) return res.status(404).end();
  res.json({ ok: true });
});

app.use('/api/admin', requireUser, requireAdmin);   // lock 3: admin APIs, not only admin pages

// lock 15: safe uploads
const UPLOAD_DIR = path.join(__dirname, '..', 'private_uploads'); // outside web root
const upload = multer({
  storage: multer.diskStorage({
    destination: UPLOAD_DIR,
    filename: (req, file, cb) => cb(null, crypto.randomUUID()),   // random name, no extension tricks
  }),
  limits: { fileSize: 5 * 1024 * 1024, files: 1 },
});
app.post('/api/upload', requireUser, upload.single('file'), async (req, res) => {
  const { fileTypeFromFile } = await import('file-type');
  const type = await fileTypeFromFile(req.file.path);              // check real content, not extension
  if (!type || !['image/jpeg', 'image/png', 'image/webp', 'application/pdf'].includes(type.mime)) {
    require('fs').unlinkSync(req.file.path);
    return res.status(400).json({ error: 'File type not allowed' });
  }
  res.json({ ok: true });
});

// lock 12: no stack traces to users
app.use((err, req, res, next) => {
  console.error(err);                                // log server-side only (never log passwords/OTPs)
  res.status(500).json({ error: PROD ? 'Something went wrong' : err.message });
});

app.listen(process.env.PORT || 3000);
// lock 7: escape output in templates; for user rich text use DOMPurify before rendering.
// lock 11: session cookies -> { httpOnly: true, secure: true, sameSite: 'lax' }
