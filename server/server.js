require('dotenv').config();
const crypto = require('crypto');
const express = require('express');
const helmet = require('helmet');
const cors = require('cors');
const rateLimit = require('express-rate-limit');
const Database = require('better-sqlite3');
const { z } = require('zod');

const app = express();
const db = new Database(process.env.DB_PATH || 'scam-shield.sqlite');
db.exec(require('fs').readFileSync(require('path').join(__dirname, 'schema.sql'), 'utf8'));
app.use(helmet());
app.use(cors({ origin: process.env.CORS_ORIGIN?.split(',') || '*' }));
app.use(express.json({ limit: '64kb' }));
app.use(rateLimit({ windowMs: 60_000, limit: 120, standardHeaders: 'draft-7' }));

const domains = [
  'kaspi-pay.xyz', 'kaspi-secure.top', 'halyk-secure.click', 'e-gov-kz.xyz',
  'kazpost-tracking.top', 'freedombank-support.click', 'jusan-login.xyz'
];
const phones = ['+77001234567', '+77770001122', '88005553535'];
const rules = [
  ['urgency', 'Давление и срочность', 22], ['secrets', 'Запрос секретных данных', 28],
  ['impersonation', 'Выдача себя за организацию', 20], ['prize', 'Приз или лёгкие деньги', 18],
  ['relative', 'История о родственнике', 24], ['messenger', 'Перевод в мессенджер', 14],
  ['shortener', 'Сокращённая ссылка', 20], ['brand-lookalike', 'Поддельный бренд-домен', 30],
  ['punycode', 'Punycode-домен', 24], ['ip-url', 'IP-адрес в ссылке', 26],
  ['cheap-tld', 'Надёжность дешёвого домена', 18], ['http-link', 'Небезопасный HTTP', 16],
  ['many-subdomains', 'Слишком много поддоменов', 18], ['remote-app', 'Просьба установить приложение', 22],
  ['payment', 'Просьба перевести деньги', 20], ['card-number', 'Запрос номера карты', 26],
  ['password', 'Запрос пароля', 28], ['courier', 'Фальшивый курьер', 18],
  ['job-deposit', 'Предоплата за вакансию', 20], ['crypto', 'Криптоинвестиции', 22]
];

app.get('/rules', (_req, res) => res.json({
  version: process.env.RULES_VERSION || '2026-01',
  rules: rules.map(([id, title, weight]) => ({ id, title, weight })),
  blacklist: { domains, phones }
}));

const checkSchema = z.object({ text: z.string().max(5000).optional(), url: z.string().url().optional(), phone: z.string().max(40).optional() }).refine(v => v.text || v.url || v.phone, { message: 'At least one check value is required' });
app.post('/check', (req, res) => {
  const parsed = checkSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: parsed.error.issues });
  const value = parsed.data;
  const haystack = `${value.text || ''} ${value.url || ''} ${value.phone || ''}`.toLowerCase();
  const matchedDomains = domains.filter(d => haystack.includes(d));
  const matchedPhones = phones.filter(p => haystack.replace(/\s/g, '').includes(p));
  res.json({ matches: [...matchedDomains.map(d => ({ type: 'domain', value: d })), ...matchedPhones.map(p => ({ type: 'phone', value: p }))] });
});

const e164Schema = z.object({ phone: z.string().regex(/^\+[1-9]\d{7,14}$/), senderName: z.string().max(100).optional(), text: z.string().max(5000).optional() });
const phoneHash = (phone) => crypto.createHash('sha256').update(`${process.env.REPORT_SALT || 'local-dev'}:${phone}`).digest('hex');
function phoneSummary(phone) {
  const hash = phoneHash(phone);
  const rows = db.prepare('SELECT category, device_hash, created_at FROM phone_reports WHERE phone_hash=?').all(hash);
  const categories = {};
  const uniqueDevices = new Set();
  for (const row of rows) {
    categories[row.category] = (categories[row.category] || 0) + 1;
    uniqueDevices.add(row.device_hash);
  }
  const foreign = !phone.startsWith('+7');
  const status = rows.length >= 5 ? 'confirmed_scam' : rows.length > 0 ? 'reported' : 'unknown';
  return { phone, counts: { reports: rows.length, uniqueReporters: uniqueDevices.size }, categories, status, foreign };
}

app.post('/phone/check', (req, res) => {
  const parsed = e164Schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: parsed.error.issues });
  const summary = phoneSummary(parsed.data.phone);
  const impersonation = /kaspi|halyk|jusan|bank/i.test(`${parsed.data.senderName || ''} ${parsed.data.text || ''}`);
  const blacklist = phones.includes(parsed.data.phone);
  res.json({
    ...summary,
    confidence: summary.counts.reports ? Math.min(99, 35 + summary.counts.uniqueReporters * 8) : 10,
    evidence: [
      ...(blacklist ? [{ type: 'blacklist', message: 'Номер находится в локальном blacklist' }] : []),
      ...(summary.counts.reports ? [{ type: 'community', message: `Жалоб: ${summary.counts.reports} от ${summary.counts.uniqueReporters} уникальных пользователей` }] : []),
      ...(impersonation && summary.foreign ? [{ type: 'identity', message: 'Номер иностранный, а сообщение от имени банка' }] : [])
    ]
  });
});

app.post('/phone/report', (req, res) => {
  const schema = z.object({ deviceId: z.string().min(8).max(100), phone: z.string().regex(/^\+[1-9]\d{7,14}$/), category: z.string().min(2).max(40), comment: z.string().max(1000).optional() });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: parsed.error.issues });
  const hash = phoneHash(parsed.data.phone);
  const deviceHash = crypto.createHash('sha256').update(`${process.env.REPORT_SALT || 'local-dev'}:${parsed.data.deviceId}`).digest('hex');
  const commentHash = parsed.data.comment ? crypto.createHash('sha256').update(`${process.env.REPORT_SALT || 'local-dev'}:${parsed.data.comment}`).digest('hex') : null;
  try {
    db.prepare('INSERT INTO phone_reports(device_hash,phone_hash,category,comment_hash) VALUES(?,?,?,?)').run(deviceHash, hash, parsed.data.category, commentHash);
  } catch (error) {
    if (!String(error).includes('UNIQUE')) throw error;
  }
  res.json({ accepted: true, newStatus: phoneSummary(parsed.data.phone).status });
});

app.post('/phone/dispute', (req, res) => {
  const schema = z.object({ deviceId: z.string().min(8).max(100), phone: z.string().regex(/^\+[1-9]\d{7,14}$/), reason: z.string().min(3).max(1000) });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: parsed.error.issues });
  const deviceHash = crypto.createHash('sha256').update(`${process.env.REPORT_SALT || 'local-dev'}:${parsed.data.deviceId}`).digest('hex');
  const reasonHash = crypto.createHash('sha256').update(`${process.env.REPORT_SALT || 'local-dev'}:${parsed.data.reason}`).digest('hex');
  db.prepare('INSERT INTO phone_disputes(device_hash,phone_hash,reason_hash) VALUES(?,?,?)').run(deviceHash, phoneHash(parsed.data.phone), reasonHash);
  res.json({ accepted: true });
});

app.get('/phone/:e164/summary', (req, res) => {
  if (!/^\+[1-9]\d{7,14}$/.test(req.params.e164)) return res.status(400).json({ error: 'Invalid E.164 phone' });
  res.json(phoneSummary(req.params.e164));
});

app.post('/check/combined', (req, res) => {
  const schema = z.object({ phone: z.string().regex(/^\+[1-9]\d{7,14}$/).optional(), text: z.string().max(5000).optional(), url: z.string().url().optional() });
  const parsed = schema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: parsed.error.issues });
  const phone = parsed.data.phone ? phoneSummary(parsed.data.phone) : null;
  const haystack = `${parsed.data.text || ''} ${parsed.data.url || ''}`.toLowerCase();
  const linkMatches = domains.filter(d => haystack.includes(d));
  const textSignals = /срочно|sms|смс|cvv|pin|парол|kaspi|halyk|вы выиграли/i.test(haystack);
  const phoneScore = phone?.status === 'confirmed_scam' ? 45 : phone?.status === 'reported' ? 25 : 0;
  const textScore = textSignals ? 35 : 0;
  const linkScore = linkMatches.length ? 40 : 0;
  const score = Math.min(100, phoneScore + textScore + linkScore);
  const explanations = [
    ...(phoneScore ? [`Номер: ${phone.status === 'confirmed_scam' ? 'подтверждённое мошенничество' : 'есть жалобы сообщества'}.`] : []),
    ...(textScore ? ['Текст: обнаружены признаки давления или запрос секретных данных.'] : []),
    ...(linkScore ? ['Ссылка: домен есть в blacklist.'] : [])
  ];
  res.json({ score, verdict: score >= 65 ? 'dangerous' : score >= 30 ? 'suspicious' : 'safe', explanation: explanations.join(' ') || 'Явных признаков не найдено.' });
});

app.get('/phone/blacklist/delta', (req, res) => {
  const version = req.query.version || '0';
  res.json({ version: process.env.PHONE_BLACKLIST_VERSION || '2026-01', changed: version !== (process.env.PHONE_BLACKLIST_VERSION || '2026-01'), phones });
});

const reportSchema = z.object({
  deviceId: z.string().min(8).max(100),
  type: z.enum(['phone', 'url', 'text']),
  value: z.string().min(1).max(5000),
  comment: z.string().max(1000).optional()
});
app.post('/report', (req, res) => {
  const parsed = reportSchema.safeParse(req.body);
  if (!parsed.success) return res.status(400).json({ error: parsed.error.issues });
  const { deviceId, type, value, comment } = parsed.data;
  const valueHash = crypto.createHash('sha256').update(value).digest('hex');
  const textHash = type === 'text' ? valueHash : null;
  const existing = db.prepare('SELECT id FROM reports WHERE type = ? AND value_hash = ?').get(type, valueHash);
  if (!existing) {
    db.prepare('INSERT INTO reports(device_hash, type, value_hash, text_hash, comment) VALUES (?, ?, ?, ?, ?)').run(
      crypto.createHash('sha256').update(deviceId).digest('hex'), type, valueHash, textHash, comment || null
    );
  }
  db.prepare(`INSERT INTO report_counts(type,value_hash,count) VALUES(?,?,1)
    ON CONFLICT(type,value_hash) DO UPDATE SET count=count+1`).run(type, valueHash);
  const count = db.prepare('SELECT count FROM report_counts WHERE type = ? AND value_hash = ?').get(type, valueHash).count;
  res.status(201).json({ ok: true, deduplicated: Boolean(existing), count });
});

app.get('/stats', (_req, res) => {
  const schemes = db.prepare('SELECT type, COUNT(*) AS count FROM reports GROUP BY type ORDER BY count DESC LIMIT 10').all();
  const domainsReport = db.prepare("SELECT value_hash, COUNT(*) AS count FROM reports WHERE type='url' GROUP BY value_hash ORDER BY count DESC LIMIT 10").all();
  res.json({ topSchemes: schemes, topReportedDomains: domainsReport });
});

app.use((error, _req, res, _next) => {
  console.error(error);
  res.status(500).json({ error: 'Internal server error' });
});

app.listen(Number(process.env.PORT || 3000), () => console.log(`Shoply API listening on ${process.env.PORT || 3000}`));
