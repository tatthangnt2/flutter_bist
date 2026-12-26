// Writes the build into ../../bin: editor.html (with bist.ts embedded as JavaScript and the version of vscode/package.json – opens with a double click), bist.mjs (command line),
// bist.d.ts (types for VS Code). Run through `npm run build` (after tsc compiled bist.ts into out/).
// `--check` builds into a temp folder and fails when bin/ differs from the sources (used by CI: someone forgot to build).
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const bin = path.resolve(here, '..', '..', 'bin');
const check = process.argv.includes('--check');
const outDir = check ? fs.mkdtempSync(path.join(os.tmpdir(), 'bist-build-')) : bin;
fs.mkdirSync(outDir, { recursive: true });

const src = fs.readFileSync(path.join(here, 'bist.ts'), 'utf8');
// One file: cases.ts goes in the place of its import
const casesImport = /^import \{[^}]*\} from '\.\/cases\.js';\n/m;
const compiled = fs.readFileSync(path.join(here, 'out', 'bist.js'), 'utf8');
if (!casesImport.test(compiled)) throw new Error('out/bist.js does not import ./cases.js');
const js = compiled.replace(casesImport, () => fs.readFileSync(path.join(here, 'out', 'cases.js'), 'utf8').replace(/^export /gm, ''));
const html = fs.readFileSync(path.join(here, 'editor.html'), 'utf8');
const slot = /(<script id="bist-lib">)[\s\S]*?(<\/script>)/;
if (!slot.test(html)) throw new Error('editor.html is missing <script id="bist-lib"></script>');

/** bist.ts compiled (out/bist.js, an ES module) as a plain script for the page: sets window.bistLib (no eval needed) */
function pageScript() {
  const names = [];
  const body = js
    .replace(/^export ((?:async )?(?:function\*?|const|let|class) ([A-Za-z_$][\w$]*))/gm, (_, decl, name) => { names.push(name); return decl; })
    .replace(/import\.meta\.url/g, '""');
  if (/^export /m.test(body)) throw new Error('out/bist.js has an export the editor build does not handle');
  return `(() => {\n${body}\nwindow.bistLib = { ${names.join(', ')} };\n})();\n`;
}
/** First paragraph of the JSDoc of each exported command / builder of bist.ts (help in the editor) → window.bistDocs */
function docs() {
  const out = {};
  const re = /\/\*\*([\s\S]*?)\*\/\s*export (?:const|function) ([A-Za-z_$][\w$]*)/g;
  for (const m of src.matchAll(re)) {
    const text = m[1].split('\n').map((l) => l.replace(/^\s*\* ?/, '')).join('\n').trim().split(/\n\s*\n|\n@/)[0].replace(/\s*\n\s*/g, ' ').trim();
    if (text) out[m[2]] = text;
  }
  // .bist names of the units / script
  for (const [k, v] of [['test', 'BistCase'], ['suite', 'BistSuite'], ['sequence', 'BistSequence'], ['script', 'BistScript']]) if (out[v]) out[k] = out[v];
  return `window.bistDocs = ${JSON.stringify(out)};\n`;
}
// The version of BIST Editor has one source, vscode/package.json: the extension and the desktop app (tauri.conf.json) take it from there too
const { version } = JSON.parse(fs.readFileSync(path.join(here, 'vscode', 'package.json'), 'utf8'));
const versionSlot = '{{editorVersion}}';
if (html.split(versionSlot).length !== 2) throw new Error(`editor.html must have ${versionSlot} once`);

const lib = pageScript() + docs();
if (/<\/script/i.test(lib)) throw new Error('bist.ts must not contain a closing script tag');

const files = {
  'editor.html': html.replace(versionSlot, version).replace(slot, (_, a, b) => `${a}\n${lib}${b}`),
  'bist.mjs': js,
  'bist.d.ts': fs.readFileSync(path.join(here, 'out', 'bist.d.ts'), 'utf8'),
};

let stale = [];
for (const [name, text] of Object.entries(files)) {
  fs.writeFileSync(path.join(outDir, name), text);
  if (check) {
    const cur = path.join(bin, name);
    if (!fs.existsSync(cur) || fs.readFileSync(cur, 'utf8') !== text) stale.push(`bin/${name}`);
  }
}
if (check) {
  fs.rmSync(outDir, { recursive: true, force: true });
  if (stale.length) {
    console.error(`Out of date: ${stale.join(', ')} – run \`npm run build\` in tools/editor and commit bin/`);
    process.exit(1);
  }
  console.log('bin/ is up to date');
} else {
  console.log(`Built ${Object.keys(files).map((f) => `bin/${f}`).join(', ')}`);
}
