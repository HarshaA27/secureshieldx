/**
 * Structured Selenium Logger
 * Logs to console and reports/logs/selenium.log.
 */

const fs = require('fs');
const path = require('path');

const LOG_DIR = path.resolve(__dirname, '../../reports/logs');
const LOG_FILE = path.join(LOG_DIR, 'selenium.log');

function writeLog(level, message) {
    const line = `[${new Date().toISOString()}] [${level}] ${message}`;
    if (level === 'ERROR') console.error(line);
    else console.log(line);
    try {
        fs.mkdirSync(LOG_DIR, { recursive: true });
        fs.appendFileSync(LOG_FILE, line + '\n', 'utf8');
    } catch (_) {
        // Non-fatal
    }
}

module.exports = {
    info: (m) => writeLog('INFO', m),
    warn: (m) => writeLog('WARN', m),
    error: (m) => writeLog('ERROR', m),
    LOG_FILE
};
