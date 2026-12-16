/**
 * Cross-Browser WebDriver Factory (Chrome, Microsoft Edge, Firefox)
 * Uses environment variables: BROWSER, HEADLESS, WINDOW_WIDTH, WINDOW_HEIGHT.
 */

const logger = require('./logger');

const SUPPORTED_BROWSERS = ['chrome', 'MicrosoftEdge', 'firefox'];

function normalizeBrowserName(name = process.env.BROWSER || 'chrome') {
    const low = String(name).trim().toLowerCase();
    if (low === 'edge' || low === 'microsoftedge' || low === 'msedge') return 'MicrosoftEdge';
    if (low === 'firefox' || low === 'ff') return 'firefox';
    return 'chrome';
}

async function createDriver(browserInput) {
    const { Builder } = require('selenium-webdriver');
    const chrome = require('selenium-webdriver/chrome');
    const edge = require('selenium-webdriver/edge');
    const firefox = require('selenium-webdriver/firefox');
    const browserName = normalizeBrowserName(browserInput);
    const headless = process.env.HEADLESS !== 'false';
    const w = parseInt(process.env.WINDOW_WIDTH || '1280', 10);
    const h = parseInt(process.env.WINDOW_HEIGHT || '800', 10);

    logger.info(`Creating WebDriver (${browserName}, headless=${headless}, viewport=${w}x${h})`);
    const builder = new Builder().forBrowser(browserName);

    if (browserName === 'chrome') {
        const opts = new chrome.Options();
        if (headless) opts.addArguments('--headless=new');
        opts.addArguments('--no-sandbox', '--disable-dev-shm-usage', '--disable-gpu', `--window-size=${w},${h}`);
        builder.setChromeOptions(opts);
    } else if (browserName === 'MicrosoftEdge') {
        const opts = new edge.Options();
        if (headless) opts.addArguments('--headless=new');
        opts.addArguments('--no-sandbox', '--disable-dev-shm-usage', `--window-size=${w},${h}`);
        builder.setEdgeOptions(opts);
    } else if (browserName === 'firefox') {
        const opts = new firefox.Options();
        if (headless) opts.addArguments('-headless');
        opts.addArguments(`--width=${w}`, `--height=${h}`);
        builder.setFirefoxOptions(opts);
    }

    const driver = await builder.build();
    await driver.manage().setTimeouts({ implicit: 0, pageLoad: 30000 });
    return driver;
}

module.exports = {
    SUPPORTED_BROWSERS,
    normalizeBrowserName,
    createDriver
};
