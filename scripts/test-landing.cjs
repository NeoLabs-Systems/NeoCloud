// Run with Node and Playwright installed in a separate test environment (see docs/landing.md).
const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const http = require('node:http');
const path = require('node:path');
const { chromium } = require('playwright');

const root = path.join(__dirname, '../landing');
const types = { '.html': 'text/html', '.css': 'text/css', '.svg': 'image/svg+xml', '.js': 'text/javascript', '.png': 'image/png', '.woff2': 'font/woff2' };
async function serve(req, res) {
  const url = new URL(req.url, 'http://localhost');
  const pages = url.pathname.startsWith('/NeoCloud/');
  const relative = url.pathname.slice(pages ? '/NeoCloud/'.length : 1) || 'index.html';
  const file = path.resolve(root, relative);
  if (!file.startsWith(root + path.sep)) { res.writeHead(404).end(); return; }
  try {
    let data = await fs.readFile(file);
    if (pages && relative === 'index.html') data = data.toString().split('\n').filter(l => !l.includes('<!-- instance-only -->')).join('\n');
    res.writeHead(200, { 'Content-Type': types[path.extname(file)] || 'application/octet-stream' }).end(data);
  } catch { res.writeHead(404).end(); }
}

async function run() {
  const server = http.createServer((req, res) => void serve(req, res));
  await new Promise(resolve => server.listen(0, '127.0.0.1', resolve));
  const origin = 'http://127.0.0.1:' + server.address().port;
  let browser;
  try {
    browser = await chromium.launch({ executablePath: process.env.CHROMIUM || undefined });
    for (const [width, height, pages, reducedMotion, js] of [
      [1440, 900, false, 'no-preference', true],
      [390, 844, true, 'no-preference', true],
      [320, 700, true, 'reduce', true],
      [375, 700, false, 'reduce', false],
    ]) {
      const ctx = await browser.newContext({ viewport: { width, height }, hasTouch: width < 500, colorScheme: width === 1440 || width === 320 ? 'dark' : 'light', reducedMotion, javaScriptEnabled: js });
      try {
        const page = await ctx.newPage();
        const errors = [];
        const dark = width === 1440 || width === 320;
        if (width === 390) {
          const cdp = await ctx.newCDPSession(page);
          await cdp.send('Emulation.setCPUThrottlingRate', { rate: 4 });
          await cdp.send('Network.enable');
          await cdp.send('Network.emulateNetworkConditions', {
            offline: false, latency: 120, downloadThroughput: 200000, uploadThroughput: 90000
          });
        }
        page.on('pageerror', err => errors.push(err.message));
        page.on('response', r => { if (r.status() >= 400) errors.push(r.status() + ' ' + r.url()); });
        const base = origin + (pages ? '/NeoCloud/' : '/');
        await page.goto(base);
        await page.evaluate(() => document.fonts.ready);
        assert.equal(await page.evaluate(() => getComputedStyle(document.documentElement).backgroundColor), dark ? 'rgb(14, 21, 17)' : 'rgb(244, 241, 232)');
        assert.equal(await page.getByRole('heading', { level: 1 }).count(), 1);
        assert.equal(await page.getByRole('link', {name:'Open app'}).count(), pages ? 0 : 1);
        assert.equal(await page.locator('.s1').isVisible(), true);
        assert.equal(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth), true, 'horizontal overflow at ' + width);
        if (js) {
          const notice = page.getByRole('button', {name:'Got it'});
          await notice.click();
        }
        await page.locator('label[for=protect]').click();
        assert.equal(await page.locator('.s2').isVisible(), true);
        if (width === 390) {
          const gaps = await page.evaluate(() => new Promise(resolve => {
            const times = [];
            function sample(t) {
              times.push(t);
              if (times.length === 2) document.querySelector('label[for=recover]').click();
              if (times.length < 24) requestAnimationFrame(sample);
              else resolve(times.slice(1).map((v,i) => v - times[i]).sort((a,b) => a-b));
            }
            requestAnimationFrame(sample);
          }));
          console.log('emulated mobile transition: median', gaps[11].toFixed(1), 'ms; maximum', gaps.at(-1).toFixed(1), 'ms');
          await page.locator('label[for=protect]').click();
        }
        assert.equal(await page.locator('.s1').isVisible(), false);
        await page.locator('#protect').focus();
        await page.keyboard.press('ArrowRight');
        assert.equal(await page.locator('#recover').isChecked(), true);
        assert.equal(await page.locator('.s3').isVisible(), true);
        if (reducedMotion === 'reduce') {
          assert.equal(await page.locator('.sheet').evaluate(e => getComputedStyle(e).transitionDuration), '0s');
          assert.equal(await page.locator('.s3 p').evaluate(e => getComputedStyle(e).animationName), 'none');
        }
        assert.equal(await page.getByRole('link', {name:'Downloads', exact:true}).evaluate(a => a.href), base + 'downloads.html');
        for (const id of ['why','how','backups','security','download']) assert.equal(await page.locator('#'+id).count(), 1);
        assert.deepEqual(errors, []);
        const timing = await page.evaluate(() => ({
          loadMs: Math.round(performance.getEntriesByType('navigation')[0].loadEventEnd),
          bytes: [...performance.getEntriesByType('navigation'), ...performance.getEntriesByType('resource')].reduce((n,r) => n + r.encodedBodySize, 0)
        }));
        console.log(width + 'px', reducedMotion, 'JS=' + js, timing);
      } finally { await ctx.close(); }
    }
  } finally { if (browser) await browser.close(); await new Promise(resolve => server.close(resolve)); }
}
run().catch(err => { console.error(err); process.exitCode = 1; });
