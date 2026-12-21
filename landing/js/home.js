/* NeoCloud landing page: without the key every file is noise.
   Uses anime.js v4 (MIT) for tweens and text splitting; the pictures come from pictures.js. */
(function () {
  'use strict';
  const A = window.anime;
  if (!A || !window.NeoPictures) {
    document.documentElement.classList.add('rm');
    document.querySelectorAll('[data-odo]').forEach((el) => { el.textContent = el.dataset.odo; });
    return;
  }
  const E = A.eases;
  const $ = (s, r = document) => r.querySelector(s);
  const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));
  const clamp = (v, a, b) => Math.min(b, Math.max(a, v));
  const lerp = (a, b, t) => a + (b - a) * t;
  // progress of p inside [a, b], optionally eased
  const seg = (p, a, b, ease) => { const t = clamp((p - a) / (b - a), 0, 1); return ease ? ease(t) : t; };
  const rnd = (n) => { const x = Math.sin(n * 127.1 + 11.7) * 43758.5453; return x - Math.floor(x); }; // always the same for the same n
  const reduced = matchMedia('(prefers-reduced-motion: reduce)').matches;
  if (reduced) document.documentElement.classList.add('rm');

  /* ---------- colours: the canvases read the same tokens as the CSS ---------- */
  const lightMq = matchMedia('(prefers-color-scheme: light)');
  const T = {};
  function readTheme() {
    const cs = getComputedStyle(document.documentElement);
    const rgb = (n) => cs.getPropertyValue(n).trim().split(/\s+/).join(',');
    const gold = rgb('--gold-rgb');
    T.ink = `rgb(${rgb('--ink-rgb')})`; T.gold = `rgb(${gold})`;
    const vec = (n) => cs.getPropertyValue(n).trim().split(/\s+/).map((v) => v / 255), css = (n) => cs.getPropertyValue(n).trim();
    T.inkV = vec('--ink-rgb'); T.goldV = vec('--gold-rgb'); T.bgV = vec('--bg-rgb'); T.light = lightMq.matches;
    T.card = css('--card'); T.card2 = css('--card2'); T.rust = css('--rust'); T.line2 = `rgba(${rgb('--ink-rgb')},.2)`;
    T.side1 = T.light ? '#d9d3c0' : '#202a22'; T.side2 = T.light ? '#c6bfa8' : '#161e18';
  }
  readTheme();

  function board(id) {
    const el = $(id), cx = el.getContext('2d'), b = { el, cx, w: 0, h: 0, dpr: 1 };
    b.fit = () => { b.dpr = Math.min(devicePixelRatio || 1, 2); b.w = el.clientWidth; b.h = el.clientHeight; el.width = b.w * b.dpr; el.height = b.h * b.dpr; };
    b.clear = () => { cx.setTransform(b.dpr, 0, 0, b.dpr, 0, 0); cx.globalAlpha = 1; cx.clearRect(0, 0, b.w, b.h); };
    b.fit();
    return b;
  }

  /* =============== HERO ===============
     A wall of files. Every block is noise, and turns into picture inside the ring. */
  const VERT = 'attribute vec2 a;void main(){gl_Position=vec4(a,0.,1.);}';
  const FRAG = `precision highp float;
uniform vec2 res, wall; uniform vec4 rect; uniform vec3 ring, bg, ink, gold; uniform vec4 pulse, words;
uniform float hush, dpr, cell, t, shut, born, round, light; uniform sampler2D tex;
float hash(vec2 p){ p = fract(p * vec2(.1031, .1030) + vec2(.11, .37)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.y * 17.); }
void main(){
  vec2 p = vec2(gl_FragCoord.x, res.y - gl_FragCoord.y) / dpr;
  vec2 hs = rect.zw * .5, e = abs(p - rect.xy - hs) - hs + round;
  float edge = length(max(e, 0.)) + min(max(e.x, e.y), 0.) - round;
  if (edge > .5) { gl_FragColor = vec4(0.); return; }
  vec2 q = (p - rect.xy) / rect.zw * wall, c = floor(q / cell), f = fract(q / cell) - .5, m = (c + .5) * cell;
  float h = hash(c), h2 = hash(c + 71.3);
  float d = distance(m, ring.xy) / ring.z;
  float o = 1. - smoothstep(.74, 1.1, d + (h - .5) * .26);
  float wv = abs(distance(m, pulse.xy) - pulse.z);
  o = max(o, (1. - smoothstep(10., 110., wv + h * 50.)) * pulse.w);
  o *= 1. - smoothstep(h * .75, h * .75 + .25, shut);
  vec2 off = (vec2(h, h2) - .5) * 2. * (1. - o) * (1. - o) * cell * 12.;
  vec3 pic = texture2D(tex, clamp((q + off) / wall, 0., 1.)).rgb;
  float beat = t * (.25 + h * .9) + h2 * 9., k = floor(beat);
  float v = mix(hash(c + k * 3.7), hash(c + (k + 1.) * 3.7), smoothstep(.6, 1., fract(beat)));
  float size = mix(.06 + .34 * v, .5, smoothstep(.05, .6, o));
  float aa = rect.z / wall.x * cell * dpr; aa = 1. / aa;
  float inside = 1. - smoothstep(size - aa, size + aa, max(abs(f.x), abs(f.y)));
  if (size > .495) inside = 1.;
  // the blocks make room for the headline
  vec2 wd = max(abs(m - words.xy - words.zw * .5) - words.zw * .5, 0.);
  float room = mix(1., smoothstep(32., 130., length(wd) + (h - .5) * 60.), hush);
  size *= room;
  vec3 noise = mix(bg, ink, .08 + (.42 + light * .1) * v * v);
  if (h2 > .972) noise = mix(bg, gold, .35 + .6 * v);
  float rim = exp(-pow((d - .98) * 7., 2.)) * (1. - shut) * step(d, 3.);
  noise = mix(noise, gold, rim * .55);
  vec3 col = mix(noise, pic, smoothstep(.2, .62, o));
  inside *= step(.03, room);
  inside *= smoothstep(0., .12, born * 1.5 - h * .5 - m.x / wall.x * .5);
  gl_FragColor = vec4(mix(bg, col, inside), 1.) * (1. - smoothstep(-.5, .5, edge));
}`;
  const heroEl = $('#hero'), heroUI = $('#hero-ui'), keepH = $('#keep-h'), wallEl = $('#wall'), ringEl = $('#ring'), dial = $('#dial'), boxEl = $('#box');
  const gl = wallEl.getContext('webgl', { alpha: true, antialias: false, powerPreference: 'low-power' });
  const U = {}, pointer = { x: 0, y: 0, on: false }, ring = { x: innerWidth * .5, y: innerHeight * .5, turn: 0 }, pulse = { x: 0, y: 0, t: 9 };
  let heroP = 0, clock = 0, born = 0, firstDraw = 0, W = innerWidth, H = innerHeight, glDpr = 1;
  if (gl) {
    const prog = gl.createProgram();
    [[gl.VERTEX_SHADER, VERT], [gl.FRAGMENT_SHADER, FRAG]].forEach(([type, code]) => { const s = gl.createShader(type); gl.shaderSource(s, code); gl.compileShader(s); gl.attachShader(prog, s); });
    gl.linkProgram(prog); gl.useProgram(prog);
    gl.bindBuffer(gl.ARRAY_BUFFER, gl.createBuffer()); gl.bufferData(gl.ARRAY_BUFFER, new Float32Array([-1, -1, 3, -1, -1, 3]), gl.STATIC_DRAW);
    const a = gl.getAttribLocation(prog, 'a'); gl.enableVertexAttribArray(a); gl.vertexAttribPointer(a, 2, gl.FLOAT, false, 0, 0);
    ['res', 'wall', 'rect', 'ring', 'bg', 'ink', 'gold', 'pulse', 'words', 'hush', 'dpr', 'cell', 't', 'shut', 'born', 'round', 'light'].forEach((n) => { U[n] = gl.getUniformLocation(prog, n); });
    gl.bindTexture(gl.TEXTURE_2D, gl.createTexture());
    [[gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE], [gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE], [gl.TEXTURE_MIN_FILTER, gl.LINEAR], [gl.TEXTURE_MAG_FILTER, gl.LINEAR]].forEach(([k, v]) => gl.texParameteri(gl.TEXTURE_2D, k, v));
  }
  let wallFor = '', words = [0, 0, 0, 0];
  const heroH = $('#hero-h');
  function layoutHero() {
    W = wallEl.clientWidth; H = wallEl.clientHeight; glDpr = Math.min(devicePixelRatio || 1, 1.75);
    words = [heroH.offsetLeft, heroH.offsetTop, heroH.offsetWidth, heroH.offsetHeight];
    const key = W + 'x' + H;
    if (key !== wallFor) {
      wallFor = key;
      const img = window.NeoPictures.wall(W, H, Math.min(glDpr, 2600 / Math.max(W, H)));
      if (gl) gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGB, gl.RGB, gl.UNSIGNED_BYTE, img);
      else wallEl.parentElement.style.background = `url(${img.toDataURL('image/jpeg', .8)}) center / cover`;
    }
    wallEl.width = W * glDpr; wallEl.height = H * glDpr;
  }
  const radius = () => Math.min(W, H) * (W < 900 ? .36 : .29);
  // where the closed box stands once the wall has shrunk into it
  function boxRect() {
    const small = W < 900, bw = small ? W * .5 : Math.min(W * .4, 580), bh = bw * H / W, side = Math.max(20, (W - 1240) / 2 + 32);
    return small ? [(W - bw) / 2, H * .6 - bh / 2, bw, bh] : [W - side - bw, (H - bh) / 2 + 20, bw, bh];
  }
  function drawHero(dt) {
    const p = heroP, b = boxRect(), k = seg(p, .42, .66, E.inOutCubic), grow = seg(p, .03, .36, E.inOutCubic);
    clock += dt; pulse.t += dt; firstDraw = firstDraw || performance.now(); born = reduced ? 1 : Math.min(1, (performance.now() - firstDraw) / 1800);
    const r = lerp(radius(), Math.hypot(W, H) * 1.5, grow), px = ring.x, py = ring.y;
    const restX = W < 900 ? .5 : .64, restY = W < 900 ? .38 : .43; // beside the headline, not on it
    const free = !pointer.on || p > .03;
    const wx = free ? W * (restX + .2 * Math.sin(clock * .42)) : pointer.x, wy = free ? H * (restY + .08 * Math.sin(clock * .63 + 1)) : pointer.y;
    if (reduced) { ring.x = W * restX; ring.y = H * restY; } else { const f = Math.min(1, dt * (free ? 1.6 : 8)); ring.x += (wx - px) * f; ring.y += (wy - py) * f; }
    ring.turn += dt * 10 + (ring.x - px + ring.y - py) * .28; // it turns like a combination lock
    ringEl.style.width = ringEl.style.height = r * 2.2 + 'px';
    ringEl.style.transform = `translate(${ring.x - r * 1.1}px,${ring.y - r * 1.1}px)`;
    ringEl.style.opacity = grow > .85 ? 0 : seg(born, .5, 1); dial.setAttribute('transform', `rotate(${ring.turn})`);
    boxEl.style.width = b[2] + 28 + 'px'; boxEl.style.height = b[3] + 28 + 'px'; boxEl.style.transform = `translate(${b[0] - 14}px,${b[1] - 14}px)`; boxEl.style.opacity = seg(p, .62, .7);
    if (!gl) return;
    gl.viewport(0, 0, wallEl.width, wallEl.height); gl.clearColor(0, 0, 0, 0); gl.clear(gl.COLOR_BUFFER_BIT);
    gl.uniform2f(U.res, wallEl.width, wallEl.height); gl.uniform2f(U.wall, W, H);
    gl.uniform4f(U.rect, lerp(0, b[0], k), lerp(0, b[1], k), lerp(W, b[2], k), lerp(H, b[3], k));
    gl.uniform3f(U.ring, ring.x, ring.y, r); gl.uniform3fv(U.bg, T.bgV); gl.uniform3fv(U.ink, T.inkV); gl.uniform3fv(U.gold, T.goldV);
    gl.uniform4f(U.pulse, pulse.x, pulse.y, pulse.t * 1100, pulse.t < 2 && p < .05 ? Math.max(0, 1 - pulse.t / 1.6) : 0);
    gl.uniform4f(U.words, ...words); gl.uniform1f(U.hush, 1 - seg(p, .02, .12)); gl.uniform1f(U.dpr, glDpr); gl.uniform1f(U.cell, W < 900 ? 13 : 18); gl.uniform1f(U.t, clock); gl.uniform1f(U.shut, seg(p, .46, .62)); gl.uniform1f(U.born, born);
    gl.uniform1f(U.round, k * (W < 900 ? 14 : 22)); gl.uniform1f(U.light, T.light ? 1 : 0);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
  }
  function renderHero() {
    heroP += (progressOf(heroEl) - heroP) * .14;
    const u = seg(heroP, .02, .12);
    heroUI.style.opacity = 1 - u; heroUI.style.transform = `translateY(${-u * 80}px)`; heroUI.style.visibility = u < 1 ? 'visible' : 'hidden';
    const k = seg(heroP, .62, .76, E.outCubic);
    keepH.style.opacity = k; keepH.style.transform = `translateY(${lerp(40, 0, k)}px)`;
  }
  const pin = $('.hero-pin');
  // a click sends the key through the whole wall
  pin.addEventListener('pointerdown', (e) => { if (!e.target.closest('a')) Object.assign(pulse, { x: e.clientX, y: e.clientY, t: 0 }); });
  pin.addEventListener('pointermove', (e) => { if (e.pointerType === 'mouse') Object.assign(pointer, { x: e.clientX, y: e.clientY, on: true }); }, { passive: true });
  pin.addEventListener('pointerleave', () => { pointer.on = false; });

  /* =============== SCROLL SCENES =============== */
  function progressOf(el) {
    const r = el.getBoundingClientRect(), total = r.height - innerHeight;
    return total > 0 ? clamp(-r.top / total, 0, 1) : 1;
  }
  const onScreen = (el) => { const r = el.getBoundingClientRect(); return r.bottom > -50 && r.top < innerHeight + 50; };
  const scenes = $$('[data-scene]').map((el) => ({ el, name: el.dataset.scene, cur: 0, last: -1, caps: $$('.caps li', el), bar: $('[data-bar]', el) }));
  const sceneOf = (name) => scenes.find((s) => s.name === name);
  function caps(s, p, cuts) {
    let idx = 0; cuts.forEach((c, i) => { if (p >= c) idx = i + 1; });
    s.caps.forEach((li, i) => li.classList.toggle('on', i === idx));
    if (s.bar) s.bar.style.transform = 'scaleX(' + p + ')';
  }

  /* ---- the statement: words light up as you scroll ---- */
  const sayEl = $('#say'), sayActions = $('#say-actions'), introEl = $('#intro'), sayWords = [];
  (function wrap(node) {
    Array.from(node.childNodes).forEach((n) => {
      if (n.nodeType !== 3) { wrap(n); return; }
      const f = document.createDocumentFragment();
      n.textContent.split(/(\s+)/).forEach((t) => {
        if (!t.trim()) { f.append(t); return; }
        const w = document.createElement('span'); w.textContent = t; sayWords.push(w); f.append(w);
      });
      n.replaceWith(f);
    });
  })(sayEl);
  function renderSay(p) {
    sayWords.forEach((w, i) => { const a = .12 + i / sayWords.length * .5; w.style.opacity = lerp(.14, 1, seg(p, a, a + .06)); });
    const b = seg(p, .64, .74, E.outCubic);
    sayActions.style.opacity = b; sayActions.style.transform = `translateY(${lerp(16, 0, b)}px)`; sayActions.style.visibility = b > 0 ? 'visible' : 'hidden';
  }
  function introProgress() {
    const r = introEl.getBoundingClientRect(), lead = innerHeight * .6;
    return clamp((lead - r.top) / (r.height - innerHeight + lead), 0, 1);
  }
  if (!reduced) $('#down').addEventListener('click', (e) => { e.preventDefault(); scrollTo({ top: (heroEl.offsetHeight - innerHeight) * .8, behavior: 'smooth' }); });


  /* ---- one file becomes 48 locked pieces ---- */
  const lock = board('#lock-cv'), photo = window.NeoPictures.picture('people', 1, 960, 720);
  let seals = [];
  function makeSeals() {
    seals = Array.from({ length: 8 }, (_, n) => {
      const el = document.createElement('canvas'), c = el.getContext('2d'); el.width = el.height = 96; c.fillStyle = T.card; c.fillRect(0, 0, 96, 96);
      for (let i = 0; i < 36; i++) { const v = rnd(i + n * 50), s = 3 + v * 9; c.globalAlpha = .12 + v * v * .6; c.fillStyle = rnd(i * 7 + n) > .95 ? T.gold : T.ink; c.fillRect((i % 6 + .5) * 16 - s / 2, (Math.floor(i / 6) + .5) * 16 - s / 2, s, s); }
      return el;
    });
  }
  const pieces = Array.from({ length: 48 }, (_, i) => ({ i, cx: i % 8, cy: Math.floor(i / 8), r: rnd(i + 3), tx: i % 4, ty: Math.floor(i / 4) % 4, layer: Math.floor(i / 16) }));
  function quad(c, pts) { c.beginPath(); pts.forEach(([x, y], k) => (k ? c.lineTo(x, y) : c.moveTo(x, y))); c.closePath(); }
  function drawLock() {
    const { cx, w, h, dpr } = lock, p = sceneOf('lock').cur; lock.clear();
    const tilt = seg(p, .15, .3, E.inOutCubic), apart = seg(p, .14, .28, E.outCubic), st = seg(p, .56, .74, E.inOutCubic), bad = seg(p, .82, .9, E.outBack(1.4));
    const flat = Math.min(w / 8.2, h / 6.6), iso = Math.min(w / 13.6, h / 8.6), tight = Math.min(w / 9, h / 6.6), S = lerp(lerp(flat, iso, tilt), tight, st);
    const ex = [lerp(S, S * .8, tilt), S * .44 * tilt], ey = [-S * .8 * tilt, lerp(S, S * .44, tilt)], up = S * tilt;
    const ox = w / 2, oy = h * lerp(.5, .56, st);
    const at = (x, y, z) => [ox + x * ex[0] + y * ey[0], oy + x * ex[1] + y * ey[1] - z * up];
    const plate = seg(p, .54, .64, E.outCubic);
    if (plate > 0) { // the disk it is written to
      const a = 2.7, z = -.16; cx.globalAlpha = plate; cx.lineWidth = 1.5; cx.lineJoin = 'round';
      const top = [at(-a, -a, z), at(a, -a, z), at(a, a, z), at(-a, a, z)], low = [at(a, -a, z - .5), at(a, a, z - .5), at(-a, a, z - .5)];
      cx.fillStyle = T.card2; cx.strokeStyle = T.line2; quad(cx, [top[0], top[1], low[0], low[1], low[2], top[3]]); cx.fill(); cx.stroke(); quad(cx, top); cx.stroke();
      cx.beginPath(); cx.moveTo(...top[2]); cx.lineTo(...low[1]); cx.stroke();
      const led = at(a, a - .5, z - .25); cx.fillStyle = T.gold; cx.beginPath(); cx.arc(led[0], led[1], 3.5, 0, 6.2832); cx.fill();
    }
    const list = pieces.map((q) => {
      const go = seg(p, .56 + q.i / 48 * .1, .64 + q.i / 48 * .1, E.inOutCubic), gap = 1 + apart * .16;
      let x = lerp((q.cx - 3.5) * gap, (q.tx - 1.5) * 1.06, go), y = lerp((q.cy - 2.5) * gap, (q.ty - 1.5) * 1.06, go);
      let z = lerp(apart * (.15 + q.r * .75 + .09 * Math.sin(clock * 1.5 + q.r * 20)), q.layer * .42 + .26, go) + Math.sin(go * Math.PI) * 1.3;
      const wrong = q.i === 47 ? bad : 0; x += wrong * 1.35; z += wrong * .25;
      return { q, x, y, z, go, wrong, key: x + y + z * (go > .5 ? 3 : .2) + (go > .5 ? 20 : 0) };
    }).sort((a, b) => a.key - b.key);
    list.forEach(({ q, x, y, z, go, wrong }) => {
      const turn = .34 + (q.cx + q.cy) / 12 * .14 + q.r * .03, shut = seg(p, turn, turn + .04), flash = shut > 0 ? 1 - seg(p, turn + .02, turn + .1) : 0;
      const a = at(x - .5, y - .5, z), b = at(x + .5, y - .5, z), c = at(x + .5, y + .5, z), d = at(x - .5, y + .5, z), th = tilt * lerp(.1, .3, go);
      if (th > 0) {
        const c2 = at(x + .5, y + .5, z - th), d2 = at(x - .5, y + .5, z - th), b2 = at(x + .5, y - .5, z - th);
        cx.globalAlpha = 1; cx.fillStyle = wrong ? T.rust : T.side1; quad(cx, [d, c, c2, d2]); cx.fill(); cx.fillStyle = wrong ? T.rust : T.side2; quad(cx, [c, b, b2, c2]); cx.fill();
        if (wrong) { cx.globalAlpha = .3; cx.fillStyle = '#000'; quad(cx, [c, b, b2, c2]); cx.fill(); }
      }
      const face = (img, sx, sy, sw, sh, alpha) => { // the .004 overlap hides seams while the photo is whole
        cx.save(); cx.globalAlpha = alpha; cx.setTransform(dpr * (b[0] - a[0]), dpr * (b[1] - a[1]), dpr * (d[0] - a[0]), dpr * (d[1] - a[1]), dpr * a[0], dpr * a[1]); cx.drawImage(img, sx, sy, sw, sh, 0, 0, 1.004, 1.004); cx.restore();
      };
      if (shut < 1) face(photo, q.cx * 120, q.cy * 120, 120, 120, 1);
      if (shut > 0) face(seals[q.i % 8], 0, 0, 96, 96, shut);
      if (wrong) { cx.globalAlpha = .55 * Math.min(1, wrong); cx.fillStyle = T.rust; quad(cx, [a, b, c, d]); cx.fill(); }
      if (flash > 0 || wrong) { cx.globalAlpha = wrong ? 1 : flash; cx.strokeStyle = wrong ? T.rust : T.gold; cx.lineWidth = 2; quad(cx, [a, b, c, d]); cx.stroke(); }
      else if (shut > 0) { cx.globalAlpha = 1; cx.strokeStyle = T.line2; cx.lineWidth = 1; quad(cx, [a, b, c, d]); cx.stroke(); }
    });
    cx.globalAlpha = 1;
  }
  function renderLock(p, s) { caps(s, p, [.14, .34, .56, .82]); }

  /* ---- one folder on every device ---- */
  const NS = 'http://www.w3.org/2000/svg';
  const svg = (tag, attrs, parent) => { const el = document.createElementNS(NS, tag); Object.entries(attrs).forEach(([k, v]) => el.setAttribute(k, v)); if (parent) parent.append(el); return el; };
  const FILES = [['hills', 1, 'Norway.jpg'], ['paper', 0, 'Contract.pdf'], ['plan', 0, 'Floor plan.pdf'], ['cat', 0, 'IMG_2041.jpg'], ['note', 1, 'Shopping.txt'], ['note', 1, 'Shopping (2).txt']];
  const lapF = [], phF = [];
  FILES.forEach(([name, n, label], i) => {
    const put = (list, host, x, y, w, h, text) => {
      const g = svg('g', {}, $(host)), id = `${host.slice(1)}-${i}`, clip = svg('clipPath', { id }, g);
      svg('rect', { x, y, width: w, height: h, rx: 8 }, clip);
      svg('image', { href: window.NeoPictures.picture(name, n, w * 3, h * 3).toDataURL('image/jpeg', .86), x, y, width: w, height: h, 'clip-path': `url(#${id})` }, g);
      const frame = svg('rect', { x, y, width: w, height: h, rx: 8, fill: 'none', stroke: 'var(--gold)', 'stroke-width': 2.5, opacity: 0 }, g);
      if (text) { const t = svg('text', { x: x + 1, y: y + h + 17 }, g); t.style.fontSize = '12.5px'; t.style.fontWeight = 400; t.textContent = text; }
      g.style.transformBox = 'fill-box'; g.style.transformOrigin = 'center'; list.push({ g, frame });
    };
    put(lapF, '#f-lap', 46 + i % 3 * 118, 120 + Math.floor(i / 3) * 98, 104, 66, label);
    put(phF, '#f-ph', 547 + i % 2 * 68, 120 + Math.floor(i / 2) * 72, 61, 61);
  });
  const wires = ['a', 'b', 'c', 'd'].map((k) => { const el = $('#g-' + k), len = el.getTotalLength(); el.style.strokeDasharray = len; return { el, len }; }), packet = $('#pk'), led = $('#srv-led');
  function show(f, k, dx, dy) { f.g.style.opacity = clamp(k * 1.6, 0, 1); f.g.style.transform = `translate(${dx * (1 - k)}px,${dy * (1 - k)}px) scale(${lerp(.7, 1, k)})`; }
  function renderSync(p, s) {
    caps(s, p, [.24, .5, .76]);
    show(lapF[2], seg(p, .08, .2, E.outCubic), 0, -120); show(phF[2], seg(p, .42, .48, E.outBack(1.6)), 0, 30);
    show(phF[3], seg(p, .51, .56, E.outBack(1.6)), 0, 0); show(lapF[3], seg(p, .69, .75, E.outBack(1.6)), 0, 30);
    const edit = seg(p, .78, .83) * (1 - seg(p, .93, .97)), two = seg(p, .85, .92, E.outBack(1.4));
    [lapF[4], phF[4]].forEach((f) => { f.frame.setAttribute('opacity', edit); });
    show(lapF[5], two, -118, 0); show(phF[5], two, -68, 0);
    const runs = [[.24, .33], [.33, .42], [.56, .625], [.625, .69]]; let dot = null;
    wires.forEach(({ el, len }, i) => {
      const k = seg(p, runs[i][0], runs[i][1], E.inOutSine), off = seg(p, runs[i | 1][1], runs[i | 1][1] + .04);
      el.style.strokeDashoffset = len * (1 - k); el.style.opacity = k > 0 ? 1 - off : 0;
      if (k > 0 && k < 1) dot = el.getPointAtLength(len * k);
    });
    packet.style.opacity = dot ? 1 : 0; if (dot) { packet.setAttribute('cx', dot.x); packet.setAttribute('cy', dot.y); }
    led.setAttribute('r', 4 + 4 * Math.max(0, 1 - Math.abs(p - .33) / .03, 1 - Math.abs(p - .625) / .03));
  }

  /* ---- versions of one list ---- */
  const VERSIONS = [
    ['Tuesday', 'Saved by Sam at 19:40', ['Tent', 'Sleeping bags', 'Camping stove', 'Fishing rod', "Grandpa's map"]],
    ['Wednesday', 'Saved by Sam at 21:05', ['Tent', 'Sleeping bags', 'Camping stove', 'Fishing rod']],
    ['Thursday', 'Saved by Mia at 18:22', ['Tent', 'Sleeping bags', 'Rain jackets']],
    ['Today', 'Saved by Mia at 8:12', ['Toothbrush']],
  ];
  const stackEl = $('#stack'), dayBtns = [], cards = VERSIONS.map(([day, by, items], i) => {
    const el = document.createElement('article'); el.className = 'ver';
    el.innerHTML = `<h3>Packing list</h3><small>${day}. ${by}</small><ul>${items.map((t) => `<li>${t}</li>`).join('')}</ul>`;
    el.style.zIndex = i; stackEl.append(el);
    const b = document.createElement('button'); b.type = 'button'; b.textContent = day; $('#days').append(b); dayBtns.push(b);
    b.addEventListener('click', () => {
      if (reduced) { renderTime(dayAt(i)); return; }
      const s = sceneOf('time').el; scrollTo({ top: s.getBoundingClientRect().top + scrollY + (s.offsetHeight - innerHeight) * dayAt(i), behavior: 'smooth' });
    });
    return el;
  });
  const dayAt = (i) => .12 + (3 - i) / 3 * .68;
  function renderTime(p) {
    // rests on every day for a moment before it moves on
    const raw = seg(p, .12, .8) * 3, whole = Math.min(2, Math.floor(raw)), cur = 3 - (whole + E.inOutCubic(seg(raw - whole, .2, .8)));
    cards.forEach((el, i) => {
      const back = cur - i, gone = Math.max(0, -back), k = Math.max(0, back);
      el.style.transform = gone ? `translate3d(${gone * 60}px,${gone * 150}px,${gone * 260}px) rotateX(${-gone * 24}deg) rotateZ(${gone * 5}deg)` : `translate3d(0,${-k * 40}px,${-k * 130}px)`;
      el.style.opacity = gone ? 1 - seg(gone, .25, .9) : 1 - k * .24; el.style.visibility = gone >= 1 ? 'hidden' : 'visible'; el.setAttribute('aria-hidden', String(Math.round(cur) !== i));
    });
    dayBtns.forEach((b, i) => b.setAttribute('aria-pressed', String(Math.round(cur) === i)));
  }

  const renders = { say: renderSay, lock: renderLock, sync: renderSync, time: renderTime };

  /* ---- setup track ---- */
  const track = $('#track'), trk = $('#trk'), sli = $$('.slist li');
  function renderTrack() {
    const r = track.getBoundingClientRect(), p = clamp((innerHeight * .75 - r.top) / (r.height + innerHeight * .2), 0, 1);
    trk.style.strokeDashoffset = 1000 - p * 1000;
    sli.forEach((li, i) => li.classList.toggle('on', p >= i * .4 + .02));
  }

  /* ---- marquee: drifts, speeds up and leans with scroll velocity ---- */
  const mqRows = $$('[data-mq]').map((el) => ({ el, dir: +el.dataset.mq, x: 0 }));
  let lastY = scrollY, vel = 0;
  function renderMarquee(dt) {
    vel += (scrollY - lastY - vel) * .1; lastY = scrollY;
    mqRows.forEach((r) => {
      const half = r.el.scrollWidth / 2;
      r.x -= r.dir * (40 + Math.abs(vel) * 18) * dt;
      if (r.x < -half) r.x += half; if (r.x > 0) r.x -= half;
      r.el.style.transform = `translate3d(${r.x}px,0,0) skewX(${clamp(-vel * .4, -12, 12)}deg)`;
    });
  }

  /* ---- numbers roll in ---- */
  function odometers() {
    $$('[data-odo]').forEach((el) => {
      const txt = el.dataset.odo, cols = []; el.setAttribute('aria-label', txt); el.textContent = '';
      for (const ch of txt) {
        const col = document.createElement('span'); col.className = 'col'; col.setAttribute('aria-hidden', 'true');
        const add = (v) => { const s = document.createElement('span'); s.textContent = v; col.append(s); };
        if (/\d/.test(ch)) { for (let k = 0; k < 30; k++) add(k % 10); col.dataset.to = 20 + +ch; cols.push(col); } else add(ch);
        el.append(col);
      }
      new IntersectionObserver((es, o) => {
        if (!es[0].isIntersecting) return; o.disconnect();
        cols.forEach((c, i) => A.animate(c, { y: ['0em', `-${c.dataset.to}em`], duration: 2200 + i * 250, ease: 'outExpo', delay: i * 90 }));
      }, { threshold: .6 }).observe(el);
    });
  }

  /* ---- headings rise in, letter by letter ---- */
  function headingReveals() {
    $$('main h2:not([data-plain])').forEach((h) => {
      h.setAttribute('aria-label', h.innerText.replace(/\s+/g, ' ').trim());
      const sp = A.splitText(h, { chars: { wrap: 'clip' } });
      A.utils.set(sp.chars, { y: '110%' });
      new IntersectionObserver((es, o) => {
        if (!es[0].isIntersecting) return; o.disconnect();
        A.animate(sp.chars, { y: ['110%', '0%'], duration: 1100, delay: A.stagger(14), ease: 'outExpo' })
          .then(() => sp.chars.forEach((c) => { c.parentElement.style.overflow = 'visible'; }));
      }, { threshold: .4 }).observe(h);
    });
  }

  function magnets() {
    if (!matchMedia('(hover: hover) and (pointer: fine)').matches) return;
    $$('.mag').forEach((b) => {
      b.addEventListener('pointermove', (e) => { const r = b.getBoundingClientRect(); b.style.transform = `translate(${(e.clientX - r.left - r.width / 2) * .25}px,${(e.clientY - r.top - r.height / 2) * .35}px)`; });
      b.addEventListener('pointerleave', () => { b.style.transform = ''; });
    });
  }

  /* ---- small looping pictures, played only while visible ---- */
  function whenVisible(el, anim) {
    anim.pause();
    new IntersectionObserver((es) => { es[0].isIntersecting ? anim.play() : anim.pause(); }, { threshold: .3 }).observe(el);
  }

  const rows = [];
  for (let i = 0; i < 5; i++) { const y = 30 + i * 21; rows.push(svg('rect', { x: 64, y, width: 14, height: 12, rx: 3 }, $('#v-rows')), svg('rect', { x: 88, y: y + 2, width: 80 + rnd(i) * 70, height: 8, rx: 4 }, $('#v-rows'))); }
  function vignettes() {
    const vault = A.createTimeline({ loop: true, loopDelay: 500 }); $('#v-key').style.transformOrigin = '150px 77px'; $('#v-lid').style.transformOrigin = '150px 14px';
    vault.add('#v-lid', { scaleY: [0, 1], duration: 800, ease: 'inOutCubic' }, 900).add('#v-key', { opacity: [0, 1], scale: [.6, 1], duration: 500, ease: 'outExpo' }, 1400)
      .add('#v-key', { rotate: [0, 270], duration: 1100, ease: 'inOutCubic' }, 2000).add('#v-key', { rotate: [270, 0], duration: 900, ease: 'inOutCubic' }, 4600)
      .add('#v-key', { opacity: 0, duration: 300, ease: 'linear' }, 5500).add('#v-lid', { scaleY: [1, 0], duration: 700, ease: 'inOutCubic' }, 5600);
    whenVisible($('#viz-vault'), vault);

    const left = { v: 7 }, label = $('#v-left'), link = A.createTimeline({ loop: true, loopDelay: 1200 });
    link.add(left, { v: [7, 0], duration: 5200, ease: 'linear', onUpdate: () => { const d = Math.ceil(left.v); label.textContent = d ? `Open for ${d} ${d === 1 ? 'day' : 'days'}` : 'This link has ended'; $('#v-bar').style.transform = `scaleX(${left.v / 7})`; } }, 600)
      .add('.lk', { opacity: [1, .45], duration: 500, ease: 'linear' }, 5800).add('.lk', { opacity: 1, duration: 500, ease: 'linear' }, 7200);
    whenVisible($('#viz-link'), link);

    const pen = $('#v-sign'), len = pen.getTotalLength(), sign = A.createTimeline({ loop: true, loopDelay: 1600 }); pen.style.strokeDasharray = len;
    sign.add(pen, { strokeDashoffset: [len, 0], duration: 2600, ease: 'inOutSine' }, 400).add(pen, { opacity: [1, 0], duration: 500, ease: 'linear' }, 5000);
    whenVisible($('#viz-sign'), sign);

    const modes = $$('#modes span'), pill = $('#modes .pill'), mt = A.createTimeline({ loop: true });
    modes.forEach((m, i) => mt.call(() => {
      A.animate(pill, { x: m.offsetLeft - 4, width: m.offsetWidth, duration: 700, ease: 'outElastic(1, .7)' });
      modes.forEach((el) => el.classList.toggle('on', el === m));
    }, i * 1500));
    mt.add({}, { duration: 1 }, modes.length * 1500);
    whenVisible($('#modes'), mt);


    // the mark is a lock with two dials: they turn against each other and click into place
    ['#m-in', '#m-out', '#m-core'].forEach((s) => { $(s).style.transformOrigin = '50px 50px'; });
    const mk = A.createTimeline({ loop: true, loopDelay: 700 });
    mk.add('#m-out', { rotate: [0, 150], duration: 1500, ease: 'inOutCubic' }, 0).add('#m-in', { rotate: [0, -210], duration: 1500, ease: 'inOutCubic' }, 250)
      .add('#m-out', { rotate: [150, 360], duration: 1500, ease: 'inOutCubic' }, 1900).add('#m-in', { rotate: [-210, -360], duration: 1300, ease: 'inOutCubic' }, 2100)
      .add('#m-core', { scale: [1, 1.35, 1], duration: 900, ease: 'outElastic(1, .5)' }, 3350);
    whenVisible($('#mark'), mk);
  }

  const copyBtn = $('#copy');
  copyBtn.addEventListener('click', async () => {
    try { await navigator.clipboard.writeText($('#cmd').textContent); copyBtn.textContent = 'Copied'; }
    catch (e) { getSelection().selectAllChildren($('#cmd')); copyBtn.textContent = 'Selected'; }
    setTimeout(() => { copyBtn.textContent = 'Copy'; }, 1800);
  });


  function intro() { A.animate('.intro-fade', { opacity: [0, 1], y: [18, 0], duration: 1100, delay: 1200, ease: 'outExpo' }); }

  /* =============== MAIN LOOP =============== */
  let lastT = performance.now(), rafId = 0;
  function frame(now) {
    rafId = 0;
    if (document.hidden) return;
    const dt = clamp((now - lastT) / 1000, 0, .04); lastT = now; // the first frame can carry a time from before this script ran
    renderHero();
    if (onScreen(heroEl)) drawHero(dt); else clock += dt;
    scenes.forEach((s) => {
      const tgt = s.name === 'say' ? introProgress() : progressOf(s.el);
      s.cur += (tgt - s.cur) * .14;
      if (Math.abs(tgt - s.cur) < .0005) s.cur = tgt;
      if (s.cur !== s.last) { renders[s.name](s.cur, s); s.last = s.cur; }
    });
    if (onScreen(lock.el)) drawLock();
    renderMarquee(dt); renderTrack();
    rafId = requestAnimationFrame(frame);
  }
  function scheduleFrame() {
    if (!reduced && !document.hidden && !rafId) {
      lastT = performance.now();
      rafId = requestAnimationFrame(frame);
    }
  }
  document.addEventListener('visibilitychange', () => {
    if (document.hidden && rafId) {
      cancelAnimationFrame(rafId);
      rafId = 0;
    } else {
      scheduleFrame();
    }
  });

  /* =============== BOOT =============== */
  let redraw = () => {};
  function boot() {
    layoutHero(); makeSeals();
    if (reduced) {
      // every scene in its finished state, drawn once
      scenes.forEach((s) => { s.cur = 1; renders[s.name](1, s); });
      trk.style.strokeDashoffset = 0; sli.forEach((li) => li.classList.add('on'));
      $$('[data-odo]').forEach((el) => { el.textContent = el.dataset.odo; });
      $('#v-lid').style.opacity = .5; $('#modes span').classList.add('on'); $('#modes .pill').style.width = $('#modes span').offsetWidth + 'px';
      redraw = () => { drawHero(0); drawLock(); }; redraw();
      return;
    }
    intro(); vignettes(); odometers(); headingReveals(); magnets();
    scheduleFrame();
  }
  addEventListener('resize', () => { lock.fit(); layoutHero(); scenes.forEach((s) => { s.last = -1; }); redraw(); });
  lightMq.addEventListener('change', () => { readTheme(); makeSeals(); redraw(); });
  // the papers on the wall are written in the real font, so wait for it
  Promise.race([Promise.all(['300 40px Geist', '400 20px Geist', '500 20px Geist'].map((f) => document.fonts.load(f))), new Promise((r) => setTimeout(r, 2500))]).then(boot, boot);
})();
