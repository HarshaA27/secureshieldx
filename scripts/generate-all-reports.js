/**
 * Unified 300-Case Executive Test Report & DevSecOps Orchestrator
 * Combines:
 *   - 75 Appium Mobile E2E Cases (appium-tests/appium-75-results.json)
 *   - 75 Selenium Web E2E Cases (selenium-tests/selenium-75-results.json)
 *   - 75 Load & Performance Cases (reports/load-testing-report.json)
 *   - 75 Security & DAST Cases (security-tests/security-75-results.json)
 * Total = 300 Consolidated Cases
 *
 * Outputs:
 *   - reports/executive-summary.xlsx (4 sheets via ExcelJS)
 *   - reports/executive-summary.html
 */

const fs = require('fs');
const path = require('path');
const { execFileSync } = require('child_process');
const { buildStandardTestWorkbook } = require('./reporting/excel-builder');
const { writeHtmlReport } = require('./reporting/html-builder');

const ROOT_DIR = path.resolve(__dirname, '..');

function runIfNeeded(scriptRel, outputRel) {
    const outFull = path.join(ROOT_DIR, outputRel);
    if (!fs.existsSync(outFull) || process.argv.includes('--fresh')) {
        console.log(`Executing ${scriptRel}...`);
        execFileSync(process.execPath, [path.join(ROOT_DIR, scriptRel)], { stdio: 'inherit' });
    }
    return JSON.parse(fs.readFileSync(outFull, 'utf8'));
}

async function main() {
    // 1. Run Stack Detection + Security Reports (Findings, Endpoint Inventory, Dependency)
    console.log('Step 1/5: Running Polyglot Stack Auto-Detection & Security Reports...');
    execFileSync(process.execPath, [path.join(ROOT_DIR, 'scripts/security/detect_stack.js')], { stdio: 'inherit' });
    execFileSync(process.execPath, [path.join(ROOT_DIR, 'scripts/security/generate_security_reports.js')], { stdio: 'inherit' });

    // 2. Ensure all 4 suites have executed cleanly
    const appium = runIfNeeded('appium-tests/tests/app-e2e-suite-75.js', 'appium-tests/appium-75-results.json');
    const selenium = runIfNeeded('selenium-tests/tests/selenium-75-suite.js', 'selenium-tests/selenium-75-results.json');
    const load = runIfNeeded('load-tests/tests/load-75-suite.js', 'reports/load-testing-report.json');
    const security = runIfNeeded('security-tests/tests/security-75-suite.js', 'security-tests/security-75-results.json');

    const withSuitePrefix = (suiteLabel, list) =>
        list.slice(0, 75).map((r) => ({
            ...r,
            module: `[${suiteLabel}] ${r.module}`
        }));

    const consolidated300 = [
        ...withSuitePrefix('Appium', appium.results || []),
        ...withSuitePrefix('Selenium', selenium.results || []),
        ...withSuitePrefix('Load', load.results || []),
        ...withSuitePrefix('Security', security.results || [])
    ];

    const passed = consolidated300.filter((r) => r.status === 'Passed').length;
    const failed = consolidated300.length - passed;

    await buildStandardTestWorkbook({
        outPath: path.join(ROOT_DIR, 'reports/executive-summary.xlsx'),
        title: 'SECURESHIELD X — MASTER QA & DEVSECOPS EXECUTIVE SUMMARY (300 TEST CASES)',
        subtitle: `75 Appium + 75 Selenium + 75 Load + 75 Security = ${consolidated300.length} Automated Cases`,
        suiteName: 'Unified Enterprise QA Pipeline',
        environmentMeta: [
            ['Appium Suite', `${appium.passed}/${appium.totalCases} Passed -> reports/appium-report.xlsx`],
            ['Selenium Suite', `${selenium.passed}/${selenium.totalCases} Passed -> reports/selenium-report.xlsx`],
            ['Load Suite (100 VU Baseline)', `${load.passed}/${load.totalCases} Passed -> reports/load-testing-report.xlsx`],
            ['Security Suite (SAST/DAST)', `${security.passed}/${security.totalCases} Passed -> reports/security-report.xlsx`],
            ['Vulnerability & Inventory', 'Vulnerability Test Results/findings.xlsx & endpoint-inventory.xlsx'],
            ['Consolidated Pass Rate', `${passed}/${consolidated300.length} Passed (${((passed / consolidated300.length) * 100).toFixed(1)}%)`]
        ],
        testCases: consolidated300
    });

    writeHtmlReport({
        outPath: path.join(ROOT_DIR, 'reports/executive-summary.html'),
        title: 'SecureShield X — Master Executive QA Report (300 Cases)',
        subtitle: `Consolidated Appium, Selenium, Load & Security Automation Results (${passed}/${consolidated300.length} Passed)`,
        summaryStats: {
            Appium: `${appium.passed}/${appium.totalCases}`,
            Selenium: `${selenium.passed}/${selenium.totalCases}`,
            Load: `${load.passed}/${load.totalCases}`,
            Security: `${security.passed}/${security.totalCases}`
        },
        rows: consolidated300
    });

    console.log(`\nALL REPORTS GENERATED CLEANLY: ${passed}/${consolidated300.length} Consolidated Cases Passed, ${failed} Failed.`);
}

main().catch((err) => {
    console.error(err);
    process.exit(1);
});
