// Unit tests of renaming / moving files and of exporting / importing one item
import assert from 'node:assert/strict';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const cli = path.join(path.dirname(url.fileURLToPath(import.meta.url)), '../../../bin/bist.mjs');
const { parseBist, moveBist, bistImporters, exportBist, importBist, jsonEquals, toBist, patchBist } = await import(url.pathToFileURL(cli).href);
const FILES = {
  'chung.bist': 'dangNhap(ten) => [tap(ten)];\n',
  'bai_viet.bist': "import 'chung.bist';\nmo() => [nav('/bai')];\nmain() => script('Bài', id: 'bai_viet', units: [\n  // giữ\n  test('Một', id: 'b.1', steps: [mo(), tap('A')]),\n  test('Hai', id: 'b.2', steps: [dangNhap('x')]),\n]);\n",
  'main.bist': "import 'bai_viet.bist' as bai;\nimport 'chung.bist';\nmain() => script('M', id: 'main', units: [\n  bai.main(),\n  test('T', id: 't', steps: [runTest('bai_viet'), runTest('b.1')]),\n]);\n",
};
const map = (o = FILES) => new Map(Object.entries(o));
const opts = (o = FILES) => ({ file: 'main.bist', read: (p) => (o instanceof Map ? o.get(p) : o[p]) });
const after = (files, moves, r) => new Map([...files].map(([p, t]) => [moves.get(p) ?? p, t]).concat([...r.files]));

describe('moveBist', () => {
  test('a file into a sub-folder: imports to it and in it', () => {
    const moves = new Map([['bai_viet.bist', 'tinh_nang/bai_viet.bist']]), r = moveBist(map(), moves), now = after(map(), moves, r);
    assert.deepEqual([...r.files.keys()].sort(), ['main.bist', 'tinh_nang/bai_viet.bist']);
    assert.match(now.get('main.bist'), /^import 'tinh_nang\/bai_viet\.bist' as bai;\nimport 'chung\.bist';/);
    assert.match(now.get('tinh_nang/bai_viet.bist'), /^import '\.\.\/chung\.bist';/);
    assert.ok(jsonEquals(parseBist(now.get('main.bist'), opts(now)).json, parseBist(FILES['main.bist'], opts()).json));
  });
  test('a new name: id of the script and runTest follow', () => {
    const r = moveBist(map(), new Map([['bai_viet.bist', 'bai_dang.bist']]));
    assert.match(r.files.get('bai_dang.bist'), /id: 'bai_dang'/);
    assert.match(r.files.get('main.bist'), /import 'bai_dang\.bist' as bai;[^]*runTest\('bai_dang'\), runTest\('b\.1'\)/);
    assert.equal(r.notes.length, 1);
    assert.match(moveBist(map(), new Map([['bai_viet.bist', 'bài.bist']])).notes[0], /can't be an id/);
  });
  test('a whole folder: imports between its files stay', () => {
    const f = { 'a/x.bist': "import 'y.bist';\nimport '../z.bist';\nx() => [back()];", 'a/y.bist': 'y() => [back()];', 'z.bist': 'z() => [back()];' };
    const r = moveBist(map(f), new Map([['a/x.bist', 'b/c/x.bist'], ['a/y.bist', 'b/c/y.bist']]));
    assert.deepEqual([...r.files], [['b/c/x.bist', "import 'y.bist';\nimport '../../z.bist';\nx() => [back()];"]]);
  });
  test('taken names (upper / lower case is the same on most disks), swapping, the case of a name', () => {
    assert.match(moveBist(map(), new Map([['bai_viet.bist', 'Chung.bist']])).error, /already exists/);
    assert.ok(!moveBist(map(), new Map([['chung.bist', 'Chung.bist']])).error);
    assert.ok(!moveBist(map(), new Map([['chung.bist', 'bai_viet.bist'], ['bai_viet.bist', 'chung.bist']])).error);
  });
  test('a file with errors gets its imports corrected too; text in strings and comments stays', () => {
    const f = { 'a.bist': 'a() => [back()];', 'b.bist': "import 'a.bist';\n// import 'a.bist';\nmain() => script('a.bist', 'oops\n" };
    assert.equal(moveBist(map(f), new Map([['a.bist', 'c.bist']])).files.get('b.bist'), "import 'c.bist';\n// import 'a.bist';\nmain() => script('a.bist', 'oops\n");
  });
  test('bistImporters', () => {
    assert.deepEqual(bistImporters(map(), 'chung.bist').sort(), ['bai_viet.bist', 'main.bist']);
    assert.deepEqual(bistImporters(map(), 'main.bist'), []);
  });
});

describe('exportBist / importBist', () => {
  const src = "mo() => [nav('/a')];\nmain() => script('S', id: 's', settings: [BistSetting.text('may', 'Máy', 'dev')], units: [\n  suite('N', id: 'n', units: [\n    // giữ\n    test('A', id: 'a', steps: [mo(), tap(data('may'))]),\n    test('B', id: 'b', steps: [back()]),\n  ]),\n]);\n".replace("data('may')", "dataValue('may')");
  const one = { file: 's.bist' };
  const without = (p) => { const j = parseBist(src).json; let l = j; for (const [k, i] of p.slice(0, -1)) l = l[k][i]; l.units.splice(p.at(-1)[1], 1); return toBist(j); };
  for (const [what, p] of [['a suite', [['units', 0]]], ['a test', [['units', 0], ['units', 0]]]]) test(`back where it was: ${what}`, () => {
    const e = exportBist(src, p, one);
    assert.equal(e.expanded, false, e.error);
    assert.match(e.text, /mo\(\) => \[nav/);
    assert.equal(parseBist(e.text).issues.length, 0);
    const cut = without(p);
    const r = importBist(cut, p.slice(0, -1), p.at(-1)[1], e.text, one);
    assert.ok(r.files, r.error);
    assert.match(r.files.get(''), /mo\(\) => \[nav[^]*mo\(\)/);
    assert.ok(jsonEquals(parseBist(r.files.get('')).json, parseBist(src).json), r.files.get(''));
  });
  test('used ids get a number', () => {
    const e = exportBist(src, [['units', 0]], one), r = importBist(src, [], 1, e.text, one);
    assert.ok(r.files, r.error);
    const j = parseBist(r.files.get('')).json;
    assert.deepEqual([j.units[1].id, ...j.units[1].units.map((u) => u.id)], ['n_2', 'a_2', 'b_2']);
    assert.match(r.notes[0], /n → n_2/);
  });
  test('what comes from other files is written out', () => {
    const e = exportBist(FILES['main.bist'], [['units', 0]], opts());
    assert.equal(e.expanded, true);
    assert.doesNotMatch(e.text, /import/);
    const back = importBist("main() => script('Z', id: 'z', units: []);", [], 0, e.text, { file: 'z.bist' });
    assert.ok(jsonEquals(parseBist(back.files.get('')).json.units[0], parseBist(FILES['main.bist'], opts()).json.units[0]));
  });
  test('into a suite written in another file; a .json of the app; what can not be read', () => {
    const e = exportBist(src, [['units', 0], ['units', 1]], one), r = importBist(FILES['main.bist'], [['units', 0]], 1, e.text, opts());
    assert.ok(r.files, r.error);
    assert.equal(r.files.get(''), FILES['main.bist']);
    assert.match(r.files.get('bai_viet.bist'), /\/\/ giữ[^]*'b\.1'[^]*id: 'b',[^]*'b\.2'/);
    assert.ok(importBist(src, [], 0, JSON.stringify(parseBist("main() => script('J', id: 'j', units: [test('x', id: 'j.x', steps: [back()])]);").json), one).files);
    assert.match(importBist(src, [], 0, 'f() => [back()];', one).error, /only functions/);
    assert.match(importBist(src, [], 0, 'nope(', one).error, /line 1/);
    assert.match(importBist(src, [], 0, FILES['main.bist'], one).error, /can't be read/);
  });
  test('a file for another app is taken too', () => {
    const t = "main() => script('J', id: 'j', appIds: {'ios:other': ''}, units: [test('x', id: 'j.x', steps: [back()])]);";
    assert.ok(importBist(src, [], 1, t, one).files);
  });
});

test('comments and blank lines between the items stay when the list changes', () => {
  const src = "main() => script('S', id: 's', units: [\n  // first\n  // two lines\n  test('A', id: 'a', steps: [back()]), // after A\n\n  // above B\n  test('B', id: 'b', steps: [back()]),\n  test('C', id: 'c', steps: [back()]), /* after C */\n  // the end\n]);\n";
  const change = (fn) => { const j = JSON.parse(JSON.stringify(parseBist(src).json)); fn(j.units); return patchBist(src, j); };
  const body = (t) => t.split('\n').slice(1, -2).join('\n');
  const N = { type: 'case', name: 'N', steps: [{ cmd: 'back' }] };
  assert.equal(body(change((u) => u.splice(1, 0, N))), "  // first\n  // two lines\n  test('A', id: 'a', steps: [back()]), // after A\n  test('N', steps: [back()]),\n\n  // above B\n  test('B', id: 'b', steps: [back()]),\n  test('C', id: 'c', steps: [back()]), /* after C */\n  // the end");
  assert.equal(body(change((u) => u.splice(1, 1))), "  // first\n  // two lines\n  test('A', id: 'a', steps: [back()]), // after A\n  test('C', id: 'c', steps: [back()]), /* after C */\n  // the end");
  assert.equal(body(change((u) => u.reverse())), "  test('C', id: 'c', steps: [back()]), /* after C */\n  // the end\n\n  // above B\n  test('B', id: 'b', steps: [back()]),\n  // first\n  // two lines\n  test('A', id: 'a', steps: [back()]), // after A");
  assert.match(change((u) => u.splice(2, 1)), /test\('B', id: 'b', steps: \[back\(\)\]\),\n  \/\/ the end\n\]/);
});

describe('patchBist: text of the items that move', () => {
  const SRC = `main() => script('One', id: 'one', units: [
  // Log in first
  suite('Login', id: 'login', units: [
    test('First', id: 'one.1', steps: [
      tap('Save'), // keep me
      expect('Saved'),
    ]),
    // about the second
    test('Second', id: 'one.2', steps: [tap('Cancel')]),
  ]),
  suite('Empty', id: 'empty', units: [
    test('Third', id: 'one.3', steps: [tap('Close')]), // third
  ]),
]);
`;
  const change = (fn) => { const j = JSON.parse(JSON.stringify(parseBist(SRC).json)); fn(j); const t = patchBist(SRC, j); assert.ok(t, 'patched'); assert.ok(jsonEquals(parseBist(t).json, j)); return t; };
  test('into another suite: its comments go along, the others stay', () => {
    const t = change((j) => j.units[1].units.push(j.units[0].units.shift()));
    for (const c of ['// Log in first', '// keep me', '// about the second', '// third']) assert.equal(t.split(c).length, 2, c);
    assert.match(t, /\/\/ third\n {4}test\('First', id: 'one\.1', steps: \[\n {6}tap\('Save'\), \/\/ keep me/);
  });
  test('out of its suite and to the top', () => {
    const t = change((j) => j.units.unshift(j.units[0].units.shift()));
    assert.match(t, /units: \[\n {2}test\('First', id: 'one\.1', steps: \[\n {4}tap\('Save'\), \/\/ keep me\n {4}expect/);
    assert.match(t, /\/\/ about the second/);
  });
  test('a copy under new ids', () => {
    const t = change((j) => { const c = JSON.parse(JSON.stringify(j.units[0])); c.name = "Login's copy"; c.id = 'login_2'; c.units.forEach((u) => { u.id += '_2'; }); j.units.splice(1, 0, c); });
    assert.equal(t.split('// keep me').length, 3);
    assert.match(t, /suite\("Login's copy", id: 'login_2'|suite\('Login\\'s copy', id: 'login_2'/);
    assert.match(t, /id: 'one\.1_2', steps: \[\n {6}tap\('Save'\), \/\/ keep me/);
  });
  test('imported under new ids', () => {
    const r = importBist(SRC, [], 2, "// about it\nopen() => [nav('/x')];\nmain() => script('In', id: 'in', units: [\n  test('A', id: 'one.1', steps: [open(), tap('A')]), // why\n]);\n", { file: 'one.bist' });
    assert.ok(!r.error, r.error);
    const t = r.files.get('');
    assert.match(t, /id: 'one\.1_2', steps: \[open\(\), tap\('A'\)\]\), \/\/ why/);
    assert.match(t, /open\(\) =>/);
    assert.deepEqual(r.notes.length, 1);
  });
});
