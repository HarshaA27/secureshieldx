/**
 * Explicit Wait Helpers for Selenium WebDriver 4 + Flutter Web
 */

async function waitForVisible(driver, locator, timeoutMs = 15000) {
    const { until } = require('selenium-webdriver');
    const el = await driver.wait(until.elementLocated(locator), timeoutMs);
    await driver.wait(until.elementIsVisible(el), timeoutMs);
    return el;
}

async function waitForClickable(driver, locator, timeoutMs = 15000) {
    const el = await waitForVisible(driver, locator, timeoutMs);
    await driver.wait(until.elementIsEnabled(el), timeoutMs);
    return el;
}

async function waitForUrlContains(driver, fragment, timeoutMs = 10000) {
    await driver.wait(async () => {
        const url = await driver.getCurrentUrl();
        return url.includes(fragment);
    }, timeoutMs, `Timed out waiting for URL to contain "${fragment}"`);
}

async function waitForFlutterSemantics(driver, timeoutMs = 15000) {
    await driver.wait(async () => {
        return await driver.executeScript(() => {
            const ph = document.querySelector('flt-semantics-placeholder, [aria-label="Enable accessibility"]');
            if (ph) ph.click();
            return document.querySelectorAll('flt-semantics, [role="button"], input').length >= 3;
        });
    }, timeoutMs, 'Timed out waiting for Flutter Web semantics DOM');
}

module.exports = {
    waitForVisible,
    waitForClickable,
    waitForUrlContains,
    waitForFlutterSemantics
};
