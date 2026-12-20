/* The files on the home page: photos, papers and plans, all drawn here. */
(function () {
  'use strict';
  const TAU = Math.PI * 2;
  const rnd = (n) => { const x = Math.sin(n * 127.1 + 11.7) * 43758.5453; return x - Math.floor(x); };
  const SKY = [
    ['#e8b777', '#d98e66', '#6d5a63', '#3b4048', '#22282d'], // dawn
    ['#a9c3bf', '#d6d9c4', '#7c9a7e', '#4d7358', '#28483a'], // day
    ['#33405a', '#8a6472', '#3d4257', '#272d3f', '#171c29'], // dusk
    ['#dfe3dd', '#c5d0cf', '#93a7aa', '#65808a', '#3b5560'], // winter
  ];
  const fill = (c, style, x, y, w, h) => { c.fillStyle = style; c.fillRect(x, y, w, h); };
  function grad(c, h, a, b) { const g = c.createLinearGradient(0, 0, 0, h); g.addColorStop(0, a); g.addColorStop(1, b); return g; }
  function disc(c, x, y, r, style) { c.fillStyle = style; c.beginPath(); c.arc(x, y, r, 0, TAU); c.fill(); }
  function path(c, pts, style) { c.fillStyle = style; c.beginPath(); pts.forEach(([x, y], i) => (i ? c.lineTo(x, y) : c.moveTo(x, y))); c.closePath(); c.fill(); }
  function ridge(c, w, h, y, amp, seed, style) {
    const pts = [[0, h]];
    for (let i = 0; i <= 40; i++) { const u = i / 40; pts.push([u * w, y - amp * (Math.sin(u * 5 + seed) * .5 + Math.sin(u * 11 + seed * 2.3) * .28 + Math.sin(u * 23 + seed * 4.1) * .1)]); }
    pts.push([w, h]); path(c, pts, style);
  }
  function pine(c, x, y, s, style) { for (let k = 0; k < 3; k++) path(c, [[x, y - s * (1 - k * .24)], [x - s * (.17 + k * .07), y - s * (.5 - k * .24)], [x + s * (.17 + k * .07), y - s * (.5 - k * .24)]], style); }

  const P = {
    hills(c, w, h, n) {
      const s = SKY[n % 4]; fill(c, grad(c, h * .75, s[0], s[1]), 0, 0, w, h);
      disc(c, w * (.25 + rnd(n) * .5), h * .34, Math.min(w, h) * .1, n % 4 === 2 ? '#f2e3c0' : '#fff3d6');
      ridge(c, w, h, h * .55, h * .16, n + 1, s[2]); ridge(c, w, h, h * .7, h * .13, n + 3, s[3]); ridge(c, w, h, h * .86, h * .08, n + 5, s[4]);
      for (let i = 0; i < 9; i++) pine(c, w * rnd(i + n * 9), h * (.93 + rnd(i) * .1), h * (.14 + rnd(i + 4) * .1), s[4]);
    },
    sea(c, w, h, n) {
      const warm = n % 2; fill(c, grad(c, h * .5, warm ? '#e9a66b' : '#9dbcc2', warm ? '#f3d7a1' : '#dfe6d8'), 0, 0, w, h * .52);
      disc(c, w * .64, h * .43, Math.min(w, h) * .12, '#fff1cf');
      fill(c, grad(c, h, warm ? '#8a6158' : '#4d7c86', warm ? '#2f3440' : '#1f4450'), 0, h * .5, w, h * .5);
      c.fillStyle = 'rgba(255,241,207,.5)'; for (let i = 0; i < 26; i++) { const y = h * (.52 + i / 26 * .42), l = w * (.05 + rnd(i + n) * .12); c.fillRect(w * .64 - l / 2 + (rnd(i * 3) - .5) * w * .08, y, l, h * .006); }
      const x = w * .28, y = h * .58, s = Math.min(w, h) * .2;
      path(c, [[x, y - s], [x, y - s * .12], [x + s * .5, y - s * .12]], '#f6efdd'); path(c, [[x - s * .06, y - s * .8], [x - s * .06, y - s * .12], [x - s * .4, y - s * .12]], '#e1b052');
      path(c, [[x - s * .5, y - s * .06], [x + s * .55, y - s * .06], [x + s * .34, y + s * .1], [x - s * .34, y + s * .1]], '#2b2a2a');
    },
    city(c, w, h, n) {
      fill(c, grad(c, h, '#1b2336', '#5b4a5c'), 0, 0, w, h); disc(c, w * .78, h * .2, Math.min(w, h) * .07, '#f2e3c0');
      for (let layer = 0; layer < 2; layer++) for (let i = 0, x = -5; x < w; i++) {
        const bw = w * (.1 + rnd(i + n + layer * 7) * .09), bh = h * (layer ? .22 : .38) + h * rnd(i * 3 + n + layer) * .28; fill(c, layer ? '#11161f' : '#262c3d', x, h - bh, bw, bh);
        const g = Math.max(4, w / 46); for (let a = x + g * .8; a < x + bw - g; a += g * 1.5) for (let b = h - bh + g; b < h - g; b += g * 1.7) if (rnd(a * 7 + b) > .6) fill(c, rnd(a + b) > .3 ? '#e1b052' : '#f3dfae', a, b, g * .7, g * .85);
        x += bw + w * .008;
      }
    },
    people(c, w, h, n) {
      fill(c, grad(c, h, '#c9d3bd', '#e9dcb9'), 0, 0, w, h); ridge(c, w, h, h * .72, h * .08, n, '#8ba57f'); fill(c, '#6f8d69', 0, h * .8, w, h * .2);
      const m = Math.min(w, h), who = [[.24, 1, '#b5574b', '#e7bd98', '#3a2a22'], [.43, 1.1, '#2f5a56', '#c98f68', '#1f1a18'], [.62, .66, '#e1b052', '#e7bd98', '#7a4a2a'], [.78, .94, '#5a6a8c', '#8a5a3f', '#17120f']];
      who.forEach(([x, s, shirt, skin, hair]) => {
        const y = h * 1.02, t = m * .62 * s, r = t * .13; x *= w;
        c.fillStyle = shirt; c.beginPath(); c.ellipse(x, y, t * .2, t * .66, 0, Math.PI, TAU); c.fill();
        fill(c, skin, x - r * .35, y - t * .76, r * .7, t * .14); disc(c, x, y - t * .84, r * 1.08, hair); disc(c, x, y - t * .81, r * .92, skin);
        c.strokeStyle = '#3a2a22'; c.lineWidth = r * .12; c.lineCap = 'round'; c.beginPath(); c.arc(x, y - t * .79, r * .4, .3, Math.PI - .3); c.stroke(); disc(c, x - r * .34, y - t * .85, r * .09, '#2a201a'); disc(c, x + r * .34, y - t * .85, r * .09, '#2a201a');
      });
    },
    cat(c, w, h) {
      fill(c, '#d9c9a5', 0, 0, w, h); const m = Math.min(w, h), x = w * .5, y = h * .86; fill(c, '#8fb3b5', w * .12, h * .08, w * .76, h * .7);
      disc(c, w * .72, h * .24, m * .08, '#fff1cf'); ridge(c, w, h * .78, h * .6, h * .08, 2, '#6f8d69'); fill(c, '#f1e7d0', w * .49, h * .08, w * .025, h * .7); fill(c, '#efe4cb', 0, h * .78, w, h * .22); fill(c, '#c9b68d', 0, h * .78, w, h * .02);
      c.fillStyle = '#2e2b2a'; c.beginPath(); c.ellipse(x, y - m * .17, m * .17, m * .24, 0, 0, TAU); c.fill(); disc(c, x, y - m * .43, m * .12, '#2e2b2a');
      path(c, [[x - m * .115, y - m * .45], [x - m * .1, y - m * .6], [x - m * .02, y - m * .53]], '#2e2b2a'); path(c, [[x + m * .115, y - m * .45], [x + m * .1, y - m * .6], [x + m * .02, y - m * .53]], '#2e2b2a');
      c.strokeStyle = '#2e2b2a'; c.lineWidth = m * .045; c.lineCap = 'round'; c.beginPath(); c.moveTo(x + m * .13, y); c.bezierCurveTo(x + m * .42, y + m * .02, x + m * .36, y - m * .22, x + m * .27, y - m * .16); c.stroke();
      disc(c, x - m * .045, y - m * .44, m * .02, '#e1b052'); disc(c, x + m * .045, y - m * .44, m * .02, '#e1b052');
    },
    cake(c, w, h) {
      fill(c, grad(c, h, '#3a2b33', '#6a4440'), 0, 0, w, h); const m = Math.min(w, h), x = w / 2, y = h * .8, a = m * .36;
      for (let i = 0; i < 18; i++) disc(c, w * rnd(i), h * rnd(i + 30) * .6, m * (.02 + rnd(i + 9) * .035), 'rgba(241,200,120,.16)');
      c.fillStyle = '#efe4cb'; c.beginPath(); c.ellipse(x, y, a * 1.3, a * .24, 0, 0, TAU); c.fill();
      [['#c9786a', a, 0, .42], ['#f1e3c6', a, .34, .12], ['#a85a50', a * .68, .46, .36], ['#f1e3c6', a * .68, .76, .1]].forEach(([s, r, up, t]) => { c.fillStyle = s; c.beginPath(); c.ellipse(x, y - a * up, r, r * .2, 0, 0, Math.PI); c.lineTo(x - r, y - a * (up + t)); c.ellipse(x, y - a * (up + t), r, r * .2, 0, Math.PI, TAU); c.fill(); });
      for (let i = 0; i < 5; i++) { const cx = x + (i - 2) * a * .26, t = y - a * .88; fill(c, '#8fb3b5', cx - a * .025, t - a * .3, a * .05, a * .32); disc(c, cx, t - a * .38, a * .16, 'rgba(241,190,100,.25)'); c.fillStyle = '#ffdf96'; c.beginPath(); c.ellipse(cx, t - a * .38, a * .035, a * .075, 0, 0, TAU); c.fill(); }
    },
    leaves(c, w, h, n) {
      fill(c, n % 2 ? '#e9dfc5' : '#1f3a30', 0, 0, w, h); const tones = n % 2 ? ['#54794f', '#7f9c6c', '#b07d2b'] : ['#5f8a64', '#8fb08a', '#d7c17f'];
      for (let i = 0; i < 9; i++) { c.save(); c.translate(w * (rnd(i + n) * 1.1 - .05), h * (rnd(i + n + 20) * 1.1 - .05)); c.rotate(rnd(i + 40) * TAU); const l = Math.min(w, h) * (.3 + rnd(i + 8) * .3); c.fillStyle = tones[i % 3]; c.beginPath(); c.moveTo(0, 0); c.quadraticCurveTo(l * .5, -l * .34, l, 0); c.quadraticCurveTo(l * .5, l * .34, 0, 0); c.fill(); c.strokeStyle = 'rgba(20,30,20,.28)'; c.lineWidth = l * .014; c.beginPath(); c.moveTo(0, 0); c.lineTo(l, 0); for (let k = 1; k < 6; k++) { c.moveTo(l * k / 6, 0); c.lineTo(l * (k / 6 + .1), l * .11); c.moveTo(l * k / 6, 0); c.lineTo(l * (k / 6 + .1), -l * .11); } c.stroke(); c.restore(); }
    },
    paper(c, w, h, n) {
      fill(c, '#f3eee0', 0, 0, w, h); const u = w / 100, title = ['Rental contract', 'Insurance 2026', 'School report', 'Invoice 0417'][n % 4];
      c.fillStyle = '#22271f'; c.font = `500 ${u * 8}px Geist, sans-serif`; c.textBaseline = 'top'; c.fillText(title, u * 11, u * 12);
      c.fillStyle = 'rgba(34,39,31,.26)'; let y = u * 30; for (let i = 0; y < h - u * 34; i++, y += u * 5.6) { if (i % 6 === 5) continue; c.fillRect(u * 11, y, u * (i % 6 === 4 ? 40 : 70 + rnd(i + n) * 8), u * 1.7); }
      const sy = h - u * 20; c.strokeStyle = '#2d4a75'; c.lineWidth = u * .9; c.lineCap = 'round'; c.beginPath(); c.moveTo(u * 52, sy); for (let i = 0; i < 7; i++) c.quadraticCurveTo(u * (54 + i * 5), sy - u * (4 + rnd(i + n) * 10), u * (56 + i * 5), sy + u * (rnd(i + 5) * 4 - 1)); c.stroke(); fill(c, 'rgba(34,39,31,.5)', u * 50, sy + u * 5, u * 39, u * .5);
    },
    sheet(c, w, h, n) {
      fill(c, '#fbf8ef', 0, 0, w, h); const u = w / 100; c.fillStyle = '#22271f'; c.font = `500 ${u * 7}px Geist, sans-serif`; c.textBaseline = 'top'; c.fillText('Household, 2026', u * 8, u * 9);
      for (let i = 0; i < 6; i++) { const bh = h * (.14 + rnd(i + n) * .3); c.fillStyle = i === 4 ? '#b07d2b' : '#7f9c6c'; c.fillRect(u * (10 + i * 14), h * .64 - bh, u * 9, bh); }
      c.strokeStyle = 'rgba(34,39,31,.16)'; c.lineWidth = u * .4; c.beginPath(); for (let y = h * .64; y < h; y += u * 7) { c.moveTo(u * 8, y); c.lineTo(u * 92, y); } for (let x = 8; x <= 92; x += 21) { c.moveTo(u * x, h * .64); c.lineTo(u * x, h); } c.stroke();
    },
    plan(c, w, h) {
      fill(c, '#24414d', 0, 0, w, h); const m = Math.min(w, h), x = w * .12, y = h * .14, a = w * .76, b = h * .72; c.strokeStyle = 'rgba(222,233,228,.12)'; c.lineWidth = 1; c.beginPath(); for (let i = 0; i < w; i += m / 14) { c.moveTo(i, 0); c.lineTo(i, h); } for (let i = 0; i < h; i += m / 14) { c.moveTo(0, i); c.lineTo(w, i); } c.stroke();
      c.strokeStyle = '#e3ece6'; c.lineWidth = m * .016; c.strokeRect(x, y, a, b); c.beginPath(); c.moveTo(x + a * .55, y); c.lineTo(x + a * .55, y + b * .34); c.moveTo(x + a * .55, y + b * .55); c.lineTo(x + a * .55, y + b); c.moveTo(x, y + b * .6); c.lineTo(x + a * .2, y + b * .6); c.moveTo(x + a * .4, y + b * .6); c.lineTo(x + a, y + b * .6); c.stroke();
      c.lineWidth = m * .006; c.beginPath(); c.arc(x + a * .2, y + b * .6, a * .2, 0, Math.PI / 2); c.moveTo(x + a * .55, y + b * .55); c.arc(x + a * .55, y + b * .34, b * .21, Math.PI / 2, 0, true); c.stroke(); c.strokeRect(x + a * .07, y + b * .1, a * .28, b * .3); c.strokeRect(x + a * .64, y + b * .7, a * .28, b * .2);
      c.fillStyle = '#e1b052'; c.font = `400 ${m * .05}px Geist, sans-serif`; c.textBaseline = 'top'; c.fillText('Kitchen', x + a * .64, y + b * .08);
    },
    note(c, w, h, n) {
      fill(c, n % 2 ? '#e7c574' : '#f3eee0', 0, 0, w, h); const u = w / 100, lines = n % 2 ? ['Milk', 'Candles', 'Call grandma', 'Train 14:20'] : ["Grandma's dumplings", '500 g potatoes', '2 eggs', 'a little nutmeg', 'Do not rush it.'];
      c.fillStyle = '#2a2a22'; c.textBaseline = 'top'; lines.forEach((t, i) => { c.font = `${!i && !(n % 2) ? 500 : 400} ${u * (n % 2 ? 10 : 7.6)}px Geist, sans-serif`; c.fillText(t, u * 10, u * (12 + i * (n % 2 ? 17 : 13.5))); });
    },
    map(c, w, h, n) {
      fill(c, '#dfe0c8', 0, 0, w, h); const m = Math.min(w, h); c.strokeStyle = '#9fbfc2'; c.lineWidth = m * .13; c.lineCap = 'round'; c.beginPath(); c.moveTo(-20, h * .3); c.bezierCurveTo(w * .3, h * .1, w * .5, h * .7, w + 20, h * .5); c.stroke();
      c.strokeStyle = '#fbf8ef'; for (let i = 0; i < 9; i++) { c.lineWidth = m * (i % 3 ? .014 : .032); c.beginPath(); const v = rnd(i + n) * 1.2 - .1, z = rnd(i + n + 9) * 1.2 - .1; if (i % 2) { c.moveTo(w * v, -5); c.lineTo(w * z, h + 5); } else { c.moveTo(-5, h * v); c.lineTo(w + 5, h * z); } c.stroke(); }
      c.strokeStyle = '#ae473c'; c.lineWidth = m * .022; c.setLineDash([m * .05, m * .04]); c.beginPath(); c.moveTo(w * .16, h * .84); c.bezierCurveTo(w * .3, h * .5, w * .6, h * .9, w * .76, h * .26); c.stroke(); c.setLineDash([]); disc(c, w * .76, h * .26, m * .045, '#ae473c'); disc(c, w * .76, h * .26, m * .018, '#fbf8ef');
    },
    song(c, w, h, n) {
      fill(c, ['#8c4a3f', '#2f5a56'][n % 2], 0, 0, w, h); const m = Math.min(w, h), x = w / 2, y = h * .46; disc(c, x, y, m * .34, '#191b1a'); c.strokeStyle = 'rgba(255,255,255,.1)'; c.lineWidth = 1.2; for (let r = .16; r < .34; r += .025) { c.beginPath(); c.arc(x, y, m * r, 0, TAU); c.stroke(); } disc(c, x, y, m * .11, '#e1b052'); disc(c, x, y, m * .015, '#191b1a');
      c.fillStyle = '#f3eee0'; for (let i = 0; i < 34; i++) { const t = h * .02 + h * .07 * rnd(i + n); c.fillRect(w * (.14 + i / 34 * .72), h * .91 - t / 2, w * .009, t); }
    },
    video(c, w, h, n) { P.sea(c, w, h, n + 1); fill(c, 'rgba(10,14,12,.3)', 0, 0, w, h); const r = Math.min(w, h) * .13; disc(c, w / 2, h / 2, r, 'rgba(250,247,238,.94)'); path(c, [[w / 2 - r * .3, h / 2 - r * .45], [w / 2 - r * .3, h / 2 + r * .45], [w / 2 + r * .5, h / 2]], '#1c2117'); fill(c, 'rgba(255,255,255,.35)', w * .07, h * .91, w * .86, 3); fill(c, '#e1b052', w * .07, h * .91, w * .36, 3); },
  };
  const ORDER = [['hills', 0, .7], ['paper', 0, 1.3], ['people', 1, .74], ['cat', 0, 1.05], ['sea', 1, .68], ['note', 1, .8], ['plan', 0, .9], ['leaves', 0, 1.2], ['city', 0, .8], ['cake', 0, 1], ['sheet', 0, .9], ['hills', 3, 1.1], ['song', 0, 1], ['map', 0, .85], ['video', 1, .62], ['note', 0, 1], ['hills', 2, .72], ['paper', 1, 1.3], ['leaves', 1, .8], ['sea', 0, 1.1], ['people', 4, .74], ['city', 3, 1.15], ['song', 1, 1], ['hills', 1, .7], ['paper', 3, 1.25], ['map', 5, 1]];

  function draw(c, name, n, x, y, w, h) { c.save(); c.translate(x, y); c.beginPath(); c.rect(0, 0, w, h); c.clip(); P[name](c, w, h, n); c.restore(); }
  function picture(name, n, w, h) { const el = document.createElement('canvas'); el.width = w; el.height = h; draw(el.getContext('2d'), name, n, 0, 0, w, h); return el; }
  // all files side by side, in columns, edge to edge
  function wall(w, h, scale) {
    const el = document.createElement('canvas'); el.width = Math.round(w * scale); el.height = Math.round(h * scale);
    const c = el.getContext('2d'); c.scale(scale, scale); c.fillStyle = '#0b100d'; c.fillRect(0, 0, w, h);
    const cols = Math.max(2, Math.round(w / (w < 900 ? 170 : 240))), cw = w / cols, gap = w < 900 ? 4 : 6; let i = 0;
    for (let k = 0; k < cols; k++) for (let y = -cw * (.1 + rnd(k + 2) * .5); y < h;) { const [name, n, r] = ORDER[i++ % ORDER.length], ph = cw * r; draw(c, name, n, k * cw + gap / 2, y + gap / 2, cw - gap, ph - gap); y += ph; }
    return el;
  }
  window.NeoPictures = { picture, wall };
})();
