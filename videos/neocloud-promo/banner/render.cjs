// Renders banner.html to the README banner (2560×1280 JPEG):
//   node videos/neocloud-promo/banner/render.cjs .github/banner.jpg
// Uses Playwright's cached headless Chromium directly, like the other NeoLabs
// banners, and macOS `sips` for the JPEG.
const { execFileSync } = require('child_process');
const fs = require('fs');
const os = require('os');
const path = require('path');

const out = path.resolve(process.argv[2] || '.github/banner.jpg');
const cache = path.join(os.homedir(), 'Library/Caches/ms-playwright');
const shell = fs.readdirSync(cache).filter((name) => name.startsWith('chromium_headless_shell-')).sort().pop();
const chrome = path.join(cache, shell, 'chrome-headless-shell-mac-arm64', 'chrome-headless-shell');
const png = path.join(os.tmpdir(), `neocloud-banner-${process.pid}.png`);
execFileSync(chrome, [
  '--headless', '--hide-scrollbars', '--allow-file-access-from-files',
  '--window-size=2000,1000', '--force-device-scale-factor=1.28', '--virtual-time-budget=2000',
  `--screenshot=${png}`, `file://${path.join(__dirname, 'banner.html')}`,
], { stdio: 'ignore' });
execFileSync('sips', ['-s', 'format', 'jpeg', '-s', 'formatOptions', '92', png, '--out', out], { stdio: 'ignore' });
fs.rmSync(png, { force: true });
console.log(out);
