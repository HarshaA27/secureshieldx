# Security & DevSecOps Testing Framework (`security-tests/`)

Automated polyglot security assessment, SAST, non-destructive DAST, secret scanning, and dependency auditing for **SecureShield X**.

## Contents
- `tests/security-75-suite.js`: Runs **75 Security Test Cases (`TC-SEC-001`..`075`)** across Authentication, Authorization, JWT, RBAC, IDOR, SQLi/NoSQLi/SSRF/XXE/SSTI/CMDi/Path Traversal, Secrets, Cryptography, Security Headers, CORS, CSP, Rate Limiting, and Dependencies.
- `tests/security-tests.js`: Extended 320-case security contract suite.
- `package.json`: Scripts to run suites and generate reports.

## Running Locally
```bash
node security-tests/tests/security-75-suite.js
```
Outputs:
- `reports/security-report.xlsx` (4 ExcelJS sheets: `Detailed Test Cases`, `Execution Summary`, `Charts`, `Statistics`)
- `reports/security-report.html`
- `Vulnerability Test Results/dast-results.json`
