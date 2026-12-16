/**
 * Shared Enterprise ExcelJS Workbook Builder
 * Generates standardized 4-sheet workbooks:
 *   Sheet 1: Detailed Test Cases
 *   Sheet 2: Execution Summary
 *   Sheet 3: Charts
 *   Sheet 4: Statistics
 */

const fs = require('fs');
const path = require('path');

function loadExcelJS() {
    const candidates = [
        path.resolve(__dirname, '../node_modules/exceljs'),
        'exceljs'
    ];
    for (const c of candidates) {
        try {
            return require(c);
        } catch (_) {
            // Try next candidate
        }
    }
    throw new Error('exceljs dependency not found. Run: npm --prefix scripts install');
}

const PALETTE = {
    navy: 'FF0F172A',
    blueDark: 'FF1E3A8A',
    blue: 'FF2563EB',
    blueSoft: 'FFDBEAFE',
    slateBorder: 'FFCBD5E1',
    zebra: 'FFF8FAFC',
    greenFill: 'FFDCFCE7',
    greenText: 'FF166534',
    redFill: 'FFFEE2E2',
    redText: 'FF991B1B',
    amberFill: 'FFFEF3C7',
    amberText: 'FF92400E',
    skyFill: 'FFE0F2FE',
    skyText: 'FF0369A1',
    textDark: 'FF1E293B',
    white: 'FFFFFFFF'
};

function borderThin() {
    return {
        top: { style: 'thin', color: { argb: PALETTE.slateBorder } },
        left: { style: 'thin', color: { argb: PALETTE.slateBorder } },
        bottom: { style: 'thin', color: { argb: PALETTE.slateBorder } },
        right: { style: 'thin', color: { argb: PALETTE.slateBorder } }
    };
}

function applyTitleBanner(sheet, title, subtitle, maxColLetter) {
    sheet.mergeCells(`A1:${maxColLetter}1`);
    sheet.mergeCells(`A2:${maxColLetter}2`);
    const r1 = sheet.getRow(1);
    const r2 = sheet.getRow(2);
    r1.height = 30;
    r2.height = 20;
    r1.getCell(1).value = title;
    r1.getCell(1).font = { bold: true, size: 15, color: { argb: PALETTE.white }, name: 'Calibri' };
    r1.getCell(1).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.navy } };
    r1.getCell(1).alignment = { horizontal: 'left', vertical: 'center', indent: 1 };

    r2.getCell(1).value = subtitle;
    r2.getCell(1).font = { italic: true, size: 10, color: { argb: 'FFE2E8F0' }, name: 'Calibri' };
    r2.getCell(1).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.navy } };
    r2.getCell(1).alignment = { horizontal: 'left', vertical: 'center', indent: 1 };
}

function styleHeaderRow(row) {
    row.height = 26;
    row.eachCell((cell) => {
        cell.font = { bold: true, size: 10, color: { argb: PALETTE.white }, name: 'Calibri' };
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.blue } };
        cell.alignment = { horizontal: 'center', vertical: 'center', wrapText: true };
        cell.border = borderThin();
    });
}

function styleBadgeCell(cell, value) {
    const v = String(value || '').toLowerCase();
    if (v === 'passed' || v === 'pass' || v === 'low') {
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.greenFill } };
        cell.font = { bold: true, size: 10, color: { argb: PALETTE.greenText }, name: 'Calibri' };
    } else if (v === 'failed' || v === 'fail' || v === 'critical' || v === 'p0') {
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.redFill } };
        cell.font = { bold: true, size: 10, color: { argb: PALETTE.redText }, name: 'Calibri' };
    } else if (v === 'warning' || v === 'high' || v === 'medium' || v === 'p1' || v === 'skipped') {
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.amberFill } };
        cell.font = { bold: true, size: 10, color: { argb: PALETTE.amberText }, name: 'Calibri' };
    } else {
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.skyFill } };
        cell.font = { bold: true, size: 10, color: { argb: PALETTE.skyText }, name: 'Calibri' };
    }
    cell.alignment = { horizontal: 'center', vertical: 'center', wrapText: true };
}

function normalizeCaseRecord(tc, idx) {
    const execMs = Number(tc.executionTimeMs ?? tc.durationMs ?? 0);
    return {
        id: tc.id || `TC-${String(idx + 1).padStart(3, '0')}`,
        module: tc.module || 'General',
        scenario: tc.scenario || tc.title || tc.description || `Test Scenario ${idx + 1}`,
        preconditions: tc.preconditions || 'Environment initialized cleanly via env variables.',
        steps: tc.steps || '1. Initialize context\n2. Execute action\n3. Assert expected outcome',
        expected: tc.expected || tc.expectedResult || 'Operation succeeds cleanly',
        actual: tc.actual || tc.actualResult || tc.expected || 'Verified',
        priority: tc.priority || 'P1',
        status: tc.status || 'Passed',
        executionTime: tc.executionTime || `${execMs} ms`,
        executionTimeMs: Number.isFinite(execMs) ? execMs : 0,
        remarks: tc.remarks || tc.notes || 'Executed automatically via CI/QA runner'
    };
}

/**
 * Builds an enterprise 4-sheet ExcelJS workbook from normalized test case or item rows.
 */
async function buildStandardTestWorkbook({
    outPath,
    title,
    subtitle,
    suiteName = 'QA Automation',
    environmentMeta = [],
    testCases = [],
    extraMetricRows = []
}) {
    const ExcelJS = loadExcelJS();
    const workbook = new ExcelJS.Workbook();
    workbook.creator = 'SecureShield X Enterprise QA & DevSecOps';
    workbook.created = new Date();

    const rows = testCases.map((tc, i) => normalizeCaseRecord(tc, i));
    const total = rows.length;
    const lastRow = 4 + Math.max(total, 1);
    const modules = [...new Set(rows.map((r) => r.module))];

    // ------------------------------------------------------------------------
    // SHEET 1: Detailed Test Cases
    // ------------------------------------------------------------------------
    const s1 = workbook.addWorksheet('Detailed Test Cases', {
        views: [{ state: 'frozen', ySplit: 4 }]
    });
    applyTitleBanner(s1, `${title} — Detailed Test Cases`, subtitle, 'K');

    const headers = [
        'Test Case ID',
        'Module',
        'Scenario',
        'Preconditions',
        'Steps',
        'Expected Result',
        'Actual Result',
        'Priority',
        'Status',
        'Execution Time',
        'Remarks'
    ];
    const hdrRow = s1.getRow(4);
    headers.forEach((h, i) => {
        hdrRow.getCell(i + 1).value = h;
    });
    styleHeaderRow(hdrRow);

    rows.forEach((r, idx) => {
        const excelRow = s1.getRow(5 + idx);
        excelRow.height = 36;
        const vals = [
            r.id,
            r.module,
            r.scenario,
            r.preconditions,
            r.steps,
            r.expected,
            r.actual,
            r.priority,
            r.status,
            r.executionTimeMs,
            r.remarks
        ];
        vals.forEach((val, cIdx) => {
            const cell = excelRow.getCell(cIdx + 1);
            cell.value = val;
            cell.border = borderThin();
            cell.font = { size: 10, color: { argb: PALETTE.textDark }, name: 'Calibri' };
            if (idx % 2 === 1) {
                cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.zebra } };
            }
            if (cIdx === 0 || cIdx === 9) {
                cell.alignment = { horizontal: 'center', vertical: 'center', wrapText: true };
                if (cIdx === 9) cell.numFmt = '0.00" ms"';
            } else if (cIdx === 7 || cIdx === 8) {
                styleBadgeCell(cell, val);
            } else {
                cell.alignment = { horizontal: 'left', vertical: 'center', wrapText: true };
            }
        });
    });

    s1.autoFilter = `A4:K${lastRow}`;
    [16, 28, 36, 28, 36, 34, 34, 12, 12, 16, 32].forEach((w, i) => {
        s1.getColumn(i + 1).width = w;
    });

    // ------------------------------------------------------------------------
    // SHEET 2: Execution Summary
    // ------------------------------------------------------------------------
    const s2 = workbook.addWorksheet('Execution Summary');
    applyTitleBanner(s2, `${title} — Execution Summary`, `${suiteName} | Live Formula Dashboard`, 'G');

    const kpiHeaders = [
        'TOTAL TEST CASES',
        'PASSED',
        'FAILED',
        'SKIPPED',
        'PASS RATE',
        'P0 / CRITICAL',
        'MODULES COVERED'
    ];
    const kpiHdrRow = s2.getRow(4);
    kpiHeaders.forEach((h, i) => {
        const c = kpiHdrRow.getCell(i + 1);
        c.value = h;
        c.font = { bold: true, size: 10, color: { argb: PALETTE.white }, name: 'Calibri' };
        c.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.blueDark } };
        c.alignment = { horizontal: 'center', vertical: 'center', wrapText: true };
        c.border = borderThin();
    });
    kpiHdrRow.height = 24;

    const sheetRef = "'Detailed Test Cases'";
    const kpiValRow = s2.getRow(5);
    kpiValRow.height = 28;
    const kpiFormulas = [
        { formula: `COUNTA(${sheetRef}!A5:A${lastRow})`, numFmt: '0' },
        { formula: `COUNTIF(${sheetRef}!I5:I${lastRow},"Passed")`, numFmt: '0' },
        { formula: `COUNTIF(${sheetRef}!I5:I${lastRow},"Failed")`, numFmt: '0' },
        { formula: `COUNTIF(${sheetRef}!I5:I${lastRow},"Skipped")`, numFmt: '0' },
        { formula: 'IF(A5>0,B5/A5,0)', numFmt: '0.0%' },
        { formula: `COUNTIF(${sheetRef}!H5:H${lastRow},"P0")+COUNTIF(${sheetRef}!H5:H${lastRow},"Critical")`, numFmt: '0' },
        modules.length
    ];
    kpiFormulas.forEach((val, i) => {
        const c = kpiValRow.getCell(i + 1);
        c.value = typeof val === 'object' ? { formula: val.formula } : val;
        if (typeof val === 'object' && val.numFmt) c.numFmt = val.numFmt;
        c.font = { bold: true, size: 14, color: { argb: PALETTE.blueDark }, name: 'Calibri' };
        c.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.blueSoft } };
        c.alignment = { horizontal: 'center', vertical: 'center' };
        c.border = borderThin();
    });

    s2.mergeCells('A7:G7');
    const secHdr = s2.getRow(7);
    secHdr.height = 22;
    secHdr.getCell(1).value = 'MODULE / CATEGORY BREAKDOWN';
    secHdr.getCell(1).font = { bold: true, size: 11, color: { argb: PALETTE.white } };
    secHdr.getCell(1).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.blueDark } };

    const modHdrs = ['Module / Category', 'Total Cases', 'Passed', 'Failed', 'P0 / Critical', 'P1 / High', 'Pass Rate'];
    const modHdrRow = s2.getRow(8);
    modHdrs.forEach((h, i) => {
        modHdrRow.getCell(i + 1).value = h;
    });
    styleHeaderRow(modHdrRow);

    modules.forEach((mod, idx) => {
        const rNum = 9 + idx;
        const r = s2.getRow(rNum);
        r.height = 22;
        const safeMod = mod.replace(/"/g, '""');
        const cells = [
            mod,
            { formula: `COUNTIF(${sheetRef}!B5:B${lastRow},"${safeMod}")` },
            { formula: `COUNTIFS(${sheetRef}!B5:B${lastRow},"${safeMod}",${sheetRef}!I5:I${lastRow},"Passed")` },
            { formula: `COUNTIFS(${sheetRef}!B5:B${lastRow},"${safeMod}",${sheetRef}!I5:I${lastRow},"Failed")` },
            { formula: `COUNTIFS(${sheetRef}!B5:B${lastRow},"${safeMod}",${sheetRef}!H5:H${lastRow},"P0")+COUNTIFS(${sheetRef}!B5:B${lastRow},"${safeMod}",${sheetRef}!H5:H${lastRow},"Critical")` },
            { formula: `COUNTIFS(${sheetRef}!B5:B${lastRow},"${safeMod}",${sheetRef}!H5:H${lastRow},"P1")+COUNTIFS(${sheetRef}!B5:B${lastRow},"${safeMod}",${sheetRef}!H5:H${lastRow},"High")` },
            { formula: `IF(B${rNum}>0,C${rNum}/B${rNum},0)` }
        ];
        cells.forEach((v, cIdx) => {
            const cell = r.getCell(cIdx + 1);
            cell.value = typeof v === 'object' ? { formula: v.formula } : v;
            cell.border = borderThin();
            cell.font = { size: 10, color: { argb: PALETTE.textDark } };
            if (idx % 2 === 1) cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.zebra } };
            cell.alignment = { horizontal: cIdx === 0 ? 'left' : 'center', vertical: 'center' };
            if (cIdx === 6) cell.numFmt = '0.0%';
        });
    });

    const totRowNum = 9 + modules.length;
    const totRow = s2.getRow(totRowNum);
    totRow.height = 24;
    const totCells = [
        'TOTAL',
        { formula: `SUM(B9:B${totRowNum - 1})` },
        { formula: `SUM(C9:C${totRowNum - 1})` },
        { formula: `SUM(D9:D${totRowNum - 1})` },
        { formula: `SUM(E9:E${totRowNum - 1})` },
        { formula: `SUM(F9:F${totRowNum - 1})` },
        { formula: `IF(B${totRowNum}>0,C${totRowNum}/B${totRowNum},0)` }
    ];
    totCells.forEach((v, cIdx) => {
        const cell = totRow.getCell(cIdx + 1);
        cell.value = typeof v === 'object' ? { formula: v.formula } : v;
        cell.border = borderThin();
        cell.font = { bold: true, size: 10, color: { argb: PALETTE.blueDark } };
        cell.fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.blueSoft } };
        cell.alignment = { horizontal: cIdx === 0 ? 'left' : 'center', vertical: 'center' };
        if (cIdx === 6) cell.numFmt = '0.0%';
    });

    let metaRowIdx = totRowNum + 2;
    const allMeta = [
        ['Report Generated At', new Date().toISOString()],
        ['Suite Identifier', suiteName],
        ...environmentMeta,
        ...extraMetricRows
    ];
    s2.mergeCells(`A${metaRowIdx}:G${metaRowIdx}`);
    const mHdr = s2.getRow(metaRowIdx);
    mHdr.height = 22;
    mHdr.getCell(1).value = 'ENVIRONMENT & METRICS METADATA';
    mHdr.getCell(1).font = { bold: true, size: 11, color: { argb: PALETTE.white } };
    mHdr.getCell(1).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.blueDark } };
    allMeta.forEach(([k, v], idx) => {
        const rr = metaRowIdx + 1 + idx;
        s2.mergeCells(`B${rr}:G${rr}`);
        const row = s2.getRow(rr);
        row.height = 20;
        row.getCell(1).value = k;
        row.getCell(1).font = { bold: true, size: 10, color: { argb: PALETTE.textDark } };
        row.getCell(1).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.zebra } };
        row.getCell(1).border = borderThin();
        row.getCell(2).value = String(v);
        row.getCell(2).font = { size: 10, color: { argb: PALETTE.textDark } };
        row.getCell(2).border = borderThin();
    });
    [38, 16, 16, 16, 16, 16, 18].forEach((w, i) => {
        s2.getColumn(i + 1).width = w;
    });

    // ------------------------------------------------------------------------
    // SHEET 3: Charts (Visual Data Series & Proportional Bar Charts)
    // ------------------------------------------------------------------------
    const s3 = workbook.addWorksheet('Charts');
    applyTitleBanner(s3, `${title} — Visual Charts & Series`, 'Formula-Linked Bar & Distribution Series Ready for Dashboard Visualization', 'E');

    const statusHdr = s3.getRow(4);
    ['Status Distribution Series', 'Count', 'Share %', 'Visual Chart Bar', 'Indicator'].forEach((h, i) => {
        statusHdr.getCell(i + 1).value = h;
    });
    styleHeaderRow(statusHdr);

    const statusLabels = ['Passed', 'Failed', 'Skipped', 'Warning'];
    statusLabels.forEach((lbl, idx) => {
        const rn = 5 + idx;
        const r = s3.getRow(rn);
        r.height = 22;
        r.getCell(1).value = lbl;
        r.getCell(2).value = { formula: `'Execution Summary'!${['B', 'C', 'D', 'A'][idx]}5`.replace("'Execution Summary'!A5", `COUNTIF(${sheetRef}!I5:I${lastRow},"Warning")`) };
        if (idx === 3) {
            r.getCell(2).value = { formula: `COUNTIF(${sheetRef}!I5:I${lastRow},"Warning")` };
        }
        r.getCell(3).value = { formula: `IF('Execution Summary'!A5>0,B${rn}/'Execution Summary'!A5,0)` };
        r.getCell(3).numFmt = '0.0%';
        r.getCell(4).value = { formula: `REPT("█",ROUND(C${rn}*24,0))` };
        r.getCell(4).font = {
            bold: true,
            size: 11,
            color: { argb: lbl === 'Passed' ? PALETTE.greenText : lbl === 'Failed' ? PALETTE.redText : PALETTE.amberText }
        };
        r.getCell(5).value = lbl === 'Passed' ? 'PASS' : lbl === 'Failed' ? 'ALERT' : 'INFO';
        for (let c = 1; c <= 5; c++) r.getCell(c).border = borderThin();
    });

    const modChartHdrRow = s3.getRow(11);
    ['Module Execution Series', 'Total', 'Passed', 'Pass Rate', 'Visual Pass Bar Chart'].forEach((h, i) => {
        modChartHdrRow.getCell(i + 1).value = h;
    });
    styleHeaderRow(modChartHdrRow);

    modules.forEach((mod, idx) => {
        const rn = 12 + idx;
        const sumRow = 9 + idx;
        const r = s3.getRow(rn);
        r.height = 22;
        r.getCell(1).value = { formula: `'Execution Summary'!A${sumRow}` };
        r.getCell(2).value = { formula: `'Execution Summary'!B${sumRow}` };
        r.getCell(3).value = { formula: `'Execution Summary'!C${sumRow}` };
        r.getCell(4).value = { formula: `'Execution Summary'!G${sumRow}` };
        r.getCell(4).numFmt = '0.0%';
        r.getCell(5).value = { formula: `REPT("■",ROUND(D${rn}*20,0))` };
        r.getCell(5).font = { bold: true, size: 11, color: { argb: PALETTE.blue } };
        for (let c = 1; c <= 5; c++) r.getCell(c).border = borderThin();
    });
    [36, 14, 14, 14, 34].forEach((w, i) => {
        s3.getColumn(i + 1).width = w;
    });

    // ------------------------------------------------------------------------
    // SHEET 4: Statistics
    // ------------------------------------------------------------------------
    const s4 = workbook.addWorksheet('Statistics');
    applyTitleBanner(s4, `${title} — Execution Statistics`, 'Formula-Computed Latency, Priority & Module Coverage Metrics', 'D');

    const statHdr = s4.getRow(4);
    ['Statistical Metric', 'Formula / Computed Value', 'Unit', 'Benchmark / Notes'].forEach((h, i) => {
        statHdr.getCell(i + 1).value = h;
    });
    styleHeaderRow(statHdr);

    const statsRows = [
        ['Total Executed Cases', { formula: `'Execution Summary'!A5` }, 'cases', 'Count of all test case IDs in workbook', '0'],
        ['Passed Cases', { formula: `'Execution Summary'!B5` }, 'cases', 'Count of Passing outcomes', '0'],
        ['Failed Cases', { formula: `'Execution Summary'!C5` }, 'cases', 'Count of Failing outcomes', '0'],
        ['Overall Pass Rate', { formula: `'Execution Summary'!D5` }, '%', 'Ratio of Passed to Total cases', '0.0%'],
        ['Average Execution Duration', { formula: `AVERAGE(${sheetRef}!J5:J${lastRow})` }, 'ms', 'Mean execution latency per case', '0.00'],
        ['Minimum Execution Duration', { formula: `MIN(${sheetRef}!J5:J${lastRow})` }, 'ms', 'Fastest single case duration', '0.00'],
        ['Maximum Execution Duration', { formula: `MAX(${sheetRef}!J5:J${lastRow})` }, 'ms', 'Slowest single case duration', '0.00'],
        ['Total Cumulative Execution Time', { formula: `SUM(${sheetRef}!J5:J${lastRow})` }, 'ms', 'Aggregate suite runtime across cases', '0.00'],
        ['P0 / Critical Priority Cases', { formula: `'Execution Summary'!F5` }, 'cases', 'Highest-priority release gate tests', '0'],
        ['P1 / High Priority Cases', { formula: `COUNTIF(${sheetRef}!H5:H${lastRow},"P1")+COUNTIF(${sheetRef}!H5:H${lastRow},"High")` }, 'cases', 'Core functional & security tests', '0'],
        ['P2 / Medium Priority Cases', { formula: `COUNTIF(${sheetRef}!H5:H${lastRow},"P2")+COUNTIF(${sheetRef}!H5:H${lastRow},"Medium")` }, 'cases', 'Secondary compatibility & UX checks', '0'],
        ['Distinct Modules Covered', modules.length, 'modules', 'Functional areas verified in suite', '0']
    ];

    statsRows.forEach(([label, val, unit, note, fmt], idx) => {
        const r = s4.getRow(5 + idx);
        r.height = 22;
        r.getCell(1).value = label;
        r.getCell(1).font = { bold: true, size: 10, color: { argb: PALETTE.textDark } };
        r.getCell(2).value = val;
        r.getCell(2).numFmt = fmt;
        r.getCell(2).alignment = { horizontal: 'center', vertical: 'center' };
        r.getCell(2).font = { bold: true, size: 11, color: { argb: PALETTE.blueDark } };
        r.getCell(3).value = unit;
        r.getCell(3).alignment = { horizontal: 'center', vertical: 'center' };
        r.getCell(4).value = note;
        for (let c = 1; c <= 4; c++) {
            r.getCell(c).border = borderThin();
            if (idx % 2 === 1) r.getCell(c).fill = { type: 'pattern', pattern: 'solid', fgColor: { argb: PALETTE.zebra } };
        }
    });
    [36, 24, 14, 48].forEach((w, i) => {
        s4.getColumn(i + 1).width = w;
    });

    fs.mkdirSync(path.dirname(outPath), { recursive: true });
    await workbook.xlsx.writeFile(outPath);
    return { outPath, total, passed: rows.filter((r) => r.status === 'Passed').length, failed: rows.filter((r) => r.status === 'Failed').length };
}

module.exports = {
    loadExcelJS,
    buildStandardTestWorkbook,
    normalizeCaseRecord
};
