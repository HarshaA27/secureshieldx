/**
 * SecureShield X - k6 Baseline Load Test
 * Profile: 100 Virtual Users, 1 Minute Duration
 * Measures: Response Time (http_req_duration), Latency (http_req_waiting),
 *           RPS (http_reqs rate), Throughput (data_received), Error Rate, 95th Percentile (p95).
 * Run: BASE_URL=http://127.0.0.1:8080 k6 run load-tests/k6/baseline-test.js
 */

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Trend, Rate } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL || 'http://127.0.0.1:8080';

const ttfbLatency = new Trend('custom_latency_ms', true);
const errorRate = new Rate('custom_error_rate');

export const options = {
    vus: parseInt(__ENV.K6_VUS || '100', 10),
    duration: __ENV.K6_DURATION || '1m',
    thresholds: {
        http_req_failed: ['rate<0.01'],
        http_req_duration: ['p(95)<1500'],
        custom_error_rate: ['rate<0.01']
    }
};

const TARGET_PATHS = [
    '/',
    '/index.html',
    '/manifest.json',
    '/flutter_bootstrap.js',
    '/favicon.png'
];

export default function () {
    const path = TARGET_PATHS[(__VU + __ITER) % TARGET_PATHS.length];
    const res = http.get(`${BASE_URL}${path}`, {
        tags: { endpoint: path }
    });

    ttfbLatency.add(res.timings.waiting);
    const ok = check(res, {
        'status is 200': (r) => r.status === 200,
        'body non-empty': (r) => r.body && r.body.length > 0,
        'response under 1500ms': (r) => r.timings.duration < 1500
    });
    errorRate.add(!ok);
    sleep(0.2);
}

export function handleSummary(data) {
    const dur = (data.metrics.http_req_duration && data.metrics.http_req_duration.values) || {};
    const wait = (data.metrics.http_req_waiting && data.metrics.http_req_waiting.values) || {};
    const reqs = (data.metrics.http_reqs && data.metrics.http_reqs.values) || {};
    const recv = (data.metrics.data_received && data.metrics.data_received.values) || {};
    const fail = (data.metrics.http_req_failed && data.metrics.http_req_failed.values) || {};

    const summary = {
        executedAt: new Date().toISOString(),
        vus: options.vus,
        duration: options.duration,
        totalRequests: reqs.count || 0,
        rps: Number((reqs.rate || 0).toFixed(2)),
        throughputBytesPerSec: Number((recv.rate || 0).toFixed(2)),
        avgResponseTimeMs: Number((dur.avg || 0).toFixed(2)),
        avgLatencyMs: Number((wait.avg || 0).toFixed(2)),
        p95ResponseTimeMs: Number((dur['p(95)'] || 0).toFixed(2)),
        errorRatePct: Number(((fail.rate || 0) * 100).toFixed(3))
    };

    const csv = [
        'Metric,Value,Unit',
        `Virtual Users,${summary.vus},VUs`,
        `Duration,${summary.duration},time`,
        `Total Requests,${summary.totalRequests},count`,
        `Requests Per Second (RPS),${summary.rps},req/s`,
        `Throughput,${(summary.throughputBytesPerSec / 1024).toFixed(2)},KB/s`,
        `Average Response Time,${summary.avgResponseTimeMs},ms`,
        `Average Latency (TTFB),${summary.avgLatencyMs},ms`,
        `95th Percentile (p95),${summary.p95ResponseTimeMs},ms`,
        `Error Rate,${summary.errorRatePct},%`
    ].join('\n');

    return {
        'reports/k6-baseline-summary.json': JSON.stringify(summary, null, 2),
        'reports/k6-baseline-summary.csv': csv
    };
}
