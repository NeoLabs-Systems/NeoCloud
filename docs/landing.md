# Public landing page
The server serves `landing/index.html` at its root. The Pages build copies the same source under the repository prefix, dropping explicitly marked instance-only links: GitHub Pages does not host a sign-in or status endpoint. The remaining links work with or without JavaScript.

The file story is a native radio group: click a stage, tap it, or use arrow keys while focused. It makes no requests and never uploads a file. Real text, CSS shapes and finite CSS transitions keep the explanation available offline. Motion is opt-in via `prefers-reduced-motion: no-preference`; nothing advances automatically. Animation libraries or a prerendered video would add transfer and decoding cost without improving this three-state illustration.

The home page uses the NeoLabs family theme: warm cream/ink in light mode, deep olive/gold in dark mode, with modest evergreen accents in the file illustration. The Download Centre and home page share `css/tokens.css`. The bundled Fraunces, Inter and IBM Plex Mono use SIL Open Font License 1.1 (see `landing/fonts/OFL.txt`); they use local WOFF2 assets with system fallbacks. The drawing is original HTML/CSS with the bundled NeoCloud brand mark. The repository's AGPL-3.0 license covers the new implementation. No new fonts, images, libraries, or external runtime resources are required. The shared storage notice remains enabled.

For a quick check, serve `landing/` with a static server and open it at both desktop and narrow widths. Test every stage, keyboard focus, reduced motion, unavailable JavaScript, the downloads link, and the notice. In a self-hosted instance, also check Open app. In the Pages build there must be no links to the self-hosted app or status.

Automated Chromium smoke test (Node 20+; optional test dependency, never shipped):

```sh
deps=$(mktemp -d)
npm install --prefix "$deps" --ignore-scripts playwright@1.62.1
"$deps/node_modules/.bin/playwright" install chromium
NODE_PATH="$deps/node_modules" node scripts/test-landing.cjs
```

Set `CHROMIUM` to an installed Chromium executable to use that browser instead. The 390 px case emulates 4× CPU slowdown, 120 ms latency and 1.6 Mbit/s down; other timings use cold local navigation. Neither is a physical-device or internet benchmark.
