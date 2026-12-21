(function () {
  'use strict';
  const labels = { operational: 'Working', degraded: 'Partly working', unavailable: 'Down', unknown: 'Unknown' };
  const titles = { operational: 'Everything is working.', degraded: 'Something needs attention.', unavailable: 'NeoCloud is down.', unknown: 'No status right now.' };
  function node(tag, className, text) {
    const element = document.createElement(tag);
    if (className) element.className = className;
    if (text) element.textContent = text;
    return element;
  }
  function safeStatus(value) { return Object.hasOwn(labels, value) ? value : 'unknown'; }
  function formatTime(iso) {
    if (!iso) return 'just now, without an answer';
    const d = new Date(iso);
    return Number.isNaN(d.getTime()) ? 'just now, without an answer' : d.toLocaleTimeString('en-GB');
  }
  function render(data) {
    const status = safeStatus(data.status);
    window.NeoNoise.setMood(status);
    document.getElementById('overall').textContent = titles[status];
    document.getElementById('note').textContent = data.note || '';
    document.getElementById('updated').textContent = formatTime(data.updatedAt);
    const items = Array.isArray(data.components) ? data.components : [];
    const list = document.getElementById('components');
    list.replaceChildren();
    items.forEach(function (item) {
      const state = safeStatus(item.status);
      const row = node('article', 'st-row');
      const details = node('div');
      details.append(node('h3', '', item.name), node('p', '', item.description));
      row.append(node('span', 'st-dot ' + state), details, node('b', state, labels[state]));
      list.append(row);
    });
  }

  if (document.documentElement.hasAttribute('data-static-pages') || location.hostname.endsWith('github.io')) {
    render({ status: 'unknown', note: 'This is a static copy of the site without a live NeoCloud server behind it.' });
    return;
  }

  async function refresh() {
    const controller = new AbortController();
    const timer = setTimeout(() => controller.abort(), 10_000);
    try {
      const response = await fetch('/api/health', { cache: 'no-store', signal: controller.signal });
      if (!response.ok && response.status !== 503) throw new Error('Status unavailable');
      const { status, db, storage } = await response.json();
      if (!['ok', 'degraded'].includes(status) || ![db, storage].every((state) => ['ok', 'error'].includes(state))) {
        throw new Error('Invalid health response');
      }

      render({
        status: status === 'ok' ? 'operational' : 'degraded',
        updatedAt: new Date().toISOString(),
        note: status === 'ok' ? '' : 'Below you can see which part is affected.',
        components: [
          { name: 'Web server', status: 'operational', description: 'It answers this page.' },
          {
            name: 'Database',
            status: db === 'ok' ? 'operational' : 'unavailable',
            description: db === 'ok' ? 'It answers.' : 'It does not answer.',
          },
          {
            name: 'File storage',
            status: storage === 'ok' ? 'operational' : 'unavailable',
            description: storage === 'ok' ? 'Files can be saved.' : 'Files cannot be saved right now.',
          },
        ],
      });
    } catch {
      render({ status: 'unknown', note: 'This page could not reach the server. It tries again every minute.' });
    } finally {
      clearTimeout(timer);
      setTimeout(refresh, 60_000);
    }
  }

  refresh();
}());
