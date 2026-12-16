/**
 * WebdriverIO / Appium Configuration File
 * Supports Android (UiAutomator2) & iOS (XCUITest) via PLATFORM env variable.
 */

const path = require('path');
const { buildCapabilities, getAppiumConnection } = require('./utils/driverHelper');
const { captureScreenshot } = require('./utils/screenshotHelper');
const logger = require('./utils/logger');

const conn = getAppiumConnection();

exports.config = {
    runner: 'local',
    hostname: conn.hostname,
    port: conn.port,
    path: conn.path,

    specs: ['./tests/app-e2e-tests.js'],
    exclude: [],

    maxInstances: parseInt(process.env.APPIUM_MAX_INSTANCES || '1', 10),
    capabilities: [buildCapabilities(process.env.PLATFORM || 'android')],

    logLevel: process.env.APPIUM_LOG_LEVEL || 'info',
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

    beforeSession: function () {
        logger.info(`Starting Appium WebdriverIO session (${process.env.PLATFORM || 'android'})`);
    },

    afterTest: async function (test, context, { passed }) {
        if (!passed) {
            await captureScreenshot(browser, `FAILED_${test.title}`);
        }
    }
};
