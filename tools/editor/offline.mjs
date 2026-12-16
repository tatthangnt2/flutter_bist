// bin/editor.html with the CDN files (CodeMirror) put inside: works with no internet (the zip for testers, the VS Code extension).
// The CDN files are kept in out/cdn-cache (pinned versions: the same file forever).
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const here = path.dirname(fileURLToPath(import.meta.url));
export const root = path.resolve(here, '..', '..');
const cache = path.join(here, 'out', 'cdn-cache');

/** Text of a CDN file, from out/cdn-cache or downloaded once */
async function cdn(url) {
  fs.mkdirSync(cache, { recursive: true });
  const file = path.join(cache, url.replace(/^https?:\/\//, '').replace(/[^a-zA-Z0-9._-]/g, '_'));
  if (fs.existsSync(file)) return fs.readFileSync(file, 'utf8');
  const res = await fetch(url);
  if (!res.ok) throw new Error(`HTTP ${res.status}: ${url}`);
  const text = await res.text();
  fs.writeFileSync(file, text);
  return text;
}

/** → { html, inlined } */
export async function offlineHtml() {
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
  return { html, inlined };
}
