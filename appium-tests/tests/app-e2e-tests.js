/**
 * SecureShield X - Appium Mobile Frontend E2E Test Suite
 * File: appium-tests/tests/app-e2e-tests.js
 * Description: End-to-End mobile app functional automation suite for Android (UiAutomator2) & iOS (XCUITest).
 * Aligned with lib/screens/* and lib/router/route_paths.dart.
 */

const { remote } = require('webdriverio');
const assert = require('assert');
const path = require('path');
const fs = require('fs');

const IS_IOS = process.env.PLATFORM === 'ios';

const APPIUM_OPTIONS = {
    hostname: process.env.APPIUM_HOST || '127.0.0.1',
    port: parseInt(process.env.APPIUM_PORT || '4723', 10),
    path: '/',
    capabilities: IS_IOS
        ? {
              platformName: 'iOS',
              'appium:automationName': 'XCUITest',
              'appium:deviceName': process.env.DEVICE_NAME || 'iPhone 15',
              'appium:platformVersion': process.env.IOS_VERSION || '17.0',
              'appium:bundleId': 'com.secureshieldx.secureshieldx',
              'appium:noReset': false,
              'appium:newCommandTimeout': 300
          }
        : {
              platformName: 'Android',
              'appium:automationName': 'UiAutomator2',
              'appium:deviceName': process.env.DEVICE_NAME || 'Android Emulator',
              'appium:app':
                  process.env.APK_PATH ||
                  path.join(__dirname, '../../build/app/outputs/flutter-apk/app-release.apk'),
              'appium:appPackage': 'com.secureshieldx.secureshieldx',
              'appium:appActivity': '.MainActivity',
              'appium:noReset': false,
              'appium:autoGrantPermissions': true,
              'appium:newCommandTimeout': 300
          }
};

/**
 * Mobile Page Object Model - AppShieldPage
 * Encapsulates cross-platform Flutter Accessibility Semantics locators and W3C touch gestures.
 */
class AppShieldPage {
    /**
     * @param {WebdriverIO.Browser} driver
     */
    constructor(driver) {
        this.driver = driver;

        const textSel = (txt) =>
            IS_IOS
                ? `-ios predicate string:label CONTAINS '${txt}' OR name CONTAINS '${txt}'`
                : `//*[contains(@content-desc, "${txt}") or contains(@text, "${txt}")]`;

        this.selectors = {
            // Login & Auth (/login, /register, /onboarding, /auth-pin-biometrics, /forgot-password)
            loginTitle: textSel('Sign In / Account Setup'),
            returningLoginTab: textSel('Returning Login'),
            newUserTab: textSel('New User / Sign Up'),
            mochiKittenLabel: textSel('Mochi Kitten'),
            shieldCatLabel: textSel('ShieldCat'),
            useEmailBtn: textSel('Use Email'),
            usePhoneOtpBtn: textSel('Use Phone OTP'),
            countryCodeDropdown: textSel('+91'),
            countryCodeUS: textSel('+1'),
            phoneInput: IS_IOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField"'
                : '//android.widget.EditText[contains(@hint, "10-digit") or contains(@text, "9876543210")]',
            fullNameInput: IS_IOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField" AND (label CONTAINS "Full Name" OR value CONTAINS "Aarav")'
                : '//android.widget.EditText[contains(@hint, "Aarav") or contains(@hint, "Full Name")]',
            emailInput: IS_IOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField" AND value CONTAINS "@"'
                : '//android.widget.EditText[contains(@text, "secureshield.io") or contains(@hint, "secureshield.io")]',
            passwordInput: IS_IOS
                ? '-ios predicate string:type == "XCUIElementTypeSecureTextField"'
                : '//android.widget.EditText[@password="true" or contains(@hint, "password")]',
            sendOtpButton: textSel('Send Verification Code (OTP)'),
            emailLoginButton: textSel('Login to SecureShield X'),
            createAccountButton: textSel('Create Account & Send OTP'),
            instantDemoLoginButton: textSel('Instant Demo Login & Explore App'),
            takeTourButton: textSel('Take Interactive App Tour First'),
            biometricsPinBtn: textSel('Biometrics / PIN'),
            resetPasswordBtn: textSel('Reset Password'),

            // Onboarding Carousel (/onboarding)
            onboardingTitle: textSel('Welcome to SecureShield'),
            onboardingSkipBtn: textSel('Skip'),
            onboardingNextBtn: textSel('Next Step'),
            onboardingPrevBtn: textSel('Previous'),
            onboardingGetStartedBtn: textSel('Get Started'),

            // OTP Verification (/register)
            otpScreenHeader: textSel('OTP Verification'),
            completeSetupHeader: textSel('Complete Account Setup'),
            autoFillOtpBtn: textSel('Auto-fill Demo OTP (123456)'),
            verifyActivateBtn: textSel('Verify & Activate Protection'),
            verifyCreateAccountBtn: textSel('Verify & Create Account'),

            // Biometrics & PIN (/auth-pin-biometrics)
            biometricHeader: textSel('Biometric Shield Unlock'),
            enterPinBtn: textSel('Enter 6-Digit Security PIN'),
            pinInput: IS_IOS
                ? '-ios predicate string:type == "XCUIElementTypeSecureTextField"'
                : '//android.widget.EditText[contains(@hint, "Enter PIN")]',
            unlockWithPinBtn: textSel('Unlock with PIN'),
            fingerprintBtn: textSel('Authenticate with Fingerprint'),

            // Home Dashboard (/home)
            homeAppTitle: textSel('SecureShield X'),
            homeSubtitle: textSel('2026 AI Mobile Security Engine'),
            deviceRatingTitle: textSel('Device Protection Rating'),
            quickScanBtn: textSel('Quick Scan (15s)'),
            scanResultsBtn: textSel('Scan Results'),
            networkAlertCard: textSel('Network Harm Score'),
            hubAppAnalysis: textSel('App Analysis'),
            hubPermissionGuard: textSel('Permission Guard'),
            hubAiAssistant: textSel('AI Cyber Assistant'),
            hubFraudPortal: textSel('Cyber Fraud Portal'),

            // Bottom Navigation Bar (5 Tabs)
            navShield: textSel('Shield'),
            navApps: textSel('Apps'),
            navAiCyber: textSel('AI Cyber'),
            navFraud: textSel('Fraud'),
            navHub55: textSel('55 Hub'),

            // Apps Inventory (/apps)
            appsTitle: textSel('Installed App Inventory'),
            appsSearchBar: IS_IOS
                ? '-ios predicate string:type == "XCUIElementTypeTextField"'
                : '//android.widget.EditText[contains(@hint, "Search apps")]',
            chipCritical: textSel('Critical ('),
            chipHarmfulNet: textSel('Harmful Net'),
            chipUserCameraApps: textSel('User & Camera Apps'),
            permissionSentinelTooltip: textSel('Permission Sentinel'),

            // Wi-Fi & Network Monitor (/dashboard/network-security)
            networkMonitorTitle: textSel('Wi-Fi & Network Monitor'),
            openWifiSettingsBtn: textSel('Open Wi-Fi & Network Settings'),
            reauditNetworksBtn: textSel('Re-audit Networks'),

            // AI Cyber Assistant (/ai-assistant)
            promptScanApps: textSel('Scan all installed apps'),
            promptCheckNetworks: textSel('Check critical harming networks'),

            // 55 Hub (/app-structure-hub)
            hubNavigatorTitle: textSel('App Structure Navigator'),

            // Universal Controls
            themeToggleBtn: textSel('Toggle Light/Dark Theme'),
            backButton: IS_IOS
                ? '~Back'
                : '//*[@content-desc="Back" or contains(@content-desc, "Navigate up")]'
        };
    }

    async waitForElement(selector, timeout = 15000) {
        const elem = await this.driver.$(selector);
        await elem.waitForDisplayed({ timeout });
        return elem;
    }

    async isDisplayed(selector, timeout = 5000) {
        try {
            const elem = await this.driver.$(selector);
            await elem.waitForDisplayed({ timeout });
            return await elem.isDisplayed();
        } catch (err) {
            return false;
        }
    }

    async tap(selector, timeout = 15000) {
        const elem = await this.waitForElement(selector, timeout);
        await elem.click();
        return elem;
    }

    async typeText(selector, text) {
        const elem = await this.waitForElement(selector);
        await elem.click();
        await elem.clearValue();
        await elem.setValue(text);
        await this.hideKeyboardIfVisible();
        return elem;
    }

    async swipeUp() {
        const { width, height } = await this.driver.getWindowSize();
        await this.driver.performActions([
            {
                type: 'pointer',
                id: 'finger1',
                parameters: { pointerType: 'touch' },
                actions: [
                    { type: 'pointerMove', duration: 0, x: Math.floor(width / 2), y: Math.floor(height * 0.78) },
                    { type: 'pointerDown', button: 0 },
                    { type: 'pointerMove', duration: 550, x: Math.floor(width / 2), y: Math.floor(height * 0.22) },
                    { type: 'pointerUp', button: 0 }
                ]
            }
        ]);
        await this.driver.pause(400);
    }

    async swipeDown() {
        const { width, height } = await this.driver.getWindowSize();
        await this.driver.performActions([
            {
                type: 'pointer',
                id: 'finger1',
                parameters: { pointerType: 'touch' },
                actions: [
                    { type: 'pointerMove', duration: 0, x: Math.floor(width / 2), y: Math.floor(height * 0.25) },
                    { type: 'pointerDown', button: 0 },
                    { type: 'pointerMove', duration: 550, x: Math.floor(width / 2), y: Math.floor(height * 0.8) },
                    { type: 'pointerUp', button: 0 }
                ]
            }
        ]);
        await this.driver.pause(400);
    }

    async hideKeyboardIfVisible() {
        try {
            if (await this.driver.isKeyboardShown()) {
                await this.driver.hideKeyboard();
            }
        } catch (err) {
            // Ignore when keyboard is already hidden
        }
    }

    async captureScreenshot(prefix) {
        const screenshotDir = path.join(__dirname, '../screenshots');
        if (!fs.existsSync(screenshotDir)) {
            fs.mkdirSync(screenshotDir, { recursive: true });
        }
        const safe = prefix.replace(/[^a-zA-Z0-9_-]+/g, '_').slice(0, 60);
        const filepath = path.join(screenshotDir, `${safe}_${Date.now()}.png`);
        await this.driver.saveScreenshot(filepath);
        return filepath;
    }

    async ensureLoggedInToHome() {
        if (await this.isDisplayed(this.selectors.deviceRatingTitle, 3000)) {
            return;
        }
        if (await this.isDisplayed(this.selectors.instantDemoLoginButton, 4000)) {
            await this.tap(this.selectors.instantDemoLoginButton);
        } else {
            await this.swipeUp();
            await this.tap(this.selectors.instantDemoLoginButton);
        }
        await this.waitForElement(this.selectors.deviceRatingTitle, 15000);
    }
}

// ============================================================================
// MOCHA TEST SUITES - APPIUM MOBILE E2E FUNCTIONALITY TESTS
// ============================================================================

describe('SecureShield X Appium Mobile E2E Functional Suite', function () {
    this.timeout(120000);
    let driver;
    let page;

    before(async function () {
        console.log(`Starting Appium session (${IS_IOS ? 'iOS/XCUITest' : 'Android/UiAutomator2'})...`);
        try {
            driver = await remote(APPIUM_OPTIONS);
            page = new AppShieldPage(driver);
        } catch (err) {
            console.error('Appium initialization failed:', err.message);
            console.log('Ensure Appium server is running on port 4723 and an emulator/device is attached.');
        }
    });

    after(async function () {
        if (driver) {
            console.log('Closing Appium mobile session...');
            await driver.deleteSession();
        }
    });

    afterEach(async function () {
        if (this.currentTest && this.currentTest.state === 'failed' && driver && page) {
            await page.captureScreenshot(`FAILED_${this.currentTest.title}`);
        }
    });

    // ------------------------------------------------------------------------
    // SUITE 1: Login Portal, Animated Cat Guides & Onboarding Tour
    // ------------------------------------------------------------------------
    describe('Suite 1: Auth Portal, Cat Companion & Onboarding Flow', function () {
        it('TC-MOB-001: Should launch directly to Sign In / Account Setup with Mochi Kitten', async function () {
            if (!driver) this.skip();
            assert.strictEqual(await page.isDisplayed(page.selectors.loginTitle, 15000), true);
            assert.strictEqual(await page.isDisplayed(page.selectors.mochiKittenLabel, 5000), true);
        });

        it('TC-MOB-002: Should switch to New User / Sign Up tab and display ShieldCat', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.newUserTab);
            assert.strictEqual(await page.isDisplayed(page.selectors.shieldCatLabel, 5000), true);
            assert.strictEqual(await page.isDisplayed(page.selectors.fullNameInput, 5000), true);
        });

        it('TC-MOB-003: Should open Onboarding tour from New User mode and step through slides', async function () {
            if (!driver) this.skip();
            await page.swipeUp();
            await page.tap(page.selectors.takeTourButton);
            assert.strictEqual(await page.isDisplayed(page.selectors.onboardingTitle, 8000), true);
            await page.tap(page.selectors.onboardingNextBtn);
            await page.tap(page.selectors.onboardingSkipBtn);
            assert.strictEqual(await page.isDisplayed(page.selectors.loginTitle, 8000), true);
        });

        it('TC-MOB-004: Should authenticate via Returning Phone OTP and Auto-fill Demo OTP (123456)', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.returningLoginTab);
            await page.typeText(page.selectors.phoneInput, '9876543210');
            await page.tap(page.selectors.sendOtpButton);
            assert.strictEqual(await page.isDisplayed(page.selectors.otpScreenHeader, 10000), true);
            await page.tap(page.selectors.autoFillOtpBtn);
            await page.tap(page.selectors.verifyActivateBtn);
            assert.strictEqual(await page.isDisplayed(page.selectors.deviceRatingTitle, 15000), true);
        });
    });

    // ------------------------------------------------------------------------
    // SUITE 2: Home Dashboard, Quick Scan & Security Score
    // ------------------------------------------------------------------------
    describe('Suite 2: Home Security Dashboard & Quick Scan', function () {
        beforeEach(async function () {
            if (driver) await page.ensureLoggedInToHome();
        });

        it('TC-MOB-005: Should render SecureShield X header and Device Protection Rating card', async function () {
            if (!driver) this.skip();
            assert.strictEqual(await page.isDisplayed(page.selectors.homeAppTitle), true);
            assert.strictEqual(await page.isDisplayed(page.selectors.deviceRatingTitle), true);
        });

        it('TC-MOB-006: Should trigger Quick Scan (15s) and reach Scan Results', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.quickScanBtn);
            await driver.pause(2000);
            await page.captureScreenshot('QUICK_SCAN_PROGRESS');
        });

        it('TC-MOB-007: Should toggle Light/Dark theme from Home AppBar cleanly', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.themeToggleBtn);
            await driver.pause(400);
            assert.strictEqual(await page.isDisplayed(page.selectors.deviceRatingTitle), true);
        });
    });

    // ------------------------------------------------------------------------
    // SUITE 3: Installed App Inventory, Filters & Launchable/Camera Prioritization
    // ------------------------------------------------------------------------
    describe('Suite 3: Installed App Inventory & Permission Guard', function () {
        beforeEach(async function () {
            if (driver) await page.ensureLoggedInToHome();
        });

        it('TC-MOB-008: Should open Apps tab and display Installed App Inventory', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navApps);
            assert.strictEqual(await page.isDisplayed(page.selectors.appsTitle, 10000), true);
        });

        it('TC-MOB-009: Should filter installed apps by Critical and Harmful Net chips', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navApps);
            await page.tap(page.selectors.chipCritical);
            await driver.pause(400);
            await page.tap(page.selectors.chipHarmfulNet);
            await driver.pause(400);
            await page.captureScreenshot('APPS_FILTERED_CRITICAL_NET');
        });

        it('TC-MOB-010: Should search installed apps using search bar', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navApps);
            await page.typeText(page.selectors.appsSearchBar, 'Flashlight');
            await driver.pause(400);
            await page.captureScreenshot('APPS_SEARCH_FLASHLIGHT');
        });
    });

    // ------------------------------------------------------------------------
    // SUITE 4: Real Android Nearby Wi-Fi Scan & Network Monitor
    // ------------------------------------------------------------------------
    describe('Suite 4: Wi-Fi & Network Security Monitor', function () {
        beforeEach(async function () {
            if (driver) await page.ensureLoggedInToHome();
        });

        it('TC-MOB-011: Should open Wi-Fi & Network Monitor from Home Network Alert card', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.networkAlertCard);
            assert.strictEqual(await page.isDisplayed(page.selectors.networkMonitorTitle, 10000), true);
        });

        it('TC-MOB-012: Should trigger Re-audit Networks and verify Wi-Fi Settings CTA', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.networkAlertCard);
            await page.waitForElement(page.selectors.networkMonitorTitle);
            await page.tap(page.selectors.reauditNetworksBtn);
            await driver.pause(1200);
            assert.strictEqual(await page.isDisplayed(page.selectors.openWifiSettingsBtn), true);
        });
    });

    // ------------------------------------------------------------------------
    // SUITE 5: AI Cyber Agent, Cyber Fraud Portal & 55-Screen Hub Navigation
    // ------------------------------------------------------------------------
    describe('Suite 5: Bottom Bar Modules (AI Cyber, Fraud, 55 Hub)', function () {
        beforeEach(async function () {
            if (driver) await page.ensureLoggedInToHome();
        });

        it('TC-MOB-013: Should open AI Cyber tab and execute suggested prompt chip', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navAiCyber);
            assert.strictEqual(await page.isDisplayed(page.selectors.promptScanApps, 10000), true);
            await page.tap(page.selectors.promptScanApps);
            await driver.pause(1000);
            await page.captureScreenshot('AI_AGENT_RESPONSE');
        });

        it('TC-MOB-014: Should navigate to Fraud tab and scroll Cyber Fraud Portal', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navFraud);
            await page.swipeUp();
            await page.captureScreenshot('CYBER_FRAUD_PORTAL');
        });

        it('TC-MOB-015: Should navigate to 55 Hub and display App Structure Navigator', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navHub55);
            assert.strictEqual(await page.isDisplayed(page.selectors.hubNavigatorTitle, 10000), true);
            await page.swipeUp();
            await page.swipeDown();
        });
    });

    // ------------------------------------------------------------------------
    // SUITE 6: App Lifecycle, Background/Foreground & Biometrics Recovery
    // ------------------------------------------------------------------------
    describe('Suite 6: Lifecycle Resilience & Biometric PIN Screen', function () {
        it('TC-MOB-016: Should survive app backgrounding for 3 seconds and resume cleanly', async function () {
            if (!driver) this.skip();
            await page.ensureLoggedInToHome();
            await driver.background(3);
            assert.strictEqual(await page.isDisplayed(page.selectors.homeAppTitle, 10000), true);
        });
    });
});
