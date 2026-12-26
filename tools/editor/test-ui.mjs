// BIST tests BIST Editor (example/bist, example/lib/bist_editor.dart) in a Chrome without a window.
//   npm run example    puts the editor of bin/ and the exported script into example/ – then `flutter run -d chrome -t lib/bist_editor.dart`
//   npm run test:ui    the same, builds the page, runs every test, prints the failed ones; exit code 1 when one fails
//                      or the page throws an error nothing catches
// Options of test:ui: --only <regex of test ids>, --no-build (the page was built before), --shots <folder> (a picture of each failed test).
// Needs Flutter, Chrome (CHROME_EXECUTABLE when it is not in the usual place) and internet (CodeMirror comes from a CDN).
import fs from 'node:fs';
import http from 'node:http';
import os from 'node:os';
import path from 'node:path';
import { spawn, spawnSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const example = path.join(root, 'example'), web = path.join(example, 'build', 'web');
const arg = (n) => { const i = process.argv.indexOf(n); return i < 0 ? null : process.argv[i + 1]; };
const sh = (cmd, args, cwd = root) => { const r = spawnSync(cmd, args, { cwd, encoding: 'utf8', shell: process.platform === 'win32' }); if (r.status !== 0) { console.error(`${cmd} ${args.join(' ')}\n${r.stdout}${r.stderr}`); process.exit(1); } };

// `--no-build` runs may go side by side: each writes its own copy of the script (the server below hands it to the app)
const out = process.argv.includes('--no-build') ? fs.mkdtempSync(path.join(os.tmpdir(), 'bist-ui-')) : path.join(example, 'assets', 'bist_editor');
const script = path.join(out, 'editor.json');
sh('node', ['bin/bist.mjs', 'example/bist', out]);
fs.copyFileSync(path.join(root, 'bin', 'editor.html'), path.join(example, 'web', 'editor.html'));
if (process.argv.includes('--prepare')) { console.log('example/ is ready: cd example && flutter run -d chrome -t lib/bist_editor.dart'); process.exit(0); }

if (!process.argv.includes('--no-build')) sh('flutter', ['build', 'web', '--profile', '-t', 'lib/bist_editor.dart', '--dart-define=BIST_RUN_IDS=editor'], example);
for (const f of ['editor.html', 'bist_editor_bridge.js']) fs.copyFileSync(path.join(example, 'web', f), path.join(web, f));
const json = JSON.parse(fs.readFileSync(script, 'utf8')), only = arg('--only');
if (out.startsWith(os.tmpdir())) fs.rmSync(out, { recursive: true, force: true });
if (only) {
  const re = new RegExp(only), keep = (n) => { if (n.type === 'case') return re.test(n.id); n.units = n.units.filter(keep); return n.units.length > 0; };
  if (!keep(json)) { console.error(`No test matches ${only}`); process.exit(1); }
}

const TYPES = { '.html': 'text/html', '.js': 'text/javascript', '.json': 'application/json', '.wasm': 'application/wasm', '.css': 'text/css', '.png': 'image/png' };
const server = http.createServer((q, a) => {
  const p = path.normalize(decodeURIComponent(new URL(q.url, 'http://x').pathname)), f = path.join(web, p.endsWith(path.sep) ? p + 'index.html' : p);
  if (p.endsWith(path.join('bist_editor', 'editor.json'))) return a.writeHead(200, { 'content-type': TYPES['.json'] }).end(JSON.stringify(json));
  if (!fs.existsSync(f)) return a.writeHead(404).end();
  a.writeHead(200, { 'content-type': TYPES[path.extname(f)] ?? 'application/octet-stream' }).end(fs.readFileSync(f));
});
await new Promise((ok) => server.listen(0, '127.0.0.1', ok));

const chromes = [process.env.CHROME_EXECUTABLE, '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome', '/usr/bin/google-chrome', '/usr/bin/chromium', 'C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe'];
const chrome = chromes.find((c) => c && fs.existsSync(c));
if (!chrome) { console.error('Chrome not found: set CHROME_EXECUTABLE'); process.exit(1); }
const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-ui-'));
const ch = spawn(chrome, ['--headless=new', '--remote-debugging-pipe', `--user-data-dir=${profile}`, '--no-first-run', '--window-size=1600,1000', 'about:blank'], { stdio: ['ignore', 'ignore', 'ignore', 'pipe', 'pipe'] });
let code = 1, lastLine = '', steps = [], shotName = '', pageErrors = 0;
try {
  // The DevTools protocol over a pipe: JSON messages ended by a NUL
  let n = 0, page, onEvent = () => {}; const waiting = new Map(), [, , , toChrome, fromChrome] = ch.stdio;
  const call = (method, params = {}) => new Promise((ok) => { waiting.set(++n, ok); toChrome.write(JSON.stringify({ id: n, sessionId: page, method, params }) + '\0'); });
  let rest = '';
  fromChrome.setEncoding('utf8').on('data', (d) => {
    const all = (rest + d).split('\0'); rest = all.pop();
    for (const m of all.map((x) => JSON.parse(x))) { if (m.id) { waiting.get(m.id)?.(m.result); waiting.delete(m.id); } else onEvent(m); }
  });
  const { targetInfos } = await call('Target.getTargets');
  page = (await call('Target.attachToTarget', { targetId: targetInfos.find((t) => t.type === 'page').targetId, flatten: true })).sessionId;
  const shots = arg('--shots'); if (shots) fs.mkdirSync(shots, { recursive: true });
  const shoot = async (name) => { if (shots) fs.writeFileSync(path.join(shots, `${name}.png`), Buffer.from((await call('Page.captureScreenshot', { format: 'png' })).data, 'base64')); };
  code = await new Promise((done) => {
    let last = Date.now();
    const quiet = setInterval(async () => { if (Date.now() - last > 60000) { clearInterval(quiet); console.error('Nothing happened for 60 s'); await shoot('stuck'); done(1); } }, 1000);
    onEvent = async (m) => {
      if (m.method === 'Runtime.exceptionThrown') { pageErrors++; const x = m.params.exceptionDetails; console.log(`  page error: ${(x.exception?.description ?? x.text).split('\n').slice(0, 3).join(' | ')}`); return; }
      if (m.method !== 'Runtime.consoleAPICalled') return;
      last = Date.now();
      const text = m.params.args.map((x) => x.value ?? x.description ?? '').join(' ');
      if (process.argv.includes('--log')) console.log(text.slice(0, 600));
      const r = report(text);
      if (r === 'failed') await shoot(shotName);
      if (typeof r === 'number') done(r);
    };
    (async () => {
      await call('Runtime.enable'); await call('Page.enable');
      await call('Emulation.setFocusEmulationEnabled', { enabled: true });
      await call('Page.navigate', { url: `http://127.0.0.1:${server.address().port}/` });
    })();
  });
} finally {
  const gone = new Promise((ok) => ch.once('exit', ok));
  ch.kill(); await gone; server.close();
  try { fs.rmSync(profile, { recursive: true, force: true, maxRetries: 10, retryDelay: 200 }); } catch { /* Chrome still writes there: a temp folder stays */ }
}
process.exit(code);

/** Reads a `BIST|{…}` line; returns 'failed' for a failed step, the exit code once the run is over */
function report(line) {
  if (!line.startsWith('BIST|') || line === lastLine) return; // each line comes twice in a profile build
  lastLine = line;
  const r = JSON.parse(line.slice(5));
  if (r.cmd && !r.ok) { shotName = `${r.unit}-${r.step}`; steps.push(`    step ${r.step}: ${r.cmd}\n      ${String(r.error ?? r.err ?? r.msg ?? JSON.stringify(r)).split('\n').slice(0, 4).join('\n      ')}`); return 'failed'; }
  if (r.case) { if (r.status !== 'passed') console.log(`✗ ${r.case} ${r.name} (${r.status})\n${steps.join('\n')}`); steps = []; return; }
  if (r.done) {
    for (const w of r.warnings ?? []) console.log(`⚠ ${w}`);
    console.log(`${r.passed ?? 0} passed, ${(r.failed ?? 0) + (r.preFailed ?? 0) + (r.blocked ?? 0)} failed in ${Math.round(r.ms / 1000)} s`);
    if (pageErrors) console.log(`${pageErrors} uncaught error(s) in the page`);
    return r.status === 'passed' && !pageErrors ? 0 : 1;
  }
}
