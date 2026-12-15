// Packs BIST Editor for testers: one zip, no git clone, no internet needed to open it.
//
//   npm run zip            (in tools/editor, after `npm run build`; needs the internet once and the `zip` command)
//
// Writes out/bist-editor-<version>-<commit>.zip with:
//   bist-editor.html   bin/editor.html with CodeMirror and TypeScript put inside (the online file loads them from a CDN)
//   HUONG-DAN.txt      how to open it and what to do with a script (Vietnamese and English)
//   vi-du/demo.json    the example script, to open and look around
// Only the optional in-browser AI (WebLLM) still needs the internet.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
const root = path.resolve(here, '..', '..');
const out = path.join(here, 'out');
const cache = path.join(out, 'cdn-cache');
fs.mkdirSync(cache, { recursive: true });

const version = /^version:\s*(\S+)/m.exec(fs.readFileSync(path.join(root, 'pubspec.yaml'), 'utf8'))[1];
let commit = 'local';
try {
  commit = execFileSync('git', ['rev-parse', '--short', 'HEAD'], { cwd: root, encoding: 'utf8' }).trim();
} catch { /* not a git checkout */ }
const name = `bist-editor-${version}-${commit}`;

/** Text of a CDN file, kept in out/cdn-cache (pinned versions: the same file forever) */
async function cdn(url) {
  const file = path.join(cache, url.replace(/^https?:\/\//, '').replace(/[^a-zA-Z0-9._-]/g, '_'));
  if (fs.existsSync(file)) return fs.readFileSync(file, 'utf8');
  const res = await fetch(url);
  if (!res.ok) throw new Error(`HTTP ${res.status}: ${url}`);
  const text = await res.text();
  fs.writeFileSync(file, text);
  return text;
}

let html = fs.readFileSync(path.join(root, 'bin', 'editor.html'), 'utf8');
let inlined = 0;
// Plain string replacement (a function as the replacement: `$` in the libraries must stay as it is)
for (const m of [...html.matchAll(/<link rel="stylesheet" href="(https:\/\/[^"]+)">/g)]) {
  const css = await cdn(m[1]);
  html = html.replace(m[0], () => `<style>/* ${m[1]} */\n${css}\n</style>`);
  inlined++;
}
for (const m of [...html.matchAll(/<script src="(https:\/\/[^"]+)"><\/script>/g)]) {
  // `</script` inside the library would end the tag early
  const js = (await cdn(m[1])).replace(/<\/script/gi, '<\\/script');
  html = html.replace(m[0], () => `<script>/* ${m[1]} */\n${js}\n</script>`);
  inlined++;
}
const left = [...html.matchAll(/<(?:script|link)[^>]+(?:src|href)="https?:\/\/[^"]+"/g)];
if (left.length) throw new Error(`Still loaded from the internet: ${left.map((m) => m[0]).join(', ')}`);

const dir = path.join(out, name);
fs.rmSync(dir, { recursive: true, force: true });
fs.mkdirSync(path.join(dir, 'vi-du'), { recursive: true });
fs.writeFileSync(path.join(dir, 'bist-editor.html'), html);
fs.writeFileSync(
  path.join(dir, 'HUONG-DAN.txt'),
  `BIST Editor ${version} (${commit}) - soạn kịch bản kiểm thử BIST, không cần cài đặt
=====================================================================

1. Giải nén tệp zip vào một thư mục bất kỳ.
2. Bấm đúp bist-editor.html: tệp mở trong trình duyệt. Dùng Chrome hoặc Edge
   (lưu được thẳng vào tệp đã mở; trình duyệt khác thì Save tải về một bản mới).
   Không cần mạng, trừ trợ lý AI chạy trong trình duyệt (WebLLM).
3. Muốn xem thử: Open project... rồi chọn vi-du/demo.json.
4. Soạn xong: Save (tệp .bist) hoặc Publish... (ghi tên người phát hành).
   Gửi tệp .bist cho dev, hoặc thử ngay trên app: View JSON for the app, chép JSON,
   rồi trong app mở BIST > Cài đặt (bánh răng) > Add, dán vào.

Lưu ý: dùng bản editor đi kèm bản build app đang thử. Editor khác phiên bản có thể
tạo kịch bản app chưa đọc được.

---------------------------------------------------------------------
BIST Editor ${version} (${commit}) - writes BIST test scripts, nothing to install

1. Unzip anywhere. 2. Double-click bist-editor.html (Chrome or Edge); no internet needed,
except for the in-browser AI (WebLLM). 3. Try it: Open project... > vi-du/demo.json.
4. Save (.bist) or Publish...; send the .bist file, or View JSON for the app and paste it
in the app's BIST > Settings > Add.
`,
);

// The example script, as the app reads it
execFileSync('node', [path.join(root, 'bin', 'bist.mjs'), path.join(root, 'example', 'scripts'), path.join(dir, 'vi-du')], { cwd: root, stdio: 'ignore' });
fs.rmSync(path.join(root, 'example', 'scripts', 'build'), { recursive: true, force: true });

const zip = path.join(out, `${name}.zip`);
fs.rmSync(zip, { force: true });
execFileSync('zip', ['-qr9', zip, name], { cwd: out });
const mb = (f) => (fs.statSync(f).size / 1048576).toFixed(1);
console.log(`Packed ${path.relative(here, zip)} (${mb(zip)} MB; bist-editor.html ${mb(path.join(dir, 'bist-editor.html'))} MB, ${inlined} files from the CDN put inside)`);
