/**
 * Retry Helper for Flaky Mobile Gestures / Element Waits
 */

const logger = require('./logger');

async function withRetry(fn, { retries = 2, delayMs = 400, label = 'appium-action' } = {}) {
    let lastError;
    for (let attempt = 0; attempt <= retries; attempt++) {
        try {
            return await fn(attempt);
        } catch (err) {
            lastError = err;
            logger.warn(`${label} failed on attempt ${attempt + 1}/${retries + 1}: ${err.message}`);
            if (attempt < retries) {
                await new Promise((r) => setTimeout(r, delayMs));
            }
        }
    }
    throw lastError;
}

module.exports = { withRetry };
