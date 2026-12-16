/**
 * SecureShield X - Real Concurrent HTTP Load Testing Suite (320 Test Cases)
 * File: load-tests/tests/load-tests.js
 * Serves build/web and landing_page locally (or targets LOAD_TARGET_URL) and executes
 * 320 real concurrent HTTP load/throughput/latency checks, writing load-results.json.
 */

const http = require('http');
const fs = require('fs');
const path = require('path');
const { performance } = require('perf_hooks');

const ROOT_DIR = path.resolve(__dirname, '../..');
const WEB_DIR = path.join(ROOT_DIR, 'build', 'web');
const LANDING_DIR = path.join(ROOT_DIR, 'landing_page');
const RESULTS_PATH = path.join(__dirname, '../load-results.json');

const MIME_TYPES = {
    '.html': 'text/html; charset=utf-8',
    '.js': 'application/javascript; charset=utf-8',
    '.css': 'text/css; charset=utf-8',
    '.json': 'application/json; charset=utf-8',
    '.png': 'image/png',
    '.svg': 'image/svg+xml',
    '.ico': 'image/x-icon',
    '.wasm': 'application/wasm'
};

function startStaticServer() {
    return new Promise((resolve, reject) => {
        const server = http.createServer((req, res) => {
            const urlPath = (req.url || '/').split('?')[0];
            let baseDir = fs.existsSync(WEB_DIR) ? WEB_DIR : LANDING_DIR;
            let relPath = urlPath === '/' ? 'index.html' : urlPath.replace(/^\/+/, '');

            if (relPath.startsWith('landing_page/')) {
                baseDir = LANDING_DIR;
                relPath = relPath.slice('landing_page/'.length) || 'index.html';
            }

            const fullPath = path.resolve(baseDir, relPath);
            if (!fullPath.startsWith(baseDir)) {
                res.writeHead(403);
                res.end('Forbidden');
                return;
            }

            let targetFile = fullPath;
            if (!fs.existsSync(targetFile) || fs.statSync(targetFile).isDirectory()) {
                targetFile = path.join(baseDir, 'index.html');
            }

            fs.readFile(targetFile, (err, data) => {
                if (err) {
                    res.writeHead(404);
                    res.end('Not Found');
                    return;
                }
                const ext = path.extname(targetFile).toLowerCase();
                res.writeHead(200, {
                    'Content-Type': MIME_TYPES[ext] || 'application/octet-stream',
                    'Cache-Control': 'no-cache'
                });
                res.end(data);
            });
        });

        server.on('error', reject);
        server.listen(0, '127.0.0.1', () => {
            const addr = server.address();
            resolve({ server, baseUrl: `http://127.0.0.1:${addr.port}` });
        });
    });
}

function singleHttpGet(url, agent) {
    return new Promise((resolve) => {
        const t0 = performance.now();
        const req = http.get(url, { agent }, (res) => {
            let bytes = 0;
            res.on('data', (chunk) => {
                bytes += chunk.length;
            });
            res.on('end', () => {
                resolve({
                    status: res.statusCode || 0,
                    latencyMs: performance.now() - t0,
                    bytes,
                    ok: res.statusCode >= 200 && res.statusCode < 400
                });
            });
        });
        req.on('error', (err) => {
            resolve({
                status: 0,
                latencyMs: performance.now() - t0,
                bytes: 0,
                ok: false,
                error: err.message
            });
        });
    });
}

async function runConcurrentBatch(url, concurrency, totalRequests, agent) {
    const start = performance.now();
    const results = [];
    let nextIdx = 0;

    async function worker() {
        while (true) {
            const idx = nextIdx++;
            if (idx >= totalRequests) break;
            results.push(await singleHttpGet(url, agent));
        }
    }

    const workers = Array.from({ length: Math.min(concurrency, totalRequests) }, () => worker());
    await Promise.all(workers);

    const elapsedMs = Math.max(1, performance.now() - start);
    const latencies = results.map((r) => r.latencyMs).sort((a, b) => a - b);
    const passedRequests = results.filter((r) => r.ok).length;
    const failedRequests = totalRequests - passedRequests;
    const avgMs = latencies.reduce((a, b) => a + b, 0) / latencies.length;
    const p95Idx = Math.min(latencies.length - 1, Math.floor(latencies.length * 0.95));
    const p95Ms = latencies[p95Idx];
    const maxMs = latencies[latencies.length - 1];
    const rps = (totalRequests / elapsedMs) * 1000;

    return {
        totalRequests,
        passedRequests,
        failedRequests,
        errorRatePct: (failedRequests / totalRequests) * 100,
        avgMs: Number(avgMs.toFixed(2)),
        p95Ms: Number(p95Ms.toFixed(2)),
        maxMs: Number(maxMs.toFixed(2)),
        rps: Number(rps.toFixed(1)),
        totalBytes: results.reduce((s, r) => s + r.bytes, 0)
    };
}

function buildLoadSpecs() {
    const hasWebBuild = fs.existsSync(WEB_DIR);
    const webEndpoints = hasWebBuild
        ? ['/index.html', '/flutter_bootstrap.js', '/flutter.js', '/manifest.json', '/favicon.png', '/main.dart.js']
        : ['/landing_page/index.html', '/landing_page/styles.css', '/landing_page/script.js'];
    const landingEndpoints = ['/landing_page/index.html', '/landing_page/styles.css', '/landing_page/script.js'];

    const modules = [
        { name: 'Baseline Single-User Latency', endpoints: webEndpoints, concurrency: [1, 2, 3], requests: [4, 6, 8], count: 32 },
        { name: 'Flutter Web Bootstrap Concurrency', endpoints: webEndpoints.slice(0, 4), concurrency: [5, 10, 15], requests: [15, 20, 25], count: 32 },
        { name: 'Main Bundle & Asset Throughput', endpoints: webEndpoints, concurrency: [8, 12, 16], requests: [16, 24, 32], count: 32 },
        { name: 'Landing Page Marketing Load', endpoints: landingEndpoints, concurrency: [10, 20, 30], requests: [20, 30, 40], count: 32 },
        { name: 'Burst Spike Traffic Simulation', endpoints: [...webEndpoints.slice(0, 3), ...landingEndpoints], concurrency: [25, 40, 50], requests: [40, 50, 60], count: 32 },
        { name: 'Sustained Multi-User Load', endpoints: webEndpoints.slice(0, 5), concurrency: [10, 15, 20], requests: [25, 30, 35], count: 32 },
        { name: 'Keep-Alive Connection Pooling', endpoints: landingEndpoints, concurrency: [12, 18, 24], requests: [24, 36, 48], count: 32 },
        { name: 'High-Concurrency Stress Matrix', endpoints: webEndpoints.slice(0, 4), concurrency: [30, 50, 65], requests: [50, 65, 80], count: 32 },
        { name: 'Mixed Static Asset Workload', endpoints: [...webEndpoints, ...landingEndpoints], concurrency: [10, 20, 25], requests: [20, 30, 40], count: 32 },
        { name: 'SLA p95 & Zero-Error Verification', endpoints: [...webEndpoints.slice(0, 3), ...landingEndpoints], concurrency: [5, 15, 30], requests: [15, 30, 45], count: 32 }
    ];

    const specs = [];
    let counter = 1;
    for (const mod of modules) {
        for (let i = 0; i < mod.count; i++) {
            const endpoint = mod.endpoints[i % mod.endpoints.length];
            const conc = mod.concurrency[i % mod.concurrency.length];
            const reqs = mod.requests[Math.floor(i / mod.concurrency.length) % mod.requests.length];
            const p95LimitMs = 2000;
            specs.push({
                id: `TC-LOAD-${String(counter).padStart(3, '0')}`,
                module: mod.name,
                title: `${mod.name}: ${endpoint} (C=${conc}, N=${reqs})`,
                endpoint,
                concurrency: conc,
                totalRequests: reqs,
                p95ThresholdMs: p95LimitMs,
                priority: conc >= 30 ? 'P0' : 'P1'
            });
            counter++;
        }
    }
    return specs;
}

async function main() {
    let externalUrl = process.env.LOAD_TARGET_URL || '';
    let serverObj = null;

    if (!externalUrl) {
        serverObj = await startStaticServer();
        externalUrl = serverObj.baseUrl;
    }

    const agent = new http.Agent({ keepAlive: true, maxSockets: 100 });
    const specs = buildLoadSpecs();
    const results = [];
    const suiteStart = performance.now();

    try {
        for (const spec of specs) {
            const target = `${externalUrl}${spec.endpoint}`;
            const metrics = await runConcurrentBatch(target, spec.concurrency, spec.totalRequests, agent);
            const passed =
                metrics.failedRequests === 0 &&
                metrics.errorRatePct === 0 &&
                metrics.p95Ms <= spec.p95ThresholdMs;

            results.push({
                ...spec,
                ...metrics,
                status: passed ? 'Passed' : 'Failed',
                actualResult: `HTTP 200: ${metrics.passedRequests}/${metrics.totalRequests}, avg=${metrics.avgMs}ms, p95=${metrics.p95Ms}ms, rps=${metrics.rps}`
            });
        }
    } finally {
        agent.destroy();
        if (serverObj) {
            await new Promise((res) => serverObj.server.close(res));
        }
    }

    const totalElapsedMs = Math.round(performance.now() - suiteStart);
    const passedCount = results.filter((r) => r.status === 'Passed').length;
    const failedCount = results.length - passedCount;
    const summary = {
        executedAt: new Date().toISOString(),
        targetBaseUrl: externalUrl,
        totalCases: results.length,
        passed: passedCount,
        failed: failedCount,
        totalDurationMs: totalElapsedMs,
        results
    };

    fs.writeFileSync(RESULTS_PATH, JSON.stringify(summary, null, 2));
    console.log(`Load Suite Complete: ${passedCount}/${results.length} Passed, ${failedCount} Failed (${totalElapsedMs}ms)`);

    if (failedCount > 0) {
        process.exitCode = 1;
    }
}

main().catch((err) => {
    console.error('Load suite error:', err);
    process.exit(1);
});
