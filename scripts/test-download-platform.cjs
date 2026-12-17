const { test } = require('node:test');
const assert = require('node:assert/strict');
const { identify, recommend } = require('../landing/js/download-platform');
const item = (platform, arch, name) => ({ platform, arch, asset: {name} });

test('ARM Linux never gets the x86 AppImage or a wrong-architecture distribution package', () => {
  const linux = identify({userAgent:'Mozilla Linux aarch64 Ubuntu'});
  const wrong = item('linux','x64','app.deb'), right = item('linux','arm64','lite-arm64');
  assert.equal(recommend([wrong], linux), null);
  assert.equal(recommend([wrong,right], linux), right);
  assert.equal(identify({userAgent:'Linux aarch64'}).distro, '');
});
test('unknown Mac CPU still gets a universal build but never a guessed architecture', () => {
  const mac = identify({userAgent:'Intel Mac OS X',platform:'MacIntel'});
  assert.equal(mac.arch, '');
  assert.equal(recommend([item('macos','arm64','server')],mac), null);
  const dmg = item('macos','universal','application.dmg');
  assert.equal(recommend([dmg],mac), dmg);
});
test('hints override UA, unsupported 32-bit and iPadOS are not treated as desktop 64-bit', () => {
  const win = {userAgent:'Windows NT 10.0; Win64; x64'};
  assert.equal(identify(win,{architecture:'arm',bitness:'64'}).arch,'arm64');
  assert.equal(identify(win,{architecture:'x86',bitness:'32'}).arch,'');
  assert.equal(identify({platform:'MacIntel',maxTouchPoints:5}).os,'ios');
});
test('platform-independent mobile asset does not need architecture detection', () => {
  const apk = item('android','any','mobile.apk');
  assert.equal(recommend([apk],identify({userAgent:'Linux; Android'})),apk);
});
