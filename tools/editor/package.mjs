// Packs BIST Editor for testers: one zip, no git clone, no internet needed to open it.
//
//   npm run zip            (in tools/editor, after `npm run build`; needs the internet once and the `zip` command)
//
// Writes out/bist-editor-<version>-<commit>.zip with:
//   bist-editor.html   bin/editor.html with CodeMirror put inside (the online file loads it from a CDN)
//   HUONG-DAN.txt      how to open it and what to do with a script (Vietnamese and English)
//   vi-du/demo.bist    the example script (.bist code), and vi-du/demo.json – the same script as the app reads it
// Only the optional in-browser AI (WebLLM) still needs the internet.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

import { offlineHtml, root } from './offline.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
const out = path.join(here, 'out');

// The version BIST Editor shows (see build.mjs), not the one of the flutter_bist library
const { version } = JSON.parse(fs.readFileSync(path.join(here, 'vscode', 'package.json'), 'utf8'));
let commit = 'local';
try {
  commit = execFileSync('git', ['rev-parse', '--short', 'HEAD'], { cwd: root, encoding: 'utf8' }).trim();
} catch { /* not a git checkout */ }
const name = `bist-editor-${version}-${commit}`;
const { html, inlined } = await offlineHtml();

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
3. Muốn xem thử: Open project... rồi chọn vi-du/demo.bist.
4. Soạn xong: Save (tệp .bist, viết bằng Dart rút gọn) hoặc Publish... (ghi tên người phát hành).
   Gửi tệp .bist cho dev. App đọc tệp .json: Save JSON for the app... ghi ra tệp .json,
   hoặc View JSON for the app, chép JSON, rồi trong app mở BIST > Cài đặt (bánh răng) > Add, dán vào.

Lưu ý: dùng bản editor đi kèm bản build app đang thử. Editor khác phiên bản có thể
tạo kịch bản app chưa đọc được.

---------------------------------------------------------------------
BIST Editor ${version} (${commit}) - writes BIST test scripts, nothing to install

1. Unzip anywhere. 2. Double-click bist-editor.html (Chrome or Edge); no internet needed,
except for the in-browser AI (WebLLM). 3. Try it: Open project... > vi-du/demo.bist.
4. Save (.bist, a small subset of Dart) or Publish...; send the .bist file. The app reads .json:
Save JSON for the app..., or View JSON for the app and paste it in the app's BIST > Settings > Add.
`,
);

// The example script, as the app reads it
execFileSync('node', [path.join(root, 'bin', 'bist.mjs'), path.join(root, 'example', 'scripts'), path.join(dir, 'vi-du')], { cwd: root, stdio: 'ignore' });
fs.rmSync(path.join(root, 'example', 'scripts', 'build'), { recursive: true, force: true });
fs.copyFileSync(path.join(root, 'example', 'assets', 'bist', 'demo.bist'), path.join(dir, 'vi-du', 'demo.bist'));

const zip = path.join(out, `${name}.zip`);
fs.rmSync(zip, { force: true });
execFileSync('zip', ['-qr9', zip, name], { cwd: out });
const mb = (f) => (fs.statSync(f).size / 1048576).toFixed(1);
console.log(`Packed ${path.relative(here, zip)} (${mb(zip)} MB; bist-editor.html ${mb(path.join(dir, 'bist-editor.html'))} MB, ${inlined} files from the CDN put inside)`);
