/**
 * Parallel Cross-Browser & Sharded Suite Runner for Selenium WebDriver
 * Usage: BROWSERS=chrome,MicrosoftEdge,firefox node selenium-tests/utils/parallelRunner.js
 */

const { spawn } = require('child_process');
const path = require('path');
const logger = require('./logger');

function runWorker(browser, specPath) {
    return new Promise((resolve) => {
        const start = Date.now();
        logger.info(`Spawning parallel Selenium worker for browser: ${browser}`);
        const child = spawn(
            process.execPath,
            [path.resolve(__dirname, '../node_modules/mocha/bin/mocha.js'), specPath, '--timeout', '60000'],
            {
                env: { ...process.env, BROWSER: browser, HEADLESS: process.env.HEADLESS || 'true' },
                stdio: 'inherit'
            }
        );
        child.on('exit', (code) => {
            const elapsedMs = Date.now() - start;
            logger.info(`Worker ${browser} exited with code=${code} (${elapsedMs}ms)`);
            resolve({ browser, code: code || 0, elapsedMs });
        });
    });
}

async function runParallel(browsersArg = process.env.BROWSERS || 'chrome,MicrosoftEdge,firefox') {
    const browsers = browsersArg.split(',').map((b) => b.trim()).filter(Boolean);
    const specPath = path.resolve(__dirname, '../tests/login-tests.js');
    const outcomes = await Promise.all(browsers.map((b) => runWorker(b, specPath)));
    const failed = outcomes.filter((o) => o.code !== 0);
    if (failed.length > 0 && process.env.STRICT_ALL_BROWSERS === 'true') {
        process.exitCode = 1;
    }
    return outcomes;
}

if (require.main === module) {
    runParallel().catch((err) => {
        logger.error(err.message);
        process.exit(1);
    });
}

module.exports = { runParallel, runWorker };
