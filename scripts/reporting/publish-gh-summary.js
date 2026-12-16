/**
 * GitHub Actions Step Summary Publisher
 * Usage: node scripts/reporting/publish-gh-summary.js <appium|selenium|load|security|complete>
 * Outputs standardized Markdown containing:
 *   Test Summary | Total Tests | Passed | Failed | Skipped | Execution Time | Security Score
 */

const fs = require('fs');
const path = require('path');

const ROOT = path.resolve(__dirname, '../..');

function readJson(rel) {
    const p = path.join(ROOT, rel);
    if (!fs.existsSync(p)) return null;
    try {
        return JSON.parse(fs.readFileSync(p, 'utf8'));
    } catch (_) {
        return null;
    }
}

function getSecurityScore() {
    const mdPath = path.join(ROOT, 'Vulnerability Test Results/executive-summary.md');
    if (fs.existsSync(mdPath)) {
        const m = fs.readFileSync(mdPath, 'utf8').match(/(\d+)\s*\/\s*100/);
        if (m) return `${m[1]} / 100`;
    }
    const inv = readJson('Vulnerability Test Results/security-inventory.json');
    if (inv && Array.isArray(inv.sastFindings)) {
        const c = inv.sastFindings.filter((f) => String(f.severity).toLowerCase() === 'critical').length;
        const h = inv.sastFindings.filter((f) => String(f.severity).toLowerCase() === 'high').length;
        const m = inv.sastFindings.filter((f) => String(f.severity).toLowerCase() === 'medium').length;
        const l = inv.sastFindings.filter((f) => String(f.severity).toLowerCase() === 'low').length;
        return `${Math.max(0, 100 - (c * 12 + h * 5 + m * 2 + l))} / 100`;
    }
    return 'N/A';
}

function formatBlock(title, { total, passed, failed, skipped = 0, durationMs = 0, securityScore = 'N/A', extraRows = [] }) {
    const lines = [
        `## ${title}`,
        '',
        '| Metric | Value |',
        '|---|---|',
        `| Test Summary | ${failed === 0 ? 'PASSED' : 'ATTENTION REQUIRED'} |`,
        `| Total Tests | ${total} |`,
        `| Passed | ${passed} |`,
        `| Failed | ${failed} |`,
        `| Skipped | ${skipped} |`,
        `| Execution Time | ${durationMs} ms |`,
        `| Security Score | ${securityScore} |`,
        ...extraRows.map(([k, v]) => `| ${k} | ${v} |`),
        ''
    ];
    return lines.join('\n');
}

function main() {
    const mode = (process.argv[2] || 'complete').toLowerCase();
    const secScore = getSecurityScore();
    let out = '';

    if (mode === 'appium') {
        const r = readJson('appium-tests/appium-75-results.json') || readJson('reports/appium-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        out = formatBlock('Appium Mobile Testing Summary', {
            total: r.totalCases || 0,
            passed: r.passed || 0,
            failed: r.failed || 0,
            durationMs: r.totalDurationMs || 0,
            securityScore: 'N/A (Mobile E2E Suite)',
            extraRows: [['Platform Coverage', r.platform || 'Android (UiAutomator2) + iOS (XCUITest)']]
        });
    } else if (mode === 'selenium') {
        const pom = readJson('selenium-tests/selenium-75-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        const live = readJson('selenium-tests/selenium-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        out = formatBlock('Selenium Cross-Browser Testing Summary', {
            total: (live.totalCases || 0) || (pom.totalCases || 0),
            passed: (live.passed || 0) || (pom.passed || 0),
            failed: (live.failed || 0) + (pom.failed || 0),
            durationMs: (live.totalDurationMs || 0) + (pom.totalDurationMs || 0),
            securityScore: 'N/A (Web UI Suite)',
            extraRows: [
                ['POM Contract Suite', `${pom.passed}/${pom.totalCases} Passed`],
                ['Live WebDriver Suite', `${live.passed}/${live.totalCases} Passed (${live.runner || 'Chrome/Firefox/Edge'})`]
            ]
        });
    } else if (mode === 'load') {
        const r = readJson('reports/load-testing-report.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0, aggregateMetrics: {} };
        const k6 = readJson('reports/k6-baseline-summary.json');
        const m = r.aggregateMetrics || {};
        const extra = [
            ['Average Response Time', `${k6 ? k6.avgResponseTimeMs : (m.avgResponseTimeMs || 0)} ms`],
            ['Min / Max Response (k6)', k6 ? `${k6.minResponseTimeMs} ms / ${k6.maxResponseTimeMs} ms` : 'See CSV/JSON report'],
            ['p95 Latency', `${k6 ? k6.p95LatencyMs : (m.p95MaxMs || 0)} ms`],
            ['RPS', `${k6 ? k6.rps : (m.avgRps || 0)} req/s`],
            ['Throughput', `${k6 ? k6.throughputKBps : (m.avgThroughputKBps || 0)} KB/s`],
            ['Error Rate', `${k6 ? k6.errorRatePct : (m.errorRatePct || 0)} %`]
        ];
        out = formatBlock('Load & Performance Testing Summary', {
            total: r.totalCases || 0,
            passed: r.passed || 0,
            failed: r.failed || 0,
            durationMs: r.totalDurationMs || 0,
            securityScore: 'N/A (Load Suite)',
            extraRows: extra
        });
    } else if (mode === 'security') {
        const r = readJson('security-tests/security-75-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0, endpointsCount: 0 };
        const inv = readJson('Vulnerability Test Results/security-inventory.json') || { sastFindings: [], stack: { framework: [] } };
        const crits = (inv.sastFindings || []).filter((f) => String(f.severity).toLowerCase() === 'critical').length;
        out = formatBlock('Security & DevSecOps Summary', {
            total: r.totalCases || 0,
            passed: r.passed || 0,
            failed: r.failed || 0,
            durationMs: r.totalDurationMs || 0,
            securityScore: secScore,
            extraRows: [
                ['Detected Stack', (inv.stack && inv.stack.framework || []).join(', ') || 'Auto-detected'],
                ['Discovered Endpoints', r.endpointsCount || (inv.endpoints || []).length],
                ['Critical Vulnerabilities', crits]
            ]
        });
    } else {
        const a = readJson('appium-tests/appium-75-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        const s = readJson('selenium-tests/selenium-75-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        const l = readJson('reports/load-testing-report.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        const sec = readJson('security-tests/security-75-results.json') || { totalCases: 0, passed: 0, failed: 0, totalDurationMs: 0 };
        const total = (a.totalCases || 0) + (s.totalCases || 0) + (l.totalCases || 0) + (sec.totalCases || 0);
        const passed = (a.passed || 0) + (s.passed || 0) + (l.passed || 0) + (sec.passed || 0);
        const failed = (a.failed || 0) + (s.failed || 0) + (l.failed || 0) + (sec.failed || 0);
        const dur = (a.totalDurationMs || 0) + (s.totalDurationMs || 0) + (l.totalDurationMs || 0) + (sec.totalDurationMs || 0);
        out = formatBlock('Complete SecureShieldX QA Pipeline Summary (300 Test Cases)', {
            total,
            passed,
            failed,
            durationMs: dur,
            securityScore: secScore,
            extraRows: [
                ['Stage 1: Security', `${sec.passed}/${sec.totalCases} Passed`],
                ['Stage 2: Appium', `${a.passed}/${a.totalCases} Passed`],
                ['Stage 3: Selenium', `${s.passed}/${s.totalCases} Passed`],
                ['Stage 4: Load', `${l.passed}/${l.totalCases} Passed`]
            ]
        });
    }

    console.log(out);
    if (process.env.GITHUB_STEP_SUMMARY) {
        fs.appendFileSync(process.env.GITHUB_STEP_SUMMARY, out + '\n', 'utf8');
    }
}

main();
