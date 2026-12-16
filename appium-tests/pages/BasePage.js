/**
 * Base Mobile Page Object
 * Encapsulates common explicit waits, Android/iOS cross-platform locators, swipe, retry, and screenshots.
 */

const { withRetry } = require('../utils/retryHelper');
const { captureScreenshot } = require('../utils/screenshotHelper');

class BasePage {
    constructor(driver, isIOS = (process.env.PLATFORM || 'android').toLowerCase() === 'ios') {
        this.driver = driver;
        this.isIOS = isIOS;
    }

    byText(txt) {
        return this.isIOS
            ? `-ios predicate string:label CONTAINS '${txt}' OR name CONTAINS '${txt}'`
            : `//*[contains(@content-desc, "${txt}") or contains(@text, "${txt}")]`;
    }

    async findVisible(selector, timeout = 12000) {
        return await withRetry(async () => {
            const el = await this.driver.$(selector);
            await el.waitForDisplayed({ timeout });
            return el;
        }, { label: `findVisible(${selector})` });
    }

    async tap(selector, timeout = 12000) {
        const el = await this.findVisible(selector, timeout);
        await el.click();
        return el;
    }

    async typeText(selector, value, timeout = 12000) {
        const el = await this.findVisible(selector, timeout);
        await el.click();
        await el.clearValue();
        if (value !== '') {
            await el.setValue(value);
        }
        return el;
    }

    async isVisible(selector, timeout = 5000) {
        try {
            const el = await this.driver.$(selector);
            await el.waitForDisplayed({ timeout });
            return true;
        } catch (_) {
            return false;
        }
    }

    async scrollDown() {
        await this.driver.performActions([
            {
                type: 'pointer',
                id: 'finger1',
                parameters: { pointerType: 'touch' },
                actions: [
                    { type: 'pointerMove', duration: 0, x: 540, y: 1500 },
                    { type: 'pointerDown', button: 0 },
                    { type: 'pause', duration: 150 },
                    { type: 'pointerMove', duration: 400, x: 540, y: 600 },
                    { type: 'pointerUp', button: 0 }
                ]
            }
        ]);
    }

    async screenshot(name) {
        return await captureScreenshot(this.driver, name);
    }
}

module.exports = BasePage;
