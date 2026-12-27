// MÔ PHỎNG phương án WebView trong Chromium máy build (không phải WebView điện thoại, không phải bàn phím thật):
// gõ có vùng soạn qua DevTools (Input.imeSetComposition) trong khi bản cập nhật của "máy kia" đến sau mỗi phím.
// Cần: playwright (đã cài sẵn ở máy build) và bundle đã đóng gói.
import { createRequire } from 'node:module';
import * as Y from 'yjs';

const { chromium } = createRequire(import.meta.url)('playwright');
const b64 = (u) => Buffer.from(u).toString('base64');
const un = (s) => new Uint8Array(Buffer.from(s, 'base64'));

const sequences = {
  'Telex "tiếng"': ['t', 'ti', 'tie', 'tiê', 'tiên', 'tiêng', 'tiếng'],
  'VNI "đường"': ['d', 'đ', 'đu', 'đư', 'đưo', 'đươ', 'đươn', 'đương', 'đường'],
  'Nhật "漢字"': ['k', 'か', 'かn', 'かん', 'かんj', 'かんじ', '漢字'],
};

const browser = await chromium.launch();
// none: máy kia im lặng trong lúc gõ (đối chứng cho cách giả lập); live: chữ đến là áp ngay;
// hold: trang hoãn áp tới khi soạn xong.
for (const [name, steps, mode] of Object.entries(sequences).flatMap(([n, st]) => ['none', 'live', 'hold'].map((m) => [n, st, m]))) {
  const page = await browser.newPage();
  const other = new Y.Doc();
  const fromPage = [];
  await page.exposeFunction('toApp', (s) => fromPage.push(s));
  await page.addInitScript(() => { window.Bridge = { postMessage: (s) => window.toApp(s) }; });
  await page.goto(new URL('./webview/index.html', import.meta.url).href);
  const cdp = await page.context().newCDPSession(page);
  const pull = async () => { await page.waitForTimeout(20); for (const s of fromPage.splice(0)) Y.applyUpdate(other, un(s), 'page'); };
  const push = async (edit) => {
    const sv = Y.encodeStateVector(other);
    edit(other.getText('body'));
    await page.evaluate((s) => window.applyRemote(s), b64(Y.encodeStateAsUpdate(other, sv)));
  };
  await push((t) => t.insert(0, 'gốc:'));
  if (mode === 'hold') {
    await page.evaluate(() => {
      const apply = window.applyRemote;
      const held = [];
      let composing = false;
      window.applyRemote = (s) => (composing ? held.push(s) : apply(s));
      document.addEventListener('compositionstart', () => { composing = true; }, true);
      document.addEventListener('compositionend', () => { composing = false; setTimeout(() => held.splice(0).forEach(apply), 0); }, true);
    });
  }
  await page.click('.ql-editor');
  await page.keyboard.press('End');
  let remote = 0;
  for (const s of steps) {
    await cdp.send('Input.imeSetComposition', { text: s, selectionStart: s.length, selectionEnd: s.length });
    await pull();
    if (mode !== 'none') {
      await push((t) => t.insert(0, '•'));
      remote++;
    }
  }
  await cdp.send('Input.insertText', { text: steps.at(-1) });
  await pull();
  const shown = (await page.locator('.ql-editor').innerText()).replace(/\n$/, '');
  const want = `${'•'.repeat(remote)}gốc:${steps.at(-1)}`;
  console.log(`${name} [${mode}]: ${shown === want ? 'đúng' : 'SAI'} | ô soạn="${shown}" | máy kia="${other.getText('body')}" | mong="${want}"`);
  await page.close();
}

// Độ trễ cầu nối trên máy build: từ lúc app gọi applyRemote tới khi trang xong việc (100 lần).
const page = await browser.newPage();
await page.goto(new URL('./webview/index.html', import.meta.url).href);
const src = new Y.Doc();
const times = [];
for (let i = 0; i < 100; i++) {
  const sv = Y.encodeStateVector(src);
  src.getText('body').insert(src.getText('body').length, 'x');
  const u = b64(Y.encodeStateAsUpdate(src, sv));
  const t = performance.now();
  await page.evaluate((s) => window.applyRemote(s), u);
  times.push(performance.now() - t);
}
times.sort((a, b) => a - b);
console.log(`applyRemote qua DevTools: trung vị ${times[50].toFixed(1)} ms, p95 ${times[95].toFixed(1)} ms`);
await browser.close();
