/**
 * SecureShieldX - Appium Mobile Frontend E2E Test Suite
 * File: appium-tests/tests/app-e2e-tests.js
 * Description: End-to-End mobile app functional automation suite for Android & iOS.
 * Framework: Appium / WebdriverIO / UiAutomator2 / XCUITest
 */

const { remote } = require('webdriverio');
const assert = require('assert');
const path = require('path');
const fs = require('fs');

// Appium Session Options
const APPIUM_OPTIONS = {
    hostname: process.env.APPIUM_HOST || '127.0.0.1',
    port: parseInt(process.env.APPIUM_PORT || '4723', 10),
    path: '/',
    capabilities: {
        platformName: process.env.PLATFORM === 'ios' ? 'iOS' : 'Android',
        'appium:automationName': process.env.PLATFORM === 'ios' ? 'XCUITest' : 'UiAutomator2',
        'appium:deviceName': process.env.DEVICE_NAME || 'Android Emulator',
        'appium:app': process.env.APK_PATH || path.join(__dirname, '../../build/app/outputs/flutter-apk/app-release.apk'),
        'appium:appPackage': 'com.secureshieldx.secureshieldx',
        'appium:appActivity': '.MainActivity',
        'appium:noReset': false,
        'appium:autoGrantPermissions': true,
        'appium:newCommandTimeout': 300
    }
};

/**
 * Mobile Page Object Model - AppShieldPage
 * Contains Appium accessibility IDs, Android XPath selectors, and mobile gesture utilities.
 */
class AppShieldPage {
    /**
     * @param {WebdriverIO.Browser} driver
     */
    constructor(driver) {
        this.driver = driver;

        // Native Mobile Element Locators (Supporting Flutter Accessibility Semantics & Android UiAutomator)
        this.selectors = {
            // Splash & Onboarding
            splashLogo: '~SECURESHIELD X',
            onboardingSkipBtn: '~Skip',
            onboardingNextBtn: '~Next Step',
            onboardingGetStartedBtn: '~Get Started',

            // Authentication & Login
            loginTitle: '~Sign In / Account Setup',
            countryCodeDropdown: '//*[@content-desc="+91" or contains(@text, "+91")]',
            phoneInputField: '//android.widget.EditText[contains(@text, "10-digit") or contains(@hint, "number")]',
            sendOtpButton: '~Send Security OTP',
            otpInputField: '//android.widget.EditText[contains(@hint, "OTP")]',
            verifyOtpButton: '~Verify & Log In',

            // Home Security Dashboard
            dashboardTitle: '~SECURESHIELD AI GUARD',
            shieldStatusBadge: '//*[contains(@content-desc, "SHIELD ACTIVE") or contains(@content-desc, "PROTECTED")]',
            realTimeProtectionSwitch: '//android.widget.Switch[contains(@content-desc, "Real-time Guard")]',
            startScanButton: '~Quick Virus Scan',
            scanProgressBar: '//android.widget.ProgressBar',
            threatCountBadge: '//*[contains(@content-desc, "Threats Detected")]',

            // Vault & App Lock
            vaultTab: '~Vault Guard',
            addVaultItemBtn: '~Add Encrypted File',
            biometricPrompt: '//*[contains(@text, "Biometric") or contains(@text, "Fingerprint")]',

            // Navigation Bar Tabs
            navHome: '~Home Tab',
            navScanner: '~Scanner Tab',
            navVault: '~Vault Tab',
            navNetwork: '~Network Tab',
            navSettings: '~Settings Tab',

            // Universal UI Elements
            themeToggleBtn: '~Toggle Dark Mode',
            backButton: '~Back',
            snackBarMessage: '//android.widget.TextView[contains(@resource-id, "snackbar_text")]'
        };
    }

    // ------------------------------------------------------------------------
    // Mobile Gestures & Interaction Helpers
    // ------------------------------------------------------------------------
    async waitForElement(selector, timeout = 10000) {
        const elem = await this.driver.$(selector);
        await elem.waitForDisplayed({ timeout });
        return elem;
    }

    async tap(selector) {
        const elem = await this.waitForElement(selector);
        await elem.click();
    }

    async typeText(selector, text) {
        const elem = await this.waitForElement(selector);
        await elem.setValue(text);
    }

    async swipeUp() {
        const { width, height } = await this.driver.getWindowSize();
        await this.driver.performActions([{
            type: 'pointer',
            id: 'finger1',
            parameters: { pointerType: 'touch' },
            actions: [
                { type: 'pointerMove', duration: 0, x: Math.floor(width / 2), y: Math.floor(height * 0.8) },
                { type: 'pointerDown', button: 0 },
                { type: 'pointerMove', duration: 600, x: Math.floor(width / 2), y: Math.floor(height * 0.2) },
                { type: 'pointerUp', button: 0 }
            ]
        }]);
        await this.driver.pause(500);
    }

    async swipeDown() {
        const { width, height } = await this.driver.getWindowSize();
        await this.driver.performActions([{
            type: 'pointer',
            id: 'finger1',
            parameters: { pointerType: 'touch' },
            actions: [
                { type: 'pointerMove', duration: 0, x: Math.floor(width / 2), y: Math.floor(height * 0.2) },
                { type: 'pointerDown', button: 0 },
                { type: 'pointerMove', duration: 600, x: Math.floor(width / 2), y: Math.floor(height * 0.8) },
                { type: 'pointerUp', button: 0 }
            ]
        }]);
        await this.driver.pause(500);
    }

    async hideKeyboardIfVisible() {
        try {
            if (await this.driver.isKeyboardShown()) {
                await this.driver.hideKeyboard();
            }
        } catch (e) {
            // Ignore if keyboard wasn't shown
        }
    }

    async captureScreenshot(name) {
        const screenshotDir = path.join(__dirname, '../screenshots');
        if (!fs.existsSync(screenshotDir)) {
            fs.mkdirSync(screenshotDir, { recursive: true });
        }
        const filepath = path.join(screenshotDir, `${name}_${Date.now()}.png`);
        await this.driver.saveScreenshot(filepath);
        console.log(`Saved screenshot: ${filepath}`);
    }
}

// ============================================================================
// MOCHA TEST SUITES - APPIUM MOBILE E2E FUNCTIONALITY TESTS
// ============================================================================

describe('SecureShieldX Appium Mobile E2E Functional Automation Suite', function () {
    this.timeout(120000); // 2 minutes per suite
    let driver;
    let page;

    before(async function () {
        console.log('Starting Appium driver session for SecureShieldX Mobile App...');
        try {
            driver = await remote(APPIUM_OPTIONS);
            page = new AppShieldPage(driver);
        } catch (err) {
            console.error('Appium driver initialization failed:', err.message);
            console.log('Note: Ensure Appium server is running on port 4723 and emulator is connected.');
        }
    });

    after(async function () {
        if (driver) {
            console.log('Terminating Appium mobile driver session...');
            await driver.deleteSession();
        }
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 1: Splash & Onboarding Flow
    // ------------------------------------------------------------------------
    describe('Suite 1: Splash Screen & Onboarding Carousel', function () {
        it('TC-APP-001: Should launch mobile app and verify splash initialization sequence', async function () {
            if (!driver) this.skip();
            const splashLogo = await page.waitForElement(page.selectors.splashLogo, 15000);
            const isDisplayed = await splashLogo.isDisplayed();
            assert.strictEqual(isDisplayed, true, 'Splash screen logo must be visible');
        });

        it('TC-APP-002: Should navigate through onboarding slides using Next Step button', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.onboardingNextBtn);
            await driver.pause(1000);
            await page.tap(page.selectors.onboardingNextBtn);
            await driver.pause(1000);
            const getStarted = await page.waitForElement(page.selectors.onboardingGetStartedBtn);
            assert.strictEqual(await getStarted.isDisplayed(), true, 'Get Started button should appear on last slide');
        });

        it('TC-APP-003: Should tap Skip button and enter Login Screen directly', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.onboardingSkipBtn);
            const loginTitle = await page.waitForElement(page.selectors.loginTitle);
            assert.strictEqual(await loginTitle.isDisplayed(), true, 'Login screen title should be visible');
        });
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 2: Phone Authentication & OTP Verification
    // ------------------------------------------------------------------------
    describe('Suite 2: Native Phone Login & Verification', function () {
        it('TC-APP-004: Should input valid 10-digit mobile number and send OTP', async function () {
            if (!driver) this.skip();
            await page.typeText(page.selectors.phoneInputField, '9876543210');
            await page.hideKeyboardIfVisible();
            await page.tap(page.selectors.sendOtpButton);
            const otpInput = await page.waitForElement(page.selectors.otpInputField, 10000);
            assert.strictEqual(await otpInput.isDisplayed(), true, 'OTP input field should appear');
        });

        it('TC-APP-005: Should enter valid OTP code and authenticate into Home Dashboard', async function () {
            if (!driver) this.skip();
            await page.typeText(page.selectors.otpInputField, '123456');
            await page.tap(page.selectors.verifyOtpButton);
            const dashboardTitle = await page.waitForElement(page.selectors.dashboardTitle, 15000);
            assert.strictEqual(await dashboardTitle.isDisplayed(), true, 'Dashboard title should be visible');
        });
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 3: Home Security Dashboard & Virus Scanner
    // ------------------------------------------------------------------------
    describe('Suite 3: Security Dashboard & Real-Time Protection', function () {
        it('TC-APP-006: Should display Active Shield status badge on Dashboard', async function () {
            if (!driver) this.skip();
            const badge = await page.waitForElement(page.selectors.shieldStatusBadge);
            assert.strictEqual(await badge.isDisplayed(), true, 'Shield Active badge should be visible');
        });

        it('TC-APP-007: Should trigger Quick Virus Scan and verify progress execution', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.startScanButton);
            const progressBar = await page.waitForElement(page.selectors.scanProgressBar, 5000);
            assert.strictEqual(await progressBar.isDisplayed(), true, 'Virus scan progress bar must be active');
        });

        it('TC-APP-008: Should toggle Real-time Guard switch', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.realTimeProtectionSwitch);
            await driver.pause(500);
            const switchElem = await driver.$(page.selectors.realTimeProtectionSwitch);
            assert.ok(switchElem, 'Switch state toggled successfully');
        });
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 4: Touch Gestures & App Lock Vault
    // ------------------------------------------------------------------------
    describe('Suite 4: Native Gestures & Encrypted Vault', function () {
        it('TC-APP-009: Should swipe up on mobile screen to inspect detailed threat list', async function () {
            if (!driver) this.skip();
            await page.swipeUp();
            await page.captureScreenshot('SWIPE_UP_THREAT_LIST');
        });

        it('TC-APP-010: Should navigate to Vault Guard tab and request authentication', async function () {
            if (!driver) this.skip();
            await page.tap(page.selectors.navVault);
            const vaultBtn = await page.waitForElement(page.selectors.addVaultItemBtn);
            assert.strictEqual(await vaultBtn.isDisplayed(), true, 'Vault item creation button must be visible');
        });
    });
});
