/* The band of blocks on the status and 404 pages. On the status page it is the
   server's disk: full while it works, with gaps when a part fails, small and
   grey when there is no answer. On the 404 page the ring opens the blocks and finds only the
   address that does not exist. */
(function () {
  'use strict';
  const el = document.getElementById('noise');
  const cx = el.getContext('2d');
  const text = el.dataset.show === 'path' ? readPath() : '';
  const still = matchMedia('(prefers-reduced-motion: reduce)').matches;
  const CELL = 22;
  // how many blocks there are, how large they get, and the colour of the bright ones
  const MOODS = {
    operational: { full: 1, size: 1, color: '--gold' },
    degraded: { full: .5, size: .9, color: '--rust' },
    unavailable: { full: .2, size: .7, color: '--rust' },
    unknown: { full: 1, size: .4, color: '--ink3' },
  };
  let mood = text ? MOODS.operational : MOODS.unknown;
  let full = mood.full, size = mood.size;
  let w = 0, h = 0, colors = {}, visible = true, frame = 0, last = 0, time = 0;

  function readPath() {
    let path = location.pathname;
    try { path = decodeURI(path); } catch { /* show it as it was sent */ }
    return Array.from(path).slice(0, 48).join('') + '  ';
  }
  const noise = (n) => { const x = Math.sin(n * 127.1 + 11.7) * 43758.5453; return x - Math.floor(x); };
  const smooth = (a, b, x) => { const t = Math.min(1, Math.max(0, (x - a) / (b - a))); return t * t * (3 - 2 * t); };

  function readColors() {
    const css = getComputedStyle(document.documentElement);
    colors = {};
    for (const name of ['--gold', '--rust', '--ink', '--ink3']) colors[name] = css.getPropertyValue(name).trim();
  }
  function fit() {
    const dpr = Math.min(devicePixelRatio || 1, 2);
    w = el.clientWidth; h = el.clientHeight;
    el.width = w * dpr; el.height = h * dpr;
    cx.setTransform(dpr, 0, 0, dpr, 0, 0);
  }

  function draw() {
    cx.clearRect(0, 0, w, h);
    const cols = Math.ceil(w / CELL), rows = Math.floor(h / CELL);
    const ring = h * .42, rx = w * (.5 + .34 * Math.sin(time * .32)), ry = h / 2;
    const wave = (time * 260) % (w + 900) - 200;
    cx.font = '500 17px "Geist Mono", ui-monospace, monospace';
    cx.textAlign = 'center'; cx.textBaseline = 'middle';
    for (let r = 0; r < rows; r++) for (let c = 0; c < cols; c++) {
      const id = r * 97 + c, a = noise(id), b = noise(id + 5000), x = (c + .5) * CELL, y = (r + .5) * CELL;
      const edge = Math.min(1, x / (w * .12), (w - x) / (w * .12));
      const open = text ? 1 - smooth(ring * .8, ring * 1.05, Math.hypot(x - rx, y - ry) + (a - .5) * 14) : 0;
      if (open > .5) {
        cx.globalAlpha = Math.max(0, edge) * open; cx.fillStyle = colors['--ink'];
        cx.fillText(text[(r * cols + c) % text.length], x, y);
        continue;
      }
      if (noise(Math.floor(c / 3) * 13 + r * 7) > full) continue;
      const beat = time * (.2 + a * .7) + b * 9, k = Math.floor(beat);
      const v = noise(id + k * 31) + (noise(id + (k + 1) * 31) - noise(id + k * 31)) * smooth(.6, 1, beat - k);
      const lit = text ? 0 : Math.max(0, 1 - Math.abs(x - wave) / 120) * size;
      const s = CELL * (.1 + .72 * v * v + lit * .16) * (size * .9 + .1);
      cx.globalAlpha = Math.max(0, edge) * Math.min(1, .16 + .5 * v + lit * .4);
      cx.fillStyle = b > .95 || lit > .25 + a * .6 ? colors[mood.color] : colors['--ink'];
      cx.fillRect(x - s / 2, y - s / 2, s, s);
    }
    cx.globalAlpha = 1;
    if (text) {
      const turn = time * .5;
      cx.strokeStyle = cx.fillStyle = colors['--gold']; cx.lineWidth = 2.2; cx.lineCap = 'round';
      cx.beginPath(); cx.arc(rx, ry, ring + 4, turn + .5, turn + 5.4); cx.stroke();
      cx.beginPath(); cx.arc(rx + Math.cos(turn) * (ring + 4), ry + Math.sin(turn) * (ring + 4), 4.5, 0, 6.2832); cx.fill();
    }
  }
  function tick(now) {
    frame = 0;
    if (document.hidden || !visible) return;
    const dt = Math.min(.05, (now - last) / 1000);
    last = now; time += dt;
    const ease = 1 - Math.exp(-dt * 4);
    full += (mood.full - full) * ease; size += (mood.size - size) * ease;
    draw();
    frame = requestAnimationFrame(tick);
  }
  function schedule() {
    if (!still && visible && !document.hidden && !frame) {
      last = performance.now();
      frame = requestAnimationFrame(tick);
    }
  }
  function redraw() {
    if (still) { full = mood.full; size = mood.size; draw(); }
  }

  readColors(); fit();
  new ResizeObserver(() => { fit(); draw(); }).observe(el);
  matchMedia('(prefers-color-scheme: light)').addEventListener('change', () => { readColors(); draw(); });
  document.addEventListener('visibilitychange', () => {
    if (document.hidden && frame) { cancelAnimationFrame(frame); frame = 0; }
    else schedule();
  });
  document.fonts.load('500 17px "Geist Mono"').then(redraw);
  if (still) redraw();
  else new IntersectionObserver((entries) => {
    visible = entries[0].isIntersecting;
    if (visible) schedule();
    else if (frame) { cancelAnimationFrame(frame); frame = 0; }
  }).observe(el);

  window.NeoNoise = { setMood(name) { mood = MOODS[name] || MOODS.unknown; redraw(); } };
})();
