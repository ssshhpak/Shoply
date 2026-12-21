const test = require('node:test');
const assert = require('node:assert/strict');
const { phoneScore } = require('../scoring');
const now = Date.UTC(2026, 0, 1);

test('recent reports decay over time', () => {
  const recent = phoneScore({ now, reports: [{ deviceHash: 'a', reportedAt: now }] }).score;
  const old = phoneScore({ now, reports: [{ deviceHash: 'a', reportedAt: now - 300 * 86400000 }] }).score;
  assert(recent > old);
});
test('unique reporters are counted separately', () => {
  const unique = phoneScore({ now, reports: [{ deviceHash: 'a', reportedAt: now }, { deviceHash: 'b', reportedAt: now }] }).score;
  const duplicate = phoneScore({ now, reports: [{ deviceHash: 'a', reportedAt: now }, { deviceHash: 'a', reportedAt: now }] }).score;
  assert(unique > duplicate);
});
test('whitelist has priority', () => {
  assert.deepEqual(phoneScore({ whitelist: true, disputed: true, reports: [{ deviceHash: 'a', reportedAt: now }] }), { score: 0, status: 'official' });
});
test('disputed number is not scored', () => {
  assert.equal(phoneScore({ disputed: true, reports: [{ deviceHash: 'a', reportedAt: now }] }).status, 'unknown');
});
test('abuse by many reports from one device remains bounded', () => {
  const result = phoneScore({ now, reports: Array.from({ length: 100 }, () => ({ deviceHash: 'abuser', reportedAt: now })) });
  assert(result.score <= 20);
});
