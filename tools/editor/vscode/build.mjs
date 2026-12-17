// Builds the VS Code extension: media/bist.mjs, media/bist-editor.html (bin/editor.html with CodeMirror inside, a CSP and a nonce on every
// script) and ../out/bist-editor-vscode-<version>.vsix.   npm run vsix   (in tools/editor, after `npm run build`)
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { offlineHtml, root } from '../offline.mjs';

const here = path.dirname(fileURLToPath(import.meta.url));
let { html } = await offlineHtml();
html = html.replace('<meta charset="utf-8">', '<meta charset="utf-8">\n<meta http-equiv="Content-Security-Policy" content="{{csp}}">');
html = html.replace(/<script(?=[\s>])/g, '<script nonce="{{nonce}}"');
if (/ on[a-z]+="/i.test(html)) throw new Error('editor.html has an inline event handler (on…="…"): the CSP blocks it');
fs.mkdirSync(path.join(here, 'media'), { recursive: true });
fs.writeFileSync(path.join(here, 'media', 'bist-editor.html'), html);
// Reads and corrects the imports when a file is renamed in the Explorer
fs.copyFileSync(path.join(root, 'bin', 'bist.mjs'), path.join(here, 'media', 'bist.mjs'));
fs.copyFileSync(path.join(root, 'LICENSE'), path.join(here, 'LICENSE'));
if (process.argv.includes('--no-package')) process.exit(0);
const version = JSON.parse(fs.readFileSync(path.join(here, 'package.json'), 'utf8')).version;
const vsix = path.join(here, '..', 'out', `bist-editor-vscode-${version}.vsix`);
execFileSync('npx', ['--yes', '@vscode/vsce@3', 'package', '--no-dependencies', '--skip-license', '-o', vsix], { cwd: here, stdio: 'inherit' });
console.log(`Packed ${path.relative(path.join(here, '..'), vsix)}`);
