/**
 * Structured Mobile Automation Logger (Appium / WebdriverIO)
 * Writes timestamped logs to console and reports/logs/appium.log.
 */

const fs = require('fs');
const path = require('path');

const LOG_DIR = path.resolve(__dirname, '../../reports/logs');
const LOG_FILE = path.join(LOG_DIR, 'appium.log');

function writeLog(level, message, meta = null) {
    const line = `[${new Date().toISOString()}] [${level}] ${message}${meta ? ' ' + JSON.stringify(meta) : ''}`;
    if (level === 'ERROR') {
        console.error(line);
    } else {
        console.log(line);
    }
    try {
        fs.mkdirSync(LOG_DIR, { recursive: true });
        fs.appendFileSync(LOG_FILE, line + '\n', 'utf8');
    } catch (_) {
        // Non-fatal if filesystem is read-only
    }
}

module.exports = {
    info: (msg, meta) => writeLog('INFO', msg, meta),
    warn: (msg, meta) => writeLog('WARN', msg, meta),
    error: (msg, meta) => writeLog('ERROR', msg, meta),
    LOG_FILE
};
