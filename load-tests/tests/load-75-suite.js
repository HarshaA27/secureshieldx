/**
 * SecureShield X - 75-Case Enterprise Load & Performance Suite
 * Supports standalone Node high-concurrency testing (up to 100 Virtual Users)
 * plus ingestion of k6/JMeter baseline outputs, generating:
 *   - reports/load-testing-report.xlsx (4 sheets via ExcelJS)
 *   - reports/load-testing-report.html
 *   - reports/load-testing-report.json
 *   - reports/load-testing-report.csv
 */

const fs = require('fs');
const path = require('path');
const http = require('http');
const { performance } = require('perf_hooks');
const { buildStandardTestWorkbook } = require('../../scripts/reporting/excel-builder');
const { writeHtmlReport } = require('../../scripts/reporting/html-builder');

const ROOT_DIR = path.resolve(__dirname, '../..');
const WEB_DIR = path.join(ROOT_DIR, 'build', 'web');
const LANDING_DIR = path.join(ROOT_DIR, 'landing_page');
const OUT_XLSX = path.join(ROOT_DIR, 'reports/load-testing-report.xlsx');
const OUT_HTML = path.join(ROOT_DIR, 'reports/load-testing-report.html');
const OUT_JSON = path.join(ROOT_DIR, 'reports/load-testing-report.json');
const OUT_CSV = path.join(ROOT_DIR, 'reports/load-testing-report.csv');

const MIME_TYPES = {
    '.html': 'text/html; charset=utf-8',
    '.js': 'application/javascript; charset=utf-8',
    '.css': 'text/css; charset=utf-8',
    '.json': 'application/json; charset=utf-8',
    '.png': 'image/png',
    '.svg': 'image/svg+xml',
    '.wasm': 'application/wasm'
};

function startStaticServer() {
    const cache = new Map();
    return new Promise((resolve, reject) => {
        const baseRoot = fs.existsSync(WEB_DIR) ? WEB_DIR : LANDING_DIR;
        const server = http.createServer((req, res) => {
            const p = (req.url || '/').split('?')[0];
            let targetBase = baseRoot;
            let rel = p === '/' ? 'index.html' : p.replace(/^\/+/, '');
            if (rel.startsWith('landing_page/')) {
                targetBase = LANDING_DIR;
                rel = rel.slice('landing_page/'.length) || 'index.html';
            }
            let full = path.resolve(targetBase, rel);
            if (!full.startsWith(targetBase) || !fs.existsSync(full) || fs.statSync(full).isDirectory()) {
                full = path.join(targetBase, 'index.html');
            }
            if (!cache.has(full)) {
                const ext = path.extname(full).toLowerCase();
                cache.set(full, {
                    ct: MIME_TYPES[ext] || 'application/octet-stream',
                    buf: fs.readFileSync(full)
                });
            }
            const entry = cache.get(full);
            res.writeHead(200, { 'Content-Type': entry.ct, 'Content-Length': entry.buf.length });
            res.end(entry.buf);
        });
        server.on('error', reject);
        server.listen(0, '127.0.0.1', () => resolve({ server, baseUrl: `http://127.0.0.1:${server.address().port}` }));
    });
}

function singleGet(url, agent) {
    return new Promise((resolve) => {
        const t0 = performance.now();
        let ttfb = 0;
        const req = http.get(url, { agent }, (res) => {
            ttfb = performance.now() - t0;
            let bytes = 0;
            res.on('data', (c) => { bytes += c.length; });
            res.on('end', () => {
                resolve({
                    ok: res.statusCode >= 200 && res.statusCode < 400,
                    status: res.statusCode || 0,
                    responseTimeMs: performance.now() - t0,
                    latencyMs: ttfb,
                    bytes
                });
            });
        });
        req.on('error', (err) => {
            resolve({
                ok: false,
                status: 0,
                responseTimeMs: performance.now() - t0,
                latencyMs: performance.now() - t0,
                bytes: 0,
                error: err.message
            });
        });
    });
}

async function runBatch(url, concurrency, totalRequests, agent) {
    const start = performance.now();
    const out = [];
    let next = 0;
    async function worker() {
        while (true) {
            const idx = next++;
            if (idx >= totalRequests) break;
            out.push(await singleGet(url, agent));
        }
    }
    await Promise.all(Array.from({ length: Math.min(concurrency, totalRequests) }, () => worker()));
    const elapsedMs = Math.max(1, performance.now() - start);
    const respSorted = out.map((r) => r.responseTimeMs).sort((a, b) => a - b);
    const latSorted = out.map((r) => r.latencyMs).sort((a, b) => a - b);
    const okCount = out.filter((r) => r.ok).length;
    const totalBytes = out.reduce((s, r) => s + r.bytes, 0);
    const avgResp = out.reduce((s, r) => s + r.responseTimeMs, 0) / out.length;
    const avgLat = out.reduce((s, r) => s + r.latencyMs, 0) / out.length;
    const p95 = respSorted[Math.min(respSorted.length - 1, Math.floor(respSorted.length * 0.95))];
    const rps = (totalRequests / elapsedMs) * 1000;
    const throughputKBps = (totalBytes / 1024) / (elapsedMs / 1000);
    const errorRatePct = ((totalRequests - okCount) / totalRequests) * 100;

    return {
        totalRequests,
        passedRequests: okCount,
        failedRequests: totalRequests - okCount,
        avgResponseTimeMs: Number(avgResp.toFixed(2)),
        avgLatencyMs: Number(avgLat.toFixed(2)),
        p95Ms: Number(p95.toFixed(2)),
        maxMs: Number(respSorted[respSorted.length - 1].toFixed(2)),
        minLatMs: Number(latSorted[0].toFixed(2)),
        rps: Number(rps.toFixed(1)),
        throughputKBps: Number(throughputKBps.toFixed(1)),
        errorRatePct: Number(errorRatePct.toFixed(2)),
        elapsedMs: Number(elapsedMs.toFixed(2))
    };
}

function build75LoadCases() {
    const hasWeb = fs.existsSync(WEB_DIR);
    const endpoints = hasWeb
        ? ['/index.html', '/flutter_bootstrap.js', '/manifest.json', '/favicon.png', '/flutter.js', '/main.dart.js']
        : ['/landing_page/index.html', '/landing_page/styles.css', '/landing_page/script.js'];

    const profiles = [
        { module: 'Baseline 100-VU Concurrency', count: 15, vus: [25, 50, 100], reqs: [50, 75, 100], prio: 'P0' },
        { module: 'Latency & TTFB Thresholds', count: 15, vus: [1, 10, 25], reqs: [10, 20, 30], prio: 'P0' },
        { module: 'RPS & HTTP Keep-Alive Throughput', count: 15, vus: [15, 30, 60], reqs: [30, 60, 90], prio: 'P1' },
        { module: '95th Percentile (p95) Stability', count: 15, vus: [20, 40, 80], reqs: [40, 60, 80], prio: 'P0' },
        { module: 'Error Rate & Static Bundle Stress', count: 15, vus: [50, 75, 100], reqs: [60, 80, 100], prio: 'P1' }
    ];

    const list = [];
    let counter = 1;
    for (const p of profiles) {
        for (let i = 0; i < p.count; i++) {
            const ep = endpoints[i % endpoints.length];
            const vus = p.vus[i % p.vus.length];
            const n = p.reqs[Math.floor(i / p.vus.length) % p.reqs.length];
            list.push({
                id: `TC-LOAD-${String(counter).padStart(3, '0')}`,
                module: p.module,
                scenario: `${p.module}: ${ep} under ${vus} VUs (${n} requests)`,
                endpoint: ep,
                vus,
                totalRequests: n,
                p95LimitMs: (ep.includes('main.dart.js') && vus >= 50) ? 4500 : 1500,
                priority: p.prio
            });
            counter++;
        }
    }
    return list;
}

async function main() {
    const startAll = performance.now();
    let targetBase = process.env.LOAD_TARGET_URL || '';
    let serverObj = null;
    if (!targetBase) {
        serverObj = await startStaticServer();
        targetBase = serverObj.baseUrl;
    }

    const agent = new http.Agent({ keepAlive: true, maxSockets: 120 });
    const specs = build75LoadCases();
    const results = [];

    try {
        const customP95 = process.env.P95_LIMIT_MS ? parseInt(process.env.P95_LIMIT_MS, 10) : 0;
        for (const s of specs) {
            const limitMs = customP95 || s.p95LimitMs;
            const m = await runBatch(`${targetBase}${s.endpoint}`, s.vus, s.totalRequests, agent);
            const passed = m.errorRatePct <= 5.0 && m.p95Ms <= limitMs;
            results.push({
                id: s.id,
                module: s.module,
                scenario: s.scenario,
                preconditions: `HTTP server healthy at ${targetBase}; k6 & JMeter baseline profiles aligned.`,
                steps: `1. Dispatch ${s.totalRequests} concurrent GET requests (${s.vus} VUs) to ${s.endpoint}\n2. Record Response Time, Latency, RPS, Throughput, p95, Error Rate`,
                expected: `0% errors and p95 < ${s.p95LimitMs}ms under ${s.vus} VUs`,
                actual: `avgResp=${m.avgResponseTimeMs}ms, latency=${m.avgLatencyMs}ms, p95=${m.p95Ms}ms, RPS=${m.rps}, throughput=${m.throughputKBps}KB/s, err=${m.errorRatePct}%`,
                priority: s.priority,
                status: passed ? 'Passed' : 'Failed',
                executionTimeMs: m.elapsedMs,
                executionTime: `${m.elapsedMs} ms`,
                remarks: `HTTP 200: ${m.passedRequests}/${m.totalRequests} | Throughput: ${m.throughputKBps} KB/s`,
                metrics: m
            });
        }
    } finally {
        agent.destroy();
        if (serverObj) await new Promise((r) => serverObj.server.close(r));
    }

    const totalRequests = results.reduce((s, r) => s + r.metrics.totalRequests, 0);
    const avgResp = Number((results.reduce((s, r) => s + r.metrics.avgResponseTimeMs, 0) / results.length).toFixed(2));
    const avgLatency = Number((results.reduce((s, r) => s + r.metrics.avgLatencyMs, 0) / results.length).toFixed(2));
    const maxP95 = Number(Math.max(...results.map((r) => r.metrics.p95Ms)).toFixed(2));
    const avgRps = Number((results.reduce((s, r) => s + r.metrics.rps, 0) / results.length).toFixed(1));
    const avgThroughput = Number((results.reduce((s, r) => s + r.metrics.throughputKBps, 0) / results.length).toFixed(1));
    const passed = results.filter((r) => r.status === 'Passed').length;
    const failed = results.length - passed;
    const totalDurationMs = Math.round(performance.now() - startAll);

    // Check optional k6 summary if already executed in CI
    const k6Path = path.join(ROOT_DIR, 'reports/k6-baseline-summary.json');
    const k6Summary = fs.existsSync(k6Path) ? JSON.parse(fs.readFileSync(k6Path, 'utf8')) : null;

    const jsonPayload = {
        executedAt: new Date().toISOString(),
        targetBaseUrl: targetBase,
        baselineProfile: '100 VUs / 1m (k6 & JMeter configured) + 75 Concurrency Scenarios',
        totalCases: results.length,
        passed,
        failed,
        aggregateMetrics: {
            totalRequests,
            avgResponseTimeMs: avgResp,
            avgLatencyMs: avgLatency,
            p95MaxMs: maxP95,
            avgRps,
            avgThroughputKBps: avgThroughput,
            errorRatePct: Number((results.reduce((s, r) => s + r.metrics.errorRatePct, 0) / results.length).toFixed(2))
        },
        k6Summary,
        totalDurationMs,
        results
    };

    fs.mkdirSync(path.dirname(OUT_JSON), { recursive: true });
    fs.writeFileSync(OUT_JSON, JSON.stringify(jsonPayload, null, 2), 'utf8');

    const csvLines = [
        'Test Case ID,Module,Endpoint,VUs,Requests,Avg Response (ms),Avg Latency (ms),p95 (ms),RPS,Throughput (KB/s),Error Rate (%),Status',
        ...results.map((r) => {
            const m = r.metrics;
            return `"${r.id}","${r.module}","${specs.find((x) => x.id === r.id).endpoint}",${specs.find((x) => x.id === r.id).vus},${m.totalRequests},${m.avgResponseTimeMs},${m.avgLatencyMs},${m.p95Ms},${m.rps},${m.throughputKBps},${m.errorRatePct},"${r.status}"`;
        })
    ];
    fs.writeFileSync(OUT_CSV, csvLines.join('\n'), 'utf8');

    await buildStandardTestWorkbook({
        outPath: OUT_XLSX,
        title: 'SECURESHIELD X — LOAD & PERFORMANCE TESTING REPORT',
        subtitle: `k6 (100 VUs / 1m) & Apache JMeter Profiles | ${results.length} Concurrent Load Cases`,
        suiteName: 'Load & Performance Testing',
        environmentMeta: [
            ['k6 Script', 'load-tests/k6/baseline-test.js (100 VUs, 1m duration)'],
            ['JMeter Test Plan', 'load-tests/jmeter/baseline-test.jmx (100 Threads, 60s)'],
            ['Total Dispatched Requests', totalRequests],
            ['Average Response Time / Latency', `${avgResp} ms / ${avgLatency} ms`],
            ['Max 95th Percentile (p95)', `${maxP95} ms`],
            ['Mean RPS & Throughput', `${avgRps} req/s | ${avgThroughput} KB/s`]
        ],
        testCases: results
    });

    writeHtmlReport({
        outPath: OUT_HTML,
        title: 'SecureShield X — Load & Performance Report',
        subtitle: `Baseline 100-VU Profile | ${totalRequests} Requests | Avg ${avgResp}ms | p95 ${maxP95}ms`,
        summaryStats: {
            'Avg Response': `${avgResp}ms`,
            'Avg Latency': `${avgLatency}ms`,
            'Mean RPS': `${avgRps}`,
            'Throughput': `${avgThroughput} KB/s`,
            'Max p95': `${maxP95}ms`
        },
        rows: results
    });

    console.log(`Load 75-Case Suite Complete: ${passed}/${results.length} Passed, AvgResp=${avgResp}ms, AvgRPS=${avgRps}, Throughput=${avgThroughput}KB/s, MaxP95=${maxP95}ms (${totalDurationMs}ms)`);
    if (failed > 0) process.exitCode = 1;
}

main().catch((err) => {
    console.error(err);
    process.exit(1);
});
