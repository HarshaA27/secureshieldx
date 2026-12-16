# Consolidated QA, Performance & Security Reports (`reports/`)

Centralized output folder containing all generated ExcelJS workbooks (each with 4 sheets: `Detailed Test Cases`, `Execution Summary`, `Charts`, `Statistics`), interactive HTML dashboards, CSV/JSON metrics, and execution logs.

## Generated Artifacts
- `appium-report.xlsx` & `appium-report.html` — 75 Appium mobile E2E test cases across 20 functional domains
- `selenium-report.xlsx` & `selenium-report.html` — 75+ Selenium cross-browser UI test cases (Chrome, Edge, Firefox)
- `load-testing-report.xlsx`, `.html`, `.json`, `.csv` — 75 load scenarios + k6/JMeter 100-VU baseline telemetry
- `security-report.xlsx` & `security-report.html` — 75 AppSec, SAST & non-destructive DAST checks
- `endpoint-inventory.xlsx` — Auto-discovered routes, REST integrations & IPC endpoints
- `dependency-report.xlsx` — Multi-ecosystem package & CVE audit (`pub.dev` & `npm`)
- `executive-summary.xlsx` & `executive-summary.html` — Master 300-case consolidated quality report (`75 + 75 + 75 + 75`)

## Regenerate Locally
```bash
node scripts/generate-all-reports.js --fresh
```
