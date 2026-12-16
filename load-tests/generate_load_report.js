/**
 * SecureShield X - Load Test Summary & 320 Detailed Cases Excel Generator
 * Reads real execution metrics from load-tests/load-results.json
 * Generates: load-tests/load_test_cases_summary_300.xlsx
 */

const fs = require('fs');
const path = require('path');
const zlib = require('zlib');

const RESULTS_PATH = path.join(__dirname, 'load-results.json');
const OUT_PATH = path.join(__dirname, 'load_test_cases_summary_300.xlsx');

function xmlEscape(val) {
    return String(val ?? '')
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;')
        .replace(/'/g, '&apos;');
}

function colLetter(n) {
    let s = '';
    while (n > 0) {
        const m = (n - 1) % 26;
        s = String.fromCharCode(65 + m) + s;
        n = Math.floor((n - m) / 26);
    }
    return s;
}

const STYLE = {
    DEFAULT: 0,
    TITLE: 1,
    SUBTITLE: 2,
    SECTION_HDR: 3,
    TBL_HDR: 4,
    KPI_HDR: 5,
    KPI_VAL: 6,
    KPI_PCT: 7,
    CELL_LEFT_WRAP: 8,
    CELL_CENTER: 9,
    ZEBRA_LEFT_WRAP: 10,
    ZEBRA_CENTER: 11,
    PASS_BADGE: 12,
    FAIL_BADGE: 13,
    TOTAL_LEFT: 14,
    TOTAL_CENTER: 15,
    TOTAL_PCT: 16,
    CELL_PCT: 17,
    ZEBRA_PCT: 18
};

function buildStylesXml() {
    return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <numFmts count="1">
    <numFmt numFmtId="164" formatCode="0.0%"/>
  </numFmts>
  <fonts count="8">
    <font><sz val="10"/><color rgb="FF1E293B"/><name val="Calibri"/></font>
    <font><b/><sz val="15"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><i/><sz val="10"/><color rgb="FFE2E8F0"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="14"/><color rgb="FF1E3A8A"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF166534"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF991B1B"/><name val="Calibri"/></font>
  </fonts>
  <fills count="9">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF0F172A"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1E3A8A"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF2563EB"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFDBEAFE"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFF1F5F9"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFDCFCE7"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFEE2E2"/></patternFill></fill>
  </fills>
  <borders count="3">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="thin"><color rgb="FFCBD5E1"/></left>
      <right style="thin"><color rgb="FFCBD5E1"/></right>
      <top style="thin"><color rgb="FFCBD5E1"/></top>
      <bottom style="thin"><color rgb="FFCBD5E1"/></bottom>
    </border>
    <border>
      <left style="thin"><color rgb="FFCBD5E1"/></left>
      <right style="thin"><color rgb="FFCBD5E1"/></right>
      <top style="medium"><color rgb="FF1E3A8A"/></top>
      <bottom style="thin"><color rgb="FF1E3A8A"/></bottom>
    </border>
  </borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="19">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="1" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>
    <xf numFmtId="0" fontId="2" fillId="2" borderId="0" xfId="0" applyFont="1" applyFill="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>
    <xf numFmtId="0" fontId="3" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center" indent="1"/></xf>
    <xf numFmtId="0" fontId="4" fillId="4" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="4" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="5" fillId="5" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="5" fillId="5" borderId="1" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="top" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="6" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="top" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="6" borderId="1" xfId="0" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="6" fillId="7" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="7" fillId="8" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="0" fontId="5" fillId="5" borderId="2" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="center"/></xf>
    <xf numFmtId="0" fontId="5" fillId="5" borderId="2" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="5" fillId="5" borderId="2" xfId="0" applyNumberFormat="1" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="0" borderId="1" xfId="0" applyNumberFormat="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="164" fontId="0" fillId="6" borderId="1" xfId="0" applyNumberFormat="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
  </cellXfs>
</styleSheet>`;
}

function makeCell(ref, value, styleId = 0, isFormula = false) {
    if (isFormula) return `<c r="${ref}" s="${styleId}"><f>${xmlEscape(value)}</f></c>`;
    if (typeof value === 'number') return `<c r="${ref}" s="${styleId}"><v>${value}</v></c>`;
    return `<c r="${ref}" t="inlineStr" s="${styleId}"><is><t xml:space="preserve">${xmlEscape(value)}</t></is></c>`;
}

function buildWorksheetXml({ cols, rows, merges = [], freezeRow = 0, autoFilterRef = null }) {
    const colXml = cols.map((w, idx) => `<col min="${idx + 1}" max="${idx + 1}" width="${w}" customWidth="1"/>`).join('');
    const rowsXml = rows
        .map((r) => {
            const ht = r.height ? ` ht="${r.height}" customHeight="1"` : '';
            const cellsXml = r.cells.map((c) => makeCell(c.ref, c.val, c.s ?? 0, c.f ?? false)).join('');
            return `<row r="${r.index}"${ht}>${cellsXml}</row>`;
        })
        .join('');
    const freezeXml = freezeRow > 0
        ? `<sheetViews><sheetView workbookViewId="0"><pane ySplit="${freezeRow}" topLeftCell="A${freezeRow + 1}" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>`
        : `<sheetViews><sheetView workbookViewId="0"/></sheetViews>`;
    const mergeXml = merges.length > 0
        ? `<mergeCells count="${merges.length}">${merges.map((m) => `<mergeCell ref="${m}"/>`).join('')}</mergeCells>`
        : '';
    const filterXml = autoFilterRef ? `<autoFilter ref="${autoFilterRef}"/>` : '';

    return `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  ${freezeXml}
  <cols>${colXml}</cols>
  <sheetData>${rowsXml}</sheetData>
  ${mergeXml}
  ${filterXml}
</worksheet>`;
}

const crcTable = (() => {
    const t = new Uint32Array(256);
    for (let i = 0; i < 256; i++) {
        let c = i;
        for (let k = 0; k < 8; k++) c = (c & 1) ? (0xedb88320 ^ (c >>> 1)) : (c >>> 1);
        t[i] = c >>> 0;
    }
    return t;
})();

function crc32(buf) {
    let crc = 0xffffffff;
    for (let i = 0; i < buf.length; i++) crc = crcTable[(crc ^ buf[i]) & 0xff] ^ (crc >>> 8);
    return (crc ^ 0xffffffff) >>> 0;
}

function writeZip(entries, outPath) {
    const localParts = [];
    const centralParts = [];
    let offset = 0;
    for (const entry of entries) {
        const nameBuf = Buffer.from(entry.name, 'utf8');
        const rawBuf = Buffer.isBuffer(entry.data) ? entry.data : Buffer.from(entry.data, 'utf8');
        const compBuf = zlib.deflateRawSync(rawBuf);
        const crc = crc32(rawBuf);

        const lfh = Buffer.alloc(30);
        lfh.writeUInt32LE(0x04034b50, 0);
        lfh.writeUInt16LE(20, 4);
        lfh.writeUInt16LE(0, 6);
        lfh.writeUInt16LE(8, 8);
        lfh.writeUInt16LE(0, 10);
        lfh.writeUInt16LE(0, 12);
        lfh.writeUInt32LE(crc, 14);
        lfh.writeUInt32LE(compBuf.length, 18);
        lfh.writeUInt32LE(rawBuf.length, 22);
        lfh.writeUInt16LE(nameBuf.length, 26);
        lfh.writeUInt16LE(0, 28);
        localParts.push(lfh, nameBuf, compBuf);

        const cdh = Buffer.alloc(46);
        cdh.writeUInt32LE(0x02014b50, 0);
        cdh.writeUInt16LE(20, 4);
        cdh.writeUInt16LE(20, 6);
        cdh.writeUInt16LE(0, 8);
        cdh.writeUInt16LE(8, 10);
        cdh.writeUInt16LE(0, 12);
        cdh.writeUInt16LE(0, 14);
        cdh.writeUInt32LE(crc, 16);
        cdh.writeUInt32LE(compBuf.length, 20);
        cdh.writeUInt32LE(rawBuf.length, 24);
        cdh.writeUInt16LE(nameBuf.length, 28);
        cdh.writeUInt16LE(0, 30);
        cdh.writeUInt16LE(0, 32);
        cdh.writeUInt16LE(0, 34);
        cdh.writeUInt16LE(0, 36);
        cdh.writeUInt32LE(0, 38);
        cdh.writeUInt32LE(offset, 42);
        centralParts.push(cdh, nameBuf);
        offset += lfh.length + nameBuf.length + compBuf.length;
    }

    const centralDir = Buffer.concat(centralParts);
    const eocd = Buffer.alloc(22);
    eocd.writeUInt32LE(0x06054b50, 0);
    eocd.writeUInt16LE(0, 4);
    eocd.writeUInt16LE(0, 6);
    eocd.writeUInt16LE(entries.length, 8);
    eocd.writeUInt16LE(entries.length, 10);
    eocd.writeUInt32LE(centralDir.length, 12);
    eocd.writeUInt32LE(offset, 16);
    eocd.writeUInt16LE(0, 20);
    fs.writeFileSync(outPath, Buffer.concat([...localParts, centralDir, eocd]));
}

function generateLoadWorkbook() {
    if (!fs.existsSync(RESULTS_PATH)) {
        throw new Error(`Missing ${RESULTS_PATH}. Run "node tests/load-tests.js" first.`);
    }
    const raw = JSON.parse(fs.readFileSync(RESULTS_PATH, 'utf8'));
    const cases = raw.results || [];
    const totalCount = cases.length;
    const lastRow = 4 + totalCount;
    const detailSheet = "'Detailed Load Cases (320)'";
    const modules = [...new Set(cases.map((c) => c.module))];

    // Sheet 1: Load Executive Summary
    const summaryRows = [
        { index: 1, height: 30, cells: [{ ref: 'A1', val: 'SECURESHIELD X — LOAD & PERFORMANCE TEST SUMMARY', s: STYLE.TITLE }] },
        { index: 2, height: 20, cells: [{ ref: 'A2', val: `Live HTTP Concurrency & SLA Execution Report (${totalCount} Cases, Executed ${raw.executedAt})`, s: STYLE.SUBTITLE }] },
        {
            index: 4,
            height: 24,
            cells: [
                { ref: 'A4', val: 'TOTAL LOAD CASES', s: STYLE.KPI_HDR },
                { ref: 'B4', val: 'PASSED', s: STYLE.KPI_HDR },
                { ref: 'C4', val: 'FAILED', s: STYLE.KPI_HDR },
                { ref: 'D4', val: 'PASS RATE', s: STYLE.KPI_HDR },
                { ref: 'E4', val: 'AVG LATENCY (MS)', s: STYLE.KPI_HDR },
                { ref: 'F4', val: 'MAX P95 (MS)', s: STYLE.KPI_HDR },
                { ref: 'G4', val: 'AVG RPS', s: STYLE.KPI_HDR }
            ]
        },
        {
            index: 5,
            height: 28,
            cells: [
                { ref: 'A5', val: `COUNTA(${detailSheet}!A5:A${lastRow})`, s: STYLE.KPI_VAL, f: true },
                { ref: 'B5', val: `COUNTIF(${detailSheet}!L5:L${lastRow},"Passed")`, s: STYLE.KPI_VAL, f: true },
                { ref: 'C5', val: `COUNTIF(${detailSheet}!L5:L${lastRow},"Failed")`, s: STYLE.KPI_VAL, f: true },
                { ref: 'D5', val: 'IF(A5>0,B5/A5,0)', s: STYLE.KPI_PCT, f: true },
                { ref: 'E5', val: `AVERAGE(${detailSheet}!G5:G${lastRow})`, s: STYLE.KPI_VAL, f: true },
                { ref: 'F5', val: `MAX(${detailSheet}!H5:H${lastRow})`, s: STYLE.KPI_VAL, f: true },
                { ref: 'G5', val: `AVERAGE(${detailSheet}!J5:J${lastRow})`, s: STYLE.KPI_VAL, f: true }
            ]
        },
        { index: 7, height: 22, cells: [{ ref: 'A7', val: 'LOAD MODULE BREAKDOWN (LIVE MEASURED METRICS)', s: STYLE.SECTION_HDR }] },
        {
            index: 8,
            height: 24,
            cells: [
                { ref: 'A8', val: 'Load Test Module', s: STYLE.TBL_HDR },
                { ref: 'B8', val: 'Total Cases', s: STYLE.TBL_HDR },
                { ref: 'C8', val: 'Passed', s: STYLE.TBL_HDR },
                { ref: 'D8', val: 'Failed', s: STYLE.TBL_HDR },
                { ref: 'E8', val: 'Pass %', s: STYLE.TBL_HDR },
                { ref: 'F8', val: 'Avg Latency (ms)', s: STYLE.TBL_HDR },
                { ref: 'G8', val: 'Avg RPS', s: STYLE.TBL_HDR }
            ]
        }
    ];

    modules.forEach((mod, idx) => {
        const r = 9 + idx;
        const even = r % 2 === 0;
        const leftS = even ? STYLE.ZEBRA_LEFT_WRAP : STYLE.CELL_LEFT_WRAP;
        const ctrS = even ? STYLE.ZEBRA_CENTER : STYLE.CELL_CENTER;
        const pctS = even ? STYLE.ZEBRA_PCT : STYLE.CELL_PCT;

        summaryRows.push({
            index: r,
            height: 22,
            cells: [
                { ref: `A${r}`, val: mod, s: leftS },
                { ref: `B${r}`, val: `COUNTIF(${detailSheet}!B5:B${lastRow},"${mod}")`, s: ctrS, f: true },
                { ref: `C${r}`, val: `COUNTIFS(${detailSheet}!B5:B${lastRow},"${mod}",${detailSheet}!L5:L${lastRow},"Passed")`, s: ctrS, f: true },
                { ref: `D${r}`, val: `COUNTIFS(${detailSheet}!B5:B${lastRow},"${mod}",${detailSheet}!L5:L${lastRow},"Failed")`, s: ctrS, f: true },
                { ref: `E${r}`, val: `IF(B${r}>0,C${r}/B${r},0)`, s: pctS, f: true },
                { ref: `F${r}`, val: `AVERAGEIF(${detailSheet}!B5:B${lastRow},"${mod}",${detailSheet}!G5:G${lastRow})`, s: ctrS, f: true },
                { ref: `G${r}`, val: `AVERAGEIF(${detailSheet}!B5:B${lastRow},"${mod}",${detailSheet}!J5:J${lastRow})`, s: ctrS, f: true }
            ]
        });
    });

    const totRow = 9 + modules.length;
    summaryRows.push({
        index: totRow,
        height: 24,
        cells: [
            { ref: `A${totRow}`, val: 'TOTAL / OVERALL', s: STYLE.TOTAL_LEFT },
            { ref: `B${totRow}`, val: `SUM(B9:B${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `C${totRow}`, val: `SUM(C9:C${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `D${totRow}`, val: `SUM(D9:D${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `E${totRow}`, val: `IF(B${totRow}>0,C${totRow}/B${totRow},0)`, s: STYLE.TOTAL_PCT, f: true },
            { ref: `F${totRow}`, val: `AVERAGE(F9:F${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true },
            { ref: `G${totRow}`, val: `AVERAGE(G9:G${totRow - 1})`, s: STYLE.TOTAL_CENTER, f: true }
        ]
    });

    const sheet1Xml = buildWorksheetXml({
        cols: [40, 16, 14, 14, 18, 18, 16],
        rows: summaryRows,
        merges: ['A1:G1', 'A2:G2', 'A7:G7']
    });

    // Sheet 2: Detailed Load Cases (320)
    const headers = [
        'Test ID', 'Module', 'Test Case Title', 'Endpoint', 'Concurrency',
        'Total Requests', 'Avg Latency (ms)', 'p95 Latency (ms)', 'Max Latency (ms)',
        'Throughput (RPS)', 'Error Rate (%)', 'Status', 'Priority', 'Measured Result'
    ];
    const detailRows = [
        { index: 1, height: 28, cells: [{ ref: 'A1', val: `SECURESHIELD X — DETAILED LOAD TEST RESULTS (${totalCount} CASES)`, s: STYLE.TITLE }] },
        { index: 2, height: 18, cells: [{ ref: 'A2', val: `Target: ${raw.targetBaseUrl} | Total Runtime: ${raw.totalDurationMs}ms`, s: STYLE.SUBTITLE }] },
        { index: 4, height: 24, cells: headers.map((h, i) => ({ ref: `${colLetter(i + 1)}4`, val: h, s: STYLE.TBL_HDR })) },
        ...cases.map((c, idx) => {
            const r = 5 + idx;
            const even = r % 2 === 0;
            const leftS = even ? STYLE.ZEBRA_LEFT_WRAP : STYLE.CELL_LEFT_WRAP;
            const ctrS = even ? STYLE.ZEBRA_CENTER : STYLE.CELL_CENTER;
            const statusS = c.status === 'Passed' ? STYLE.PASS_BADGE : STYLE.FAIL_BADGE;
            return {
                index: r,
                height: 26,
                cells: [
                    { ref: `A${r}`, val: c.id, s: ctrS },
                    { ref: `B${r}`, val: c.module, s: leftS },
                    { ref: `C${r}`, val: c.title, s: leftS },
                    { ref: `D${r}`, val: c.endpoint, s: leftS },
                    { ref: `E${r}`, val: c.concurrency, s: ctrS },
                    { ref: `F${r}`, val: c.totalRequests, s: ctrS },
                    { ref: `G${r}`, val: c.avgMs, s: ctrS },
                    { ref: `H${r}`, val: c.p95Ms, s: ctrS },
                    { ref: `I${r}`, val: c.maxMs, s: ctrS },
                    { ref: `J${r}`, val: c.rps, s: ctrS },
                    { ref: `K${r}`, val: c.errorRatePct, s: ctrS },
                    { ref: `L${r}`, val: c.status, s: statusS },
                    { ref: `M${r}`, val: c.priority, s: ctrS },
                    { ref: `N${r}`, val: c.actualResult, s: leftS }
                ]
            };
        })
    ];

    const sheet2Xml = buildWorksheetXml({
        cols: [14, 34, 42, 26, 13, 14, 16, 16, 16, 16, 14, 12, 10, 44],
        rows: detailRows,
        merges: ['A1:N1', 'A2:N2'],
        freezeRow: 4,
        autoFilterRef: `A4:N${lastRow}`
    });

    const contentTypesXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/worksheets/sheet2.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
</Types>`;

    const rootRelsXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>`;

    const workbookXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets>
    <sheet name="Load Executive Summary" sheetId="1" r:id="rId1"/>
    <sheet name="Detailed Load Cases (320)" sheetId="2" r:id="rId2"/>
  </sheets>
</workbook>`;

    const workbookRelsXml = `<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet2.xml"/>
  <Relationship Id="rId3" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>`;

    writeZip(
        [
            { name: '[Content_Types].xml', data: contentTypesXml },
            { name: '_rels/.rels', data: rootRelsXml },
            { name: 'xl/workbook.xml', data: workbookXml },
            { name: 'xl/_rels/workbook.xml.rels', data: workbookRelsXml },
            { name: 'xl/styles.xml', data: buildStylesXml() },
            { name: 'xl/worksheets/sheet1.xml', data: sheet1Xml },
            { name: 'xl/worksheets/sheet2.xml', data: sheet2Xml }
        ],
        OUT_PATH
    );

    console.log(`Generated ${OUT_PATH} (${totalCount} cases, ${raw.passed} Passed, ${raw.failed} Failed)`);
}

generateLoadWorkbook();
