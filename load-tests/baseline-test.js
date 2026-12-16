/**
 * SecureShield X - k6 Baseline Load Test
 * Path: load-tests/baseline-test.js
 * Profile: 100 Virtual Users, 60 Seconds Duration
 * Metrics Collected:
 *   RPS, Average response time, Minimum response, Maximum response,
 *   p95 latency, Throughput, Error rate.
 * Fail Gates:
 *   Error rate > 5% (http_req_failed rate < 0.05)
 *   p95 latency > P95_LIMIT_MS (default 1500ms)
 */

import http from 'k6/http';
import { check, sleep } from 'k6';
import { Trend, Rate } from 'k6/metrics';

const BASE_URL = __ENV.BASE_URL || 'http://127.0.0.1:8080';
const P95_LIMIT_MS = parseInt(__ENV.P95_LIMIT_MS || '1500', 10);

const ttfbTrend = new Trend('latency_ms', true);
const errorRate = new Rate('custom_error_rate');

export const options = {
    vus: parseInt(__ENV.K6_VUS || '100', 10),
    duration: __ENV.K6_DURATION || '60s',
    thresholds: {
        http_req_failed: ['rate<=0.05'],
        custom_error_rate: ['rate<=0.05'],
        http_req_duration: [`p(95)<=${P95_LIMIT_MS}`]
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
    const res = http.get(`${BASE_URL}${path}`, { tags: { endpoint: path } });

    ttfbTrend.add(res.timings.waiting);
    const ok = check(res, {
        'HTTP status is 200': (r) => r.status === 200,
        'Non-empty response body': (r) => Boolean(r.body && r.body.length > 0),
        [`Latency within ${P95_LIMIT_MS}ms`]: (r) => r.timings.duration <= P95_LIMIT_MS
    });
    errorRate.add(!ok);
    sleep(0.15);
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
        avgResponseTimeMs: Number((dur.avg || 0).toFixed(2)),
        minResponseTimeMs: Number((dur.min || 0).toFixed(2)),
        maxResponseTimeMs: Number((dur.max || 0).toFixed(2)),
        avgLatencyMs: Number((wait.avg || 0).toFixed(2)),
        p95LatencyMs: Number((dur['p(95)'] || 0).toFixed(2)),
        throughputBytesPerSec: Number((recv.rate || 0).toFixed(2)),
        throughputKBps: Number(((recv.rate || 0) / 1024).toFixed(2)),
        errorRatePct: Number(((fail.rate || 0) * 100).toFixed(3))
    };

    const csv = [
        'Metric,Value,Unit',
        `Virtual Users,${summary.vus},VUs`,
        `Duration,${summary.duration},time`,
        `Total Requests,${summary.totalRequests},count`,
        `RPS,${summary.rps},req/s`,
        `Average Response Time,${summary.avgResponseTimeMs},ms`,
        `Minimum Response,${summary.minResponseTimeMs},ms`,
        `Maximum Response,${summary.maxResponseTimeMs},ms`,
        `Average Latency (TTFB),${summary.avgLatencyMs},ms`,
        `p95 Latency,${summary.p95LatencyMs},ms`,
        `Throughput,${summary.throughputKBps},KB/s`,
        `Error Rate,${summary.errorRatePct},%`
    ].join('\n');

    return {
        'reports/k6-baseline-summary.json': JSON.stringify(summary, null, 2),
        'reports/k6-baseline-summary.csv': csv
    };
}
