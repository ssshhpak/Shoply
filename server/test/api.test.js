const test = require('node:test');
const assert = require('node:assert/strict');
const { spawn } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');

let server;
let port;
test.before(async () => {
  port = 3310 + Math.floor(Math.random() * 100);
  const db = path.join(__dirname, `api-${process.pid}.sqlite`);
  fs.rmSync(db, { force: true });
  server = spawn(process.execPath, ['server.js'], { cwd: path.join(__dirname, '..'), env: { ...process.env, PORT: String(port), DB_PATH: db } });
  for (let i = 0; i < 40; i++) {
    try { await fetch(`http://127.0.0.1:${port}/rules`); break; } catch { await new Promise(r => setTimeout(r, 100)); }
  }
});
test.after(() => server.kill('SIGTERM'));

test('all API endpoints', async () => {
  const base = `http://127.0.0.1:${port}`;
  let response = await fetch(`${base}/rules`);
  assert.equal(response.status, 200);
  response = await fetch(`${base}/check`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ text: 'Kaspi' }) });
  assert.equal(response.status, 200);
  response = await fetch(`${base}/report`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ deviceId: 'device-test-123', type: 'text', value: 'test report' }) });
  assert.equal(response.status, 201);
  response = await fetch(`${base}/stats`);
  assert.equal(response.status, 200);
  response = await fetch(`${base}/phone/check`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ phone: '+77001234567' }) });
  assert.equal(response.status, 200);
  response = await fetch(`${base}/phone/report`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ deviceId: 'device-test-123', phone: '+77001234567', category: 'bank scam' }) });
  assert.equal(response.status, 200);
  response = await fetch(`${base}/phone/dispute`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ deviceId: 'device-test-123', phone: '+77001234567', reason: 'official number' }) });
  assert.equal(response.status, 200);
  response = await fetch(`${base}/phone/%2B77001234567/summary`);
  assert.equal(response.status, 200);
  response = await fetch(`${base}/check/combined`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ phone: '+77001234567', text: 'Срочно отправьте SMS-код' }) });
  assert.equal(response.status, 200);
  response = await fetch(`${base}/phone/blacklist/delta?version=0`);
  assert.equal(response.status, 200);
});
