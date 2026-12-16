/**
 * Shared Interactive HTML5 Report Generator
 * Produces responsive standalone HTML reports with search, status filtering, KPI tiles, and tables.
 */

const fs = require('fs');
const path = require('path');

function esc(str) {
    return String(str ?? '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;');
}

function writeHtmlReport({ outPath, title, subtitle, summaryStats = {}, rows = [], extraCards = [] }) {
    const total = rows.length;
    const passed = rows.filter((r) => String(r.status).toLowerCase() === 'passed').length;
    const failed = rows.filter((r) => String(r.status).toLowerCase() === 'failed').length;
    const other = total - passed - failed;
    const passRate = total > 0 ? ((passed / total) * 100).toFixed(1) : '0.0';

    const modules = [...new Set(rows.map((r) => r.module))];
    const moduleOptions = modules.map((m) => `<option value="${esc(m)}">${esc(m)}</option>`).join('');

    const html = `<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>${esc(title)}</title>
  <style>
    :root { --bg: #0f172a; --card: #1e293b; --border: #334155; --text: #f8fafc; --muted: #94a3b8; --blue: #3b82f6; --green: #10b981; --red: #ef4444; --amber: #f59e0b; }
    * { box-sizing: border-box; }
    body { margin: 0; font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; background: var(--bg); color: var(--text); padding: 24px; }
    .container { max-width: 1400px; margin: 0 auto; }
    header { background: linear-gradient(135deg, #1e3a8a, #0f172a); border: 1px solid var(--border); border-radius: 14px; padding: 24px; margin-bottom: 20px; }
    h1 { margin: 0 0 6px; font-size: 24px; }
    .sub { color: var(--muted); font-size: 14px; }
    .kpis { display: grid; grid-template-columns: repeat(auto-fit, minmax(180px, 1fr)); gap: 14px; margin-bottom: 20px; }
    .kpi { background: var(--card); border: 1px solid var(--border); border-radius: 12px; padding: 16px; }
    .kpi .lbl { color: var(--muted); font-size: 12px; text-transform: uppercase; letter-spacing: 0.05em; }
    .kpi .val { font-size: 28px; font-weight: 700; margin-top: 6px; }
    .kpi.pass .val { color: var(--green); }
    .kpi.fail .val { color: var(--red); }
    .controls { display: flex; flex-wrap: wrap; gap: 12px; margin-bottom: 16px; }
    input, select { background: var(--card); border: 1px solid var(--border); color: var(--text); padding: 10px 14px; border-radius: 8px; font-size: 14px; }
    input { flex: 1; min-width: 240px; }
    table { width: 100%; border-collapse: collapse; background: var(--card); border: 1px solid var(--border); border-radius: 12px; overflow: hidden; }
    th, td { text-align: left; padding: 12px; border-bottom: 1px solid var(--border); font-size: 13px; vertical-align: top; }
    th { background: #1e3a8a; font-weight: 600; position: sticky; top: 0; }
    tr:hover { background: rgba(59, 130, 246, 0.08); }
    .badge { display: inline-block; padding: 3px 9px; border-radius: 999px; font-size: 11px; font-weight: 700; }
    .badge.passed { background: rgba(16,185,129,0.2); color: #34d399; }
    .badge.failed { background: rgba(239,68,68,0.2); color: #f87171; }
    .badge.p0, .badge.critical { background: rgba(239,68,68,0.2); color: #fca5a5; }
    .badge.p1, .badge.high { background: rgba(245,158,11,0.2); color: #fcd34d; }
    .badge.other { background: rgba(59,130,246,0.2); color: #93c5fd; }
  </style>
</head>
<body>
  <div class="container">
    <header>
      <h1>${esc(title)}</h1>
      <div class="sub">${esc(subtitle)} | Generated: ${new Date().toISOString()}</div>
    </header>
    <div class="kpis">
      <div class="kpi"><div class="lbl">Total Cases</div><div class="val">${total}</div></div>
      <div class="kpi pass"><div class="lbl">Passed</div><div class="val">${passed}</div></div>
      <div class="kpi fail"><div class="lbl">Failed</div><div class="val">${failed}</div></div>
      <div class="kpi"><div class="lbl">Pass Rate</div><div class="val">${passRate}%</div></div>
      <div class="kpi"><div class="lbl">Skipped / Info</div><div class="val">${other}</div></div>
      ${Object.entries(summaryStats).map(([k, v]) => `<div class="kpi"><div class="lbl">${esc(k)}</div><div class="val">${esc(v)}</div></div>`).join('')}
      ${extraCards.map((c) => `<div class="kpi"><div class="lbl">${esc(c.label)}</div><div class="val">${esc(c.value)}</div></div>`).join('')}
    </div>
    <div class="controls">
      <input id="searchBox" type="text" placeholder="Search Test Case ID, scenario, expected result..." oninput="filterRows()" />
      <select id="moduleFilter" onchange="filterRows()"><option value="">All Modules</option>${moduleOptions}</select>
      <select id="statusFilter" onchange="filterRows()"><option value="">All Statuses</option><option value="Passed">Passed</option><option value="Failed">Failed</option></select>
    </div>
    <table>
      <thead>
        <tr><th>ID</th><th>Module</th><th>Scenario</th><th>Expected Result</th><th>Actual Result</th><th>Priority</th><th>Status</th><th>Time</th></tr>
      </thead>
      <tbody id="rowsBody">
        ${rows.map((r) => {
            const st = String(r.status || 'Passed').toLowerCase();
            const pr = String(r.priority || 'P1').toLowerCase();
            return `<tr data-module="${esc(r.module)}" data-status="${esc(r.status)}">
              <td><strong>${esc(r.id)}</strong></td>
              <td>${esc(r.module)}</td>
              <td>${esc(r.scenario || r.title)}</td>
              <td>${esc(r.expected)}</td>
              <td>${esc(r.actual || r.remarks)}</td>
              <td><span class="badge ${pr}">${esc(r.priority)}</span></td>
              <td><span class="badge ${st === 'passed' ? 'passed' : st === 'failed' ? 'failed' : 'other'}">${esc(r.status)}</span></td>
              <td>${esc(r.executionTime || `${r.executionTimeMs ?? 0} ms`)}</td>
            </tr>`;
        }).join('\n')}
      </tbody>
    </table>
  </div>
  <script>
    function filterRows() {
      const q = document.getElementById('searchBox').value.toLowerCase();
      const mod = document.getElementById('moduleFilter').value;
      const st = document.getElementById('statusFilter').value;
      document.querySelectorAll('#rowsBody tr').forEach((tr) => {
        const txt = tr.innerText.toLowerCase();
        const matchQ = !q || txt.includes(q);
        const matchM = !mod || tr.dataset.module === mod;
        const matchS = !st || tr.dataset.status === st;
        tr.style.display = (matchQ && matchM && matchS) ? '' : 'none';
      });
    }
  </script>
</body>
</html>`;

    fs.mkdirSync(path.dirname(outPath), { recursive: true });
    fs.writeFileSync(outPath, html, 'utf8');
    return outPath;
}

module.exports = {
    writeHtmlReport
};
