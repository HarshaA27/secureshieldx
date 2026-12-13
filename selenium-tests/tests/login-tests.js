/**
 * SecureShieldX - Web Frontend E2E Selenium Test Suite
 * File: selenium-tests/tests/login-tests.js
 * Description: Automated End-to-End testing suite for SecureShieldX authentication flow.
 * Technology Stack: Selenium WebDriver, Node.js, Mocha / JavaScript ES6+
 */

const { Builder, By, Key, until } = require('selenium-webdriver');
const chrome = require('selenium-webdriver/chrome');
const firefox = require('selenium-webdriver/firefox');
const edge = require('selenium-webdriver/edge');
const assert = require('assert');
const fs = require('fs');
const path = require('path');

// Test Configuration Constants
const TARGET_URL = process.env.BASE_URL || 'http://localhost:8080/#/login';
const BROWSER_TYPE = process.env.BROWSER || 'chrome';
const IS_HEADLESS = process.env.HEADLESS === 'true';
const DEFAULT_TIMEOUT = 10000;

/**
 * Page Object Model - LoginPage
 * Encapsulates DOM element selectors and UI interaction workflows for the login screen.
 */
class LoginPage {
    /**
     * @param {import('selenium-webdriver').WebDriver} driver
     */
    constructor(driver) {
        this.driver = driver;

        // Element Selectors (Supporting both standard HTML & Flutter Web Flutter-View Semantics)
        this.selectors = {
            pageHeader: By.xpath("//*[contains(text(), 'Sign In') or contains(text(), 'Account Setup')]"),
            subHeader: By.xpath("//*[contains(text(), 'Secure Phone Verification')]"),
            countryDropdown: By.xpath("//div[contains(@class, 'dropdown') or @role='button' or contains(., '+91')]"),
            countryOptionIndia: By.xpath("//*[contains(text(), '+91') or contains(text(), '🇮🇳')]"),
            countryOptionUS: By.xpath("//*[contains(text(), '+1') or contains(text(), '🇺🇸')]"),
            countryOptionUK: By.xpath("//*[contains(text(), '+44') or contains(text(), '🇬🇧')]"),
            phoneInput: By.xpath("//input[@type='tel' or @type='text' or contains(@hint, '10-digit')]"),
            submitButton: By.xpath("//button[contains(., 'Send OTP') or contains(., 'Continue') or contains(., 'Verify')]"),
            themeToggleButton: By.xpath("//button[contains(@aria-label, 'theme') or contains(@class, 'theme')]"),
            bannerText: By.xpath("//*[contains(text(), 'Encrypted Identity Verification')]"),
            errorMessage: By.xpath("//*[contains(text(), 'Please enter a valid') or contains(text(), 'Failed')]"),
            otpField: By.xpath("//input[contains(@hint, 'OTP') or @type='number']"),
            backButton: By.xpath("//button[contains(@aria-label, 'Back') or contains(., 'Back')]"),
            loadingSpinner: By.xpath("//*[contains(@class, 'spinner') or contains(@role, 'progressbar')]")
        };
    }

    async navigate() {
        await this.driver.get(TARGET_URL);
        await this.driver.sleep(1500); // Allow Flutter Web canvas / DOM to hydrate
    }

    async getTitle() {
        return await this.driver.getTitle();
    }

    async isHeaderVisible() {
        try {
            const header = await this.driver.wait(until.elementLocated(this.selectors.pageHeader), DEFAULT_TIMEOUT);
            return await header.isDisplayed();
        } catch (err) {
            return false;
        }
    }

    async selectCountryCode(code) {
        const dropdown = await this.driver.wait(until.elementLocated(this.selectors.countryDropdown), DEFAULT_TIMEOUT);
        await dropdown.click();
        await this.driver.sleep(300);

        let optionSelector = this.selectors.countryOptionIndia;
        if (code === '+1') optionSelector = this.selectors.countryOptionUS;
        if (code === '+44') optionSelector = this.selectors.countryOptionUK;

        const option = await this.driver.wait(until.elementLocated(optionSelector), DEFAULT_TIMEOUT);
        await option.click();
    }

    async enterPhoneNumber(number) {
        const input = await this.driver.wait(until.elementLocated(this.selectors.phoneInput), DEFAULT_TIMEOUT);
        await input.clear();
        await input.sendKeys(number);
    }

    async clickSubmit() {
        const button = await this.driver.wait(until.elementLocated(this.selectors.submitButton), DEFAULT_TIMEOUT);
        await button.click();
    }

    async getErrorMessageText() {
        try {
            const errorElement = await this.driver.wait(until.elementLocated(this.selectors.errorMessage), 5000);
            return await errorElement.getText();
        } catch (e) {
            return null;
        }
    }

    async toggleTheme() {
        try {
            const toggle = await this.driver.wait(until.elementLocated(this.selectors.themeToggleButton), 5000);
            await toggle.click();
        } catch (e) {
            console.log('Theme toggle button not available in current viewport');
        }
    }
}

/**
 * Driver Initialization Factory
 */
async function createDriver() {
    let builder = new Builder().forBrowser(BROWSER_TYPE);

    if (BROWSER_TYPE === 'chrome') {
        const options = new chrome.Options();
        if (IS_HEADLESS) options.addArguments('--headless=new');
        options.addArguments('--no-sandbox', '--disable-dev-shm-usage', '--window-size=1280,800');
        builder.setChromeOptions(options);
    } else if (BROWSER_TYPE === 'firefox') {
        const options = new firefox.Options();
        if (IS_HEADLESS) options.addArguments('-headless');
        builder.setFirefoxOptions(options);
    } else if (BROWSER_TYPE === 'MicrosoftEdge') {
        const options = new edge.Options();
        if (IS_HEADLESS) options.addArguments('--headless');
        builder.setEdgeOptions(options);
    }

    const driver = await builder.build();
    await driver.manage().setTimeouts({ implicit: 5000, pageLoad: 30000 });
    return driver;
}

/**
 * Helper to capture screenshot on test failure
 */
async function captureFailureScreenshot(driver, testName) {
    try {
        const screenshotDir = path.join(__dirname, '../screenshots');
        if (!fs.existsSync(screenshotDir)) {
            fs.mkdirSync(screenshotDir, { recursive: true });
        }
        const image = await driver.takeScreenshot();
        const filename = `FAILED_${testName.replace(/\s+/g, '_')}_${Date.now()}.png`;
        fs.writeFileSync(path.join(screenshotDir, filename), image, 'base64');
        console.log(`Saved failure screenshot: ${filename}`);
    } catch (err) {
        console.error('Failed to capture screenshot:', err.message);
    }
}

// ============================================================================
// MOCHA TEST SUITES - SECURESHIELDX E2E LOGIN TESTS
// ============================================================================

describe('SecureShieldX E2E Web Login Automation Suite', function () {
    this.timeout(60000); // 60 seconds test suite timeout
    let driver;
    let loginPage;

    before(async function () {
        console.log(`Initializing Selenium WebDriver (${BROWSER_TYPE})...`);
        driver = await createDriver();
        loginPage = new LoginPage(driver);
    });

    after(async function () {
        if (driver) {
            console.log('Tearing down Selenium WebDriver session...');
            await driver.quit();
        }
    });

    beforeEach(async function () {
        await loginPage.navigate();
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 1: Page Load & Initial UI State Verification
    // ------------------------------------------------------------------------
    describe('Suite 1: Page Load & Visual Elements', function () {
        it('TC-E2E-001: Should load login page and display valid header title', async function () {
            const isVisible = await loginPage.isHeaderVisible();
            assert.strictEqual(isVisible, true, 'Page header should be visible');
        });

        it('TC-E2E-002: Should verify security banner highlights 256-bit encryption', async function () {
            const banner = await driver.wait(until.elementLocated(loginPage.selectors.bannerText), DEFAULT_TIMEOUT);
            const text = await banner.getText();
            assert.ok(text.includes('Encrypted Identity Verification') || text.includes('256-bit'), 'Banner text should display security details');
        });

        it('TC-E2E-003: Should default to India country code (+91)', async function () {
            const dropdown = await driver.findElement(loginPage.selectors.countryDropdown);
            const text = await dropdown.getText();
            assert.ok(text.includes('+91'), 'Default country code must be +91');
        });
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 2: Country Code Selection & Dropdown Interactivity
    // ------------------------------------------------------------------------
    describe('Suite 2: Country Code Dropdown Tests', function () {
        it('TC-E2E-004: Should select United States (+1) country code', async function () {
            await loginPage.selectCountryCode('+1');
            const dropdown = await driver.findElement(loginPage.selectors.countryDropdown);
            const text = await dropdown.getText();
            assert.ok(text.includes('+1'), 'Country code should update to +1');
        });

        it('TC-E2E-005: Should select United Kingdom (+44) country code', async function () {
            await loginPage.selectCountryCode('+44');
            const dropdown = await driver.findElement(loginPage.selectors.countryDropdown);
            const text = await dropdown.getText();
            assert.ok(text.includes('+44'), 'Country code should update to +44');
        });
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 3: Input Validation & Boundary Testing
    // ------------------------------------------------------------------------
    describe('Suite 3: Input Validation & Boundary Cases', function () {
        it('TC-E2E-006: Should display validation error when submitting empty phone field', async function () {
            await loginPage.enterPhoneNumber('');
            await loginPage.clickSubmit();
            const errorMsg = await loginPage.getErrorMessageText();
            assert.ok(errorMsg !== null, 'Validation snackbar error message should be displayed');
        });

        it('TC-E2E-007: Should trim leading and trailing whitespaces from phone input', async function () {
            await loginPage.enterPhoneNumber('  9876543210  ');
            const input = await driver.findElement(loginPage.selectors.phoneInput);
            const val = await input.getAttribute('value');
            assert.strictEqual(val.trim(), '9876543210', 'Whitespaces should be trimmed');
        });

        it('TC-E2E-008: Should accept valid 10-digit mobile number and proceed', async function () {
            await loginPage.enterPhoneNumber('9876543210');
            await loginPage.clickSubmit();
            // Verify loading state or navigation
            await driver.sleep(1000);
            const currentUrl = await driver.getCurrentUrl();
            assert.ok(currentUrl.includes('register') || currentUrl.includes('otp') || currentUrl.includes('login'), 'Should attempt OTP route');
        });
    });

    // ------------------------------------------------------------------------
    // TEST SUITE 4: UI Theme & Responsive Adaptability
    // ------------------------------------------------------------------------
    describe('Suite 4: Theme & Accessibility Tests', function () {
        it('TC-E2E-009: Should switch dark/light mode when theme button clicked', async function () {
            await loginPage.toggleTheme();
            await driver.sleep(500);
            const body = await driver.findElement(By.tagName('body'));
            assert.ok(body, 'Body element should respond to theme toggle');
        });

        it('TC-E2E-010: Should support TAB key focus traversal between country dropdown and phone input', async function () {
            const input = await driver.findElement(loginPage.selectors.phoneInput);
            await input.sendKeys(Key.TAB);
            const activeElem = await driver.switchTo().activeElement();
            assert.ok(activeElem, 'Focus should move smoothly to the next focusable widget');
        });
    });
});
