# Enterprise Automation & Security Scripts (`scripts/`)

Shared reporting engines, polyglot backend technology auto-detection, endpoint discovery, non-destructive DAST, and unified 300-case ExcelJS/HTML orchestration.

## Structure
```text
scripts/
├── reporting/
│   ├── excel-builder.js               # ExcelJS 4-sheet workbook engine
│   └── html-builder.js                # Interactive HTML5 dashboard generator
├── security/
│   ├── detect_stack.js                # Polyglot Stack + API Discovery + SAST
│   ├── detect_stack.sh                # CI bash stack & Semgrep selector
│   ├── dast_non_destructive.js        # Read-only GET/OPTIONS DAST probe
│   └── generate_security_reports.js   # Generates MD + ExcelJS security reports & --gate
└── generate-all-reports.js            # Runs & consolidates all 300 test cases
```

## Quick Commands
```bash
cd scripts && npm install
node scripts/generate-all-reports.js --fresh
node scripts/security/generate_security_reports.js --gate
```
