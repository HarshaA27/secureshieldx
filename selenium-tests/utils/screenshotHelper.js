/**
 * Selenium Screenshot Capture Helper
 */

const fs = require('fs');
const path = require('path');
const logger = require('./logger');

const SCREENSHOT_DIR = path.resolve(__dirname, '../screenshots');

async function captureScreenshot(driver, label) {
    if (!driver || typeof driver.takeScreenshot !== 'function') return null;
    try {
        fs.mkdirSync(SCREENSHOT_DIR, { recursive: true });
        const img = await driver.takeScreenshot();
        const safe = String(label || 'capture').replace(/[^a-zA-Z0-9_-]+/g, '_').slice(0, 60);
        const filePath = path.join(SCREENSHOT_DIR, `${safe}_${Date.now()}.png`);
        fs.writeFileSync(filePath, img, 'base64');
        logger.info(`Screenshot saved: ${filePath}`);
        return filePath;
    } catch (err) {
        logger.warn(`Screenshot capture failed: ${err.message}`);
        return null;
    }
}

module.exports = { captureScreenshot, SCREENSHOT_DIR };
