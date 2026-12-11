// Checks text editing and the Download button in Chromium.
// Usage: serve docs/ (python3 -m http.server 8791 --directory docs), then: node tests/browser-test.mjs http://localhost:8791/
// Needs the playwright package. Set CHROME_PATH to use a specific Chromium.
import { chromium } from 'playwright';
const b = await chromium.launch(process.env.CHROME_PATH ? { executablePath: process.env.CHROME_PATH } : {});
const pg = await b.newPage({ viewport: { width: 1280, height: 900 } }); const errs = []; pg.on('pageerror', e => errs.push(e.message));
await pg.goto(process.argv[2]); await pg.click('#bSample'); await pg.waitForSelector('.run', { state: 'attached' }); await pg.waitForTimeout(400);
const ed = async (i, fn) => { await pg.keyboard.press('Escape'); await pg.evaluate(() => setTool('edit')); await pg.locator('.run').nth(i).click(); await pg.waitForTimeout(200); await fn(); await pg.waitForTimeout(150); const t = await pg.evaluate(() => document.activeElement.textContent); await pg.mouse.click(5, 450); return t; };
const r1 = await ed(5, () => pg.keyboard.type('Tickets cost 5 pounds each.'));
const r2 = await ed(6, async () => { await pg.keyboard.press('ArrowRight'); await pg.keyboard.type(' Thanks!'); });
const r3 = await ed(4, async () => { await pg.keyboard.press('ArrowLeft'); await pg.keyboard.type('NEW: '); });
const r4 = await ed(3, async () => { await pg.keyboard.press('Backspace'); await pg.keyboard.type('Hi'); });
const bytes = await pg.evaluate(async () => { const { bytes, lost } = await window.pdfEditorBuild(); const d = await pdfjsLib.getDocument({ data: bytes.slice(), isEvalSupported: false }).promise; const t = await (await d.getPage(1)).getTextContent(); return { size: bytes.length, lost, text: t.items.map(i => i.str).filter(x => /Tickets cost|Thanks!|NEW:|^Hi$/.test(x)) }; });
const [d] = await Promise.all([pg.waitForEvent('download'), pg.click('#bSave')]); const fp = (await import('os')).tmpdir() + '/pdf-editor-test.pdf'; await d.saveAs(fp); const fs = await import('fs');
console.log(JSON.stringify({ r1, r2, r3, r4, bytes, download: d.suggestedFilename(), dlSize: fs.statSync(fp).size, errs }, null, 1)); await b.close();
