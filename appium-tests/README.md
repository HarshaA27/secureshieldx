# Appium Mobile Automation Framework (`appium-tests/`)

Enterprise-grade **WebdriverIO + Appium** mobile automation framework for **SecureShield X** supporting **Android (UiAutomator2)** and **iOS (XCUITest)** with Page Object Model (POM), explicit waits, retry logic, logging, screenshots, HTML reports, and ExcelJS workbooks.

## Folder Structure

```text
appium-tests/
├── pages/
│   ├── BasePage.js              # Common mobile gestures, waits, swipe & screenshots
│   ├── LoginPage.js             # Auth, Sign Up, OTP, Biometrics, Forgot Password POM
│   ├── DashboardPage.js         # Shield Home, Scans, Navigation & Notifications POM
│   └── ProfileSettingsPage.js   # Profile, Guest vs Verified account & Settings POM
├── utils/
│   ├── driverHelper.js          # Android UiAutomator2 & iOS XCUITest capability factory
│   ├── logger.js                # Writes logs to console + reports/logs/appium.log
│   ├── retryHelper.js           # Retry wrapper for flaky mobile actions
│   └── screenshotHelper.js      # Captures failure/milestone PNG screenshots
├── tests/
│   ├── app-e2e-suite-75.js      # 75-Case Mobile E2E & Contract Suite (20 Modules)
│   ├── app-e2e-tests.js         # Live WebdriverIO Appium E2E spec (Emulator/Device)
│   └── mobile-contract-tests.js # Legacy 320-case mobile contract matrix
├── wdio.conf.js                 # WebdriverIO runner config with screenshot hook
├── generate_appium_report.js    # Legacy Excel report script
└── package.json
```

## Running Locally

### 1. Run 75-Case Mobile E2E Suite & Generate Reports
```bash
node appium-tests/tests/app-e2e-suite-75.js
```
Outputs:
- `reports/appium-report.xlsx` (4 sheets: `Detailed Test Cases`, `Execution Summary`, `Charts`, `Statistics`)
- `reports/appium-report.html`
- `reports/logs/appium.log`

### 2. Run on Live Android Emulator / iOS Simulator
1. Build release APK: `flutter build apk --release`
2. Start Appium server: `npx appium`
3. Boot Android Emulator (`adb devices`) or iOS Simulator (macOS)
4. Run WebdriverIO suite:
   ```bash
   cd appium-tests
   npm install
   PLATFORM=android npm run test:wdio
   ```
   For iOS: `PLATFORM=ios npm run test:wdio`

## Environment Variables
| Variable | Default | Description |
|---|---|---|
| `PLATFORM` | `android` | Target mobile OS (`android` or `ios`) |
| `DEVICE_NAME` | `Android Emulator` | ADB device or emulator name |
| `ANDROID_VERSION` | `14.0` | Android OS version |
| `APK_PATH` | `../build/app/outputs/flutter-apk/app-release.apk` | Path to APK |
| `IOS_DEVICE_NAME` | `iPhone 15` | iOS Simulator name |
| `APPIUM_HOST` | `127.0.0.1` | Appium server host |
| `APPIUM_PORT` | `4723` | Appium server port |

## GitHub Actions Integration
Triggered automatically via `.github/workflows/appium.yml` on `push`, `pull_request`, and `workflow_dispatch`. Uploads HTML, Excel, JSON, and logs as workflow artifacts.

## Troubleshooting
- **Appium connection refused**: Confirm Appium server is running on port `4723` (`APPIUM_PORT`).
- **Emulator not detected**: Run `adb devices` and set `DEVICE_NAME` accurately.
- **Permission popups**: `appium:autoGrantPermissions` is enabled automatically in `utils/driverHelper.js`.
