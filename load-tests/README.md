# Load & Performance Testing Suite (`load-tests/`)

Baseline & stress load testing framework for **SecureShield X** combining **k6**, **Apache JMeter**, and **Node.js Concurrent Runners** to measure Response Time, Latency, RPS, Throughput, Error Rate, and 95th Percentile (`p95`).

## Folder Structure

```text
load-tests/
├── k6/
│   └── baseline-test.js          # k6 baseline load script (100 VUs, 1m duration)
├── jmeter/
│   └── baseline-test.jmx         # Apache JMeter 5.6 test plan (100 Threads, 60s)
├── tests/
│   ├── load-75-suite.js          # 75-Case load runner exporting HTML, JSON, CSV & ExcelJS
│   └── load-tests.js             # Legacy 320-case load matrix
└── package.json
```

## Running Locally

### 1. Run 75-Case Concurrency Suite & Export All 4 Formats
```bash
node load-tests/tests/load-75-suite.js
```
Generated Reports:
- `reports/load-testing-report.xlsx` (4 sheets: `Detailed Test Cases`, `Execution Summary`, `Charts`, `Statistics`)
- `reports/load-testing-report.html`
- `reports/load-testing-report.json`
- `reports/load-testing-report.csv`

### 2. Run k6 Baseline Test (100 Virtual Users, 1 Minute)
```bash
BASE_URL=http://127.0.0.1:8080 k6 run load-tests/k6/baseline-test.js
```
Exports `reports/k6-baseline-summary.json` & `reports/k6-baseline-summary.csv`.

### 3. Run Apache JMeter Baseline Test (Non-GUI CLI)
```bash
jmeter -n -t load-tests/jmeter/baseline-test.jmx -JTARGET_HOST=127.0.0.1 -JTARGET_PORT=8080 -l reports/jmeter-baseline-results.csv
```

## GitHub Actions
Executed via `.github/workflows/load-testing.yml` on `push`, `pull_request`, and `workflow_dispatch`.
