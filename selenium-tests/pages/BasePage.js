/**
 * Base Page Object for Selenium WebDriver + Flutter Web
 */

const { waitForVisible, waitForUrlContains, waitForFlutterSemantics } = require('../utils/waitHelper');
const { captureScreenshot } = require('../utils/screenshotHelper');

function byCss(css) {
    return { css };
}

class BasePage {
    constructor(driver) {
        this.driver = driver;
        this.flutterView = byCss('flt-glass-pane, flutter-view, canvas');
    }

    async open(url) {
        const { until } = require('selenium-webdriver');
        await this.driver.get(url);
        await this.driver.wait(until.elementLocated(this.flutterView), 15000);
        await waitForFlutterSemantics(this.driver, 15000);
    }

    async hasSemanticText(substring) {
        return await this.driver.executeScript((sub) => {
            const ph = document.querySelector('flt-semantics-placeholder');
            if (ph) ph.click();
            const nodes = document.querySelectorAll('flt-semantics, [aria-label], [role]');
            for (const el of nodes) {
                const txt = (el.innerText || '') + '\n' + (el.getAttribute('aria-label') || '');
                if (txt.includes(sub)) return true;
            }
            return false;
        }, substring);
    }

    async clickSemanticButton(label) {
        const hit = await this.driver.executeScript((sub) => {
            const ph = document.querySelector('flt-semantics-placeholder');
            if (ph) ph.click();
            const btns = Array.from(document.querySelectorAll('[role="button"], button, flt-semantics[role="button"]'));
            const match = btns
                .map((b) => ({ el: b, txt: ((b.innerText || '') + ' ' + (b.getAttribute('aria-label') || '')).trim() }))
                .filter((x) => x.txt.includes(sub))
                .sort((a, b) => a.txt.length - b.txt.length)[0];
            if (!match) return false;
            match.el.click();
            return true;
        }, label);
        if (!hit) throw new Error(`Button "${label}" not found`);
    }

    async typeInput(locator, value) {
        const { Key } = require('selenium-webdriver');
        const el = await waitForVisible(this.driver, locator, 10000);
        await el.click();
        await el.sendKeys(Key.chord(Key.CONTROL, 'a'), Key.BACK_SPACE);
        if (value !== '') await el.sendKeys(value);
        return el;
    }

    async waitForRoute(fragment) {
        await waitForUrlContains(this.driver, fragment, 10000);
    }

    async screenshot(name) {
        return await captureScreenshot(this.driver, name);
    }
}

module.exports = BasePage;
