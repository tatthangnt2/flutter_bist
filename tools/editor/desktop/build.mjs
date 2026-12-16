// Builds the page of the desktop app: dist/index.html = bin/editor.html with CodeMirror inside (no network needed) and
// host.js first, which connects the page to the app (the same bridge as the VS Code extension: ready / load / edit /
// save / saveJson).   node build.mjs   (tauri build runs it; run `npm run build` in tools/editor first)
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { offlineHtml } from '../offline.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
let { html } = await offlineHtml();
const hostJs = fs.readFileSync(path.join(here, 'host.js'), 'utf8');
if (!html.includes('<meta charset="utf-8">')) throw new Error('editor.html has no <meta charset="utf-8">');
html = html.replace('<meta charset="utf-8">', () => `<meta charset="utf-8">\n<script>\n${hostJs}\n</script>`);
fs.mkdirSync(path.join(here, 'dist'), { recursive: true });
fs.writeFileSync(path.join(here, 'dist', 'index.html'), html);
console.log(`Built desktop/dist/index.html (${(html.length / 1024 / 1024).toFixed(1)} MB)`);
