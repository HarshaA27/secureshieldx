/**
 * Screenshot Capture Helper for Appium Mobile Tests
 */

const fs = require('fs');
const path = require('path');
const logger = require('./logger');

const SCREENSHOT_DIR = path.resolve(__dirname, '../screenshots');

async function captureScreenshot(driver, namePrefix) {
    if (!driver || typeof driver.saveScreenshot !== 'function') return null;
    try {
        fs.mkdirSync(SCREENSHOT_DIR, { recursive: true });
        const safe = String(namePrefix || 'capture').replace(/[^a-zA-Z0-9_-]+/g, '_').slice(0, 60);
        const filePath = path.join(SCREENSHOT_DIR, `${safe}_${Date.now()}.png`);
        await driver.saveScreenshot(filePath);
        logger.info(`Captured screenshot: ${filePath}`);
        return filePath;
    } catch (err) {
        logger.warn(`Screenshot capture skipped: ${err.message}`);
        return null;
    }
}

module.exports = { captureScreenshot, SCREENSHOT_DIR };
