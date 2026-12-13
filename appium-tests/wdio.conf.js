/**
 * WebdriverIO / Appium Configuration File
 * SecureShieldX Mobile E2E Testing Suite
 */

const path = require('path');

exports.config = {
    // Appium Runner Configuration
    runner: 'local',
    port: 4723,
    path: '/',

    // Spec Files
    specs: [
        './tests/**/*.js'
    ],
    exclude: [],

    // Capabilities (Android & iOS Devices)
    maxInstances: 1,
    capabilities: [{
        // Android Device Configuration
        platformName: 'Android',
        'appium:automationName': 'UiAutomator2',
        'appium:deviceName': 'Android Emulator',
        'appium:platformVersion': '14.0',
        'appium:app': path.join(__dirname, '../build/app/outputs/flutter-apk/app-release.apk'),
        'appium:appPackage': 'com.secureshieldx.secureshieldx',
        'appium:appActivity': '.MainActivity',
        'appium:noReset': false,
        'appium:fullReset': false,
        'appium:autoGrantPermissions': true,
        'appium:newCommandTimeout': 300,
        'appium:ensureWebviewsHavePages': true,
        'appium:nativeWebScreenshot': true
    }],

    // Test Framework Options
    logLevel: 'info',
    bail: 0,
    baseUrl: 'http://localhost',
    waitforTimeout: 15000,
    connectionRetryTimeout: 120000,
    connectionRetryCount: 3,
    services: ['appium'],
    framework: 'mocha',
    reporters: ['spec'],

    mochaOpts: {
        ui: 'bdd',
        timeout: 120000
    },

    // Hooks
    afterTest: async function (test, context, { error, result, duration, passed, retries }) {
        if (!passed) {
            const filepath = `./screenshots/FAILED_${test.title.replace(/\s+/g, '_')}_${Date.now()}.png`;
            await browser.saveScreenshot(filepath);
            console.log(`Saved screenshot for failed test: ${filepath}`);
        }
    }
};
