/* Pure platform/asset matching used by the download centre and its tests. */
(function () {
  'use strict';
  function identify({ userAgent = '', platform = '', maxTouchPoints = 0 }, hints = {}) {
    const evidence = (userAgent + ' ' + platform).toLowerCase();
    let os = '', distro = '';
    if (evidence.includes('android')) os = 'android';
    else if (/iphone|ipad|ipod/.test(evidence) || (/mac/.test(evidence) && maxTouchPoints > 1)) os = 'ios';
    else if (/mac|darwin/.test(evidence)) os = 'macos';
    else if (/windows|win32|win64/.test(evidence)) os = 'windows';
    else if (/linux|x11/.test(evidence)) os = 'linux';
    // MacIntel and the "Intel Mac OS X" UA also occur on Apple Silicon.
    // Prefer deliberate uncertainty over GPU fingerprinting or a wrong installer.
    let arch = '';
    if (hints.architecture) {
      if (hints.bitness === '64') {
        if (/^(arm|arm64|aarch64)$/i.test(hints.architecture)) arch = 'arm64';
        if (/^(x86|x86_64|amd64|x64)$/i.test(hints.architecture)) arch = 'x64';
      } else if (!hints.bitness && /^(arm64|aarch64)$/i.test(hints.architecture)) arch = 'arm64';
    } else if (/aarch64|arm64/.test(evidence)) arch = 'arm64';
    else if (os !== 'macos' && /x86_64|amd64|win64|wow64|\bx64\b/.test(evidence)) arch = 'x64';
    if (os === 'linux') {
      if (/ubuntu|debian/.test(evidence)) distro = 'deb';
      else if (/\barch(?: linux)?\b/.test(evidence)) distro = 'arch';
    }
    const label = {android:'Android', ios:'iOS', macos:'macOS', windows:'Windows', linux:'Linux'}[os] || '';
    return { os, arch, distro, label: arch && os !== 'android' ? label + ' · ' + arch : label };
  }

  function recommend(items, client) {
    const compatible = items.filter(item => item.platform === client.os &&
      (item.arch === 'any' || item.arch === 'universal' || (client.arch && item.arch === client.arch)));
    if (client.os === 'linux' && client.distro) {
      const ext = client.distro === 'deb' ? /\.deb$/i : /\.pkg\.tar\./i;
      const native = compatible.find(item => ext.test(item.asset.name));
      if (native) return native;
    }
    return compatible[0] || null;
  }

  const api = { identify, recommend };
  if (typeof module !== 'undefined' && module.exports) module.exports = api;
  else window.NeoCloudDownloadPlatform = api;
})();
