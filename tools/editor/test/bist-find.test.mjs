// Unit tests of searching and replacing in every file of the folder
import assert from 'node:assert/strict';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const cli = path.join(path.dirname(url.fileURLToPath(import.meta.url)), '../../../bin/bist.mjs');
const { findBist, replaceBist } = await import(url.pathToFileURL(cli).href);
const FILES = {
  'chung.bist': "moTrang(ten) => [tap(ten)];\n",
  'main.bist': "import 'chung.bist';\nmain() => script('Đăng nhập', id: 'main', units: [\n  test('Đăng', id: 'a.1', steps: [moTrang('Đăng'), tap('đăng ký')]),\n]);\n",
};
const map = () => new Map(Object.entries(FILES));
const at = (r) => r.hits.map((h) => `${h.file}:${h.line}:${h.col}`);

describe('findBist', () => {
  test('every file, with line, column and place in the text', () => {
    const r = findBist(map(), 'motrang');
    assert.deepEqual(at(r), ['chung.bist:1:1', 'main.bist:3:35']);
    for (const h of r.hits) assert.equal(FILES[h.file].slice(h.from, h.to), 'moTrang');
    assert.equal(r.more, false);
  });
  test('match case, whole words with Vietnamese letters', () => {
    assert.equal(findBist(map(), 'đăng').hits.length, 4);
    assert.equal(findBist(map(), 'đăng', { case: true }).hits.length, 1);
    assert.equal(findBist(map(), 'ăng', { word: true }).hits.length, 0);
    assert.equal(findBist(map(), 'đăng', { word: true }).hits.length, 4);
  });
  test('text is taken as it is, a wrong regex says so, empty matches are skipped', () => {
    assert.equal(findBist(map(), "a.1'").hits.length, 1);
    assert.equal(findBist(map(), 'a(1').hits.length, 0);
    assert.ok(findBist(map(), '(', { regex: true }).error);
    assert.equal(findBist(map(), 'x*', { regex: true }).hits.length, 0);
    assert.equal(findBist(map(), '', {}).hits.length, 0);
  });
  test('limit', () => {
    const r = findBist(map(), 'a', { limit: 3 });
    assert.equal(r.hits.length, 3); assert.equal(r.more, true);
  });
});

describe('replaceBist', () => {
  const run = (q, o, rep, pick = () => true) => { const f = map(), r = findBist(f, q, o, rep); return replaceBist(f, r.hits.filter(pick)); };
  test('a function and its calls in all files', () => {
    const r = run('moTrang', {}, 'vaoTrangChu');
    assert.deepEqual([...r.files.keys()], ['chung.bist', 'main.bist']);
    assert.match(r.files.get('main.bist'), /steps: \[vaoTrangChu\('Đăng'\)/);
    assert.deepEqual(r.broken, []);
  });
  test('only some hits; a file that still uses the old name is reported', () => {
    const r = run('moTrang', {}, 'x', (h) => h.file === 'chung.bist');
    assert.deepEqual([...r.files.keys()], ['chung.bist']);
    assert.deepEqual(r.broken.map((b) => b.file), ['main.bist']);
  });
  test('a quote that ends the text is reported', () => {
    assert.equal(run('đăng ký', {}, "đăng 'ký").broken[0].file, 'main.bist');
  });
  test('regex: parts, text around the match; plain text: $ is a letter', () => {
    assert.match(run("tap\\('(.*?)'\\)", { regex: true }, "see('$1')").files.get('main.bist'), /see\('đăng ký'\)/);
    assert.match(run("(?<=id: ')a\\.(\\d)", { regex: true }, 'bai.$1$1').files.get('main.bist'), /id: 'bai\.11'/);
    assert.match(run('đăng ký', {}, '$& $1').files.get('main.bist'), /tap\('\$& \$1'\)/);
  });
  test('several on one line, other length, deleting, nothing changed', () => {
    assert.match(run('đăng', {}, 'Vào trang').files.get('main.bist'), /test\('Vào trang', id: 'a\.1', steps: \[moTrang\('Vào trang'\), tap\('Vào trang ký'\)\]/);
    assert.match(run(' ký', {}, '').files.get('main.bist'), /tap\('đăng'\)/);
    assert.equal(run('a.1', {}, 'a.1').files.size, 0);
  });
});
