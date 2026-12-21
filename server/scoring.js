function phoneScore({ reports = [], whitelist = false, disputed = false, now = Date.now() }) {
  if (whitelist) return { score: 0, status: 'official' };
  if (disputed) return { score: 5, status: 'unknown' };
  const cutoff = now - 365 * 86400000;
  const unique = new Map();
  for (const report of reports) {
    if (report.reportedAt < cutoff) continue;
    if (!unique.has(report.deviceHash)) unique.set(report.deviceHash, []);
    unique.get(report.deviceHash).push(report.reportedAt);
  }
  let score = 0;
  for (const times of unique.values()) {
    const latest = Math.max(...times);
    const ageDays = Math.max(0, (now - latest) / 86400000);
    score += Math.max(4, 20 - ageDays * 0.12);
  }
  const status = score >= 60 ? 'confirmed_scam' : score >= 20 ? 'reported' : reports.length ? 'suspicious' : 'unknown';
  return { score: Math.round(Math.min(100, score)), status };
}

module.exports = { phoneScore };
