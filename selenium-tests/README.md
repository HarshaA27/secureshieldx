# Selenium Web Automation Framework (`selenium-tests/`)

Enterprise-grade **Selenium WebDriver 4** automation framework for the **SecureShield X Flutter Web** frontend featuring:
- **Page Object Model (POM)**: `pages/BasePage.js`, `pages/LoginPage.js`, `pages/HomeShellPage.js`
- **Cross-Browser Support**: Google Chrome, Microsoft Edge, Mozilla Firefox (`utils/driverFactory.js`)
- **Explicit Waits**: `utils/waitHelper.js` (zero brittle sleep hacks)
- **Parallel Execution**: Multi-browser worker runner (`utils/parallelRunner.js`)
- **Screenshots & Logging**: Auto-captures PNGs on failure (`screenshots/`) and logs to `reports/logs/selenium.log`
- **Reports**: Exports `reports/selenium-report.xlsx` (4 ExcelJS sheets), `reports/selenium-report.html`, and `selenium-tests/login_test_cases_summary_300.xlsx`

## Folder Structure

```text
selenium-tests/
├── pages/
│   ├── BasePage.js              # Flutter Web semantics, explicit waits & POM base
│   ├── LoginPage.js             # Auth, Email/Phone OTP, Guest, New User POM
│   └── HomeShellPage.js         # Dashboard, Responsive Sidebar & Overflow checks
├── utils/
│   ├── driverFactory.js         # Chrome, Edge, Firefox WebDriver factory
│   ├── waitHelper.js            # Explicit wait utilities
│   ├── parallelRunner.js        # Parallel cross-browser runner
│   ├── screenshotHelper.js      # Failure screenshot capture
│   └── logger.js                # Writes to console + reports/logs/selenium.log
├── tests/
│   ├── login-tests.js           # Full 320-case Mocha WebDriver E2E login/auth spec
│   ├── selenium-75-suite.js     # 75-case POM & cross-browser suite + reports
│   └── web-matrix-300.js        # 320-case web contract verifier
├── generate_test_report.js      # Excel OOXML generator for 320 cases
└── package.json
```

## Running Locally

### 1. Install Dependencies & Build Flutter Web
```bash
flutter build web --release
cd selenium-tests
npm install
```

### 2. Run 75-Case POM Verification & Generate Excel/HTML Reports
```bash
node selenium-tests/tests/selenium-75-suite.js
```

### 3. Run Live Browser E2E Suite
```bash
BROWSER=chrome HEADLESS=true npm test
# Cross-browser Edge / Firefox:
BROWSER=MicrosoftEdge HEADLESS=true npm test
BROWSER=firefox HEADLESS=true npm test
# Parallel across Chrome, Edge & Firefox:
BROWSERS=chrome,MicrosoftEdge,firefox npm run test:parallel
```

## Environment Variables
| Variable | Default | Description |
|---|---|---|
| `BASE_URL` | auto-served `build/web` | Target Web App URL |
| `BROWSER` | `chrome` | `chrome`, `MicrosoftEdge`, or `firefox` |
| `HEADLESS` | `true` | Set `false` to watch live browser UI |
| `BROWSERS` | `chrome,MicrosoftEdge,firefox` | Comma-separated browsers for parallel runner |

## GitHub Actions
Runs automatically in `.github/workflows/selenium.yml` on `push`, `pull_request`, and `workflow_dispatch`.
