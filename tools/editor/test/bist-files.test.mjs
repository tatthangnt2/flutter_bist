// Unit tests of projects made of many .bist files: imports, where an item is written, editing, new and deleted files, split
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const cli = path.join(path.dirname(url.fileURLToPath(import.meta.url)), '../../../bin/bist.mjs');
const { parseBist, patchBistFiles, patchBist, bistUnitAt, bistUnitFile, bistGroup, bistFileOf, splitBist, exportBist, importBist, jsonEquals, bistResolve, bistRelative, bistCompletions, parseBistUnit, validate } = await import(url.pathToFileURL(cli).href);

const FILES = {
  'project.bist': `// The whole app\nscript('Tất cả', id: 'all');\n`,
  'data.bist': `data(k: 1);\n`,
  'setting.bist': `setting(may: text('Máy', 'dev'));\n`,
  'components/common.bist': `// Shared steps
dangNhap(ten) => [
  input(ten, id: 'user'),
  tap('Đăng nhập'),
];

cho() => [wait(100)];
`,
  'screens/bai/sua.bist': `import '../../components/common.bist';

test('Sửa', id: 'sua', group: 'Màn bài viết', steps: [cho(), tap('Sửa')]);
`,
  'screens/bai/xoa.bist': `test('Xoá', id: 'xoa', group: 'Màn bài viết', steps: [tap('Xoá')]);\n`,
  'screens/loi.bist': `import '../components/common.bist';

// Only here
moMan() => [nav('/loi')];

suite('Lỗi', id: 'loi', units: [
  // a comment
  test('Một', id: 'loi.1', steps: [dangNhap('a'), moMan(), tap('X')]),
  test('Hai', id: 'loi.2', steps: [tap('Y')]),
]);
`,
  'workflows/chinh.bist': `import '../components/common.bist' as chung;

// About it
test('Luồng', id: 'luong', steps: [chung.dangNhap('b')]);
`,
};
const P = 'project.bist';
const opt = (files, file = P) => ({ file, project: P, read: (f) => files[f] ?? null, list: () => Object.keys(files) });
const parse = (files = FILES, file = P) => parseBist(files[file], opt(files, file));
const messages = (files, file) => parse(files, file).issues.map((i) => `${i.file ?? ''}:${i.line}:${i.col} ${i.message}`);
const ok = (files = FILES, file) => { const r = parse(files, file); assert.deepEqual(r.issues, []); return r.json; };
const clone = (x) => JSON.parse(JSON.stringify(x));
const patch = (json, files = FILES) => patchBistFiles(files[P], json, opt(files));
/** The files after a patch / split */
const applied = (files, r) => {
  const out = { ...files };
  for (const [a] of r.moved ?? []) delete out[a];
  for (const p of r.removed ?? []) delete out[p];
  for (const [k, v] of r.files) out[k || P] = v;
  if (r.text) out[P] = r.text;
  return out;
};
const group = (j, folder) => j.units.find((u) => u.id === `all.${folder}`);
const tree = (j) => j.units.map((u) => (u.units ? [u.name, tree(u)] : u.name));

describe('a project is put together from its files', () => {
  test('folders, groups, data, settings', () => {
    const j = ok();
    assert.deepEqual(validate(j, 'all.json'), []);
    assert.deepEqual(tree(j), [['Screens', [['Màn bài viết', ['Sửa', 'Xoá']], ['Lỗi', ['Một', 'Hai']]]], ['Workflows', ['Luồng']]]);
    assert.deepEqual([j.id, j.data, j.settings.map((s) => s.id)], ['all', { k: 1 }, ['may']]);
    assert.ok(!JSON.stringify(j).includes('"group"'));
  });
  test('order: the files said first, the others by name', () => {
    const f = { ...FILES, [P]: "script('Tất cả', id: 'all', order: ['screens/loi', 'screens/bai/xoa']);" };
    assert.deepEqual(tree(group(ok(f), 'screens')), [['Lỗi', ['Một', 'Hai']], ['Màn bài viết', ['Xoá', 'Sửa']]]);
    assert.ok(messages({ ...FILES, [P]: "script('Tất cả', id: 'all', order: ['screens/no']);" }).some((m) => m.includes('screens/no')));
  });
  test('a file without a test gives nothing to the tree', () => assert.equal(group(ok(), 'components'), undefined));
  test('each file only sees what it imports; its own function wins', () => {
    assert.match(messages({ ...FILES, 'screens/bai/xoa.bist': "test('Xoá', id: 'xoa', steps: [cho()]);" })[0], /^screens\/bai\/xoa\.bist:1:\d+ Unknown command "cho"/);
    const j = ok({ ...FILES, 'screens/bai/xoa.bist': "import '../../components/common.bist';\ncho() => [wait(5)];\ntest('Xoá', id: 'xoa', steps: [cho()]);" });
    assert.equal(group(j, 'screens').units.find((u) => u.id === 'xoa').steps[0].ms, 5);
  });
  test('paths are relative to the importing file', () => {
    assert.equal(bistResolve('a/b/c.bist', '../../d.bist'), 'd.bist');
    assert.equal(bistResolve('c.bist', '../d.bist'), '../d.bist');
    for (const [a, b] of [['a/b/c.bist', 'd.bist'], ['c.bist', 'd/e.bist'], ['a/x.bist', 'a/y.bist'], ['a/x.bist', 'b/y.bist']]) assert.equal(bistResolve(a, bistRelative(a, b)), b);
  });
  test('errors: not found, circle, two functions of one name, syntax error in another file, two items, the wrong item', () => {
    const at = (text, more = {}) => messages({ ...FILES, 'screens/loi.bist': text, ...more })[0];
    const t = "test('t', id: 't', steps: [back()]);";
    assert.match(at(`import 'no.bist';\n${t}`), /^screens\/loi\.bist:1:1 File not found: screens\/no\.bist/);
    assert.match(at(`import '../components/a.bist';\n${t}`, { 'components/a.bist': "import 'b.bist';\na() => [back()];", 'components/b.bist': "import 'a.bist';\nb() => [back()];" }), /→/);
    assert.match(at(`import '../components/a.bist';\nimport '../components/b.bist';\n${t}`, { 'components/a.bist': 'x() => [back()];', 'components/b.bist': 'x() => [wait(1)];' }), /^screens\/loi\.bist:2:1 x is declared in both/);
    assert.match(at("suite('a', "), /^screens\/loi\.bist:/);
    assert.match(at(`${t}\n${t}`), /^screens\/loi\.bist:2:1 /);
    assert.match(at("script('S', id: 's', units: []);"), /^screens\/loi\.bist:1:1 /);
    assert.ok(messages({ ...FILES, 'data.bist': t }).length);
    assert.ok(messages({ ...FILES, [P]: t }).length);
  });
  test('a problem in a shared function is reported once', () => {
    const m = messages({ ...FILES, 'components/common.bist': 'dangNhap(ten) => [tapp(ten)];\ncho() => [wait(1)];' });
    assert.equal(m.length, 1, m.join('\n'));
    assert.match(m[0], /^components\/common\.bist:1:19 Unknown command "tapp"/);
  });
  test('one name is declared once: in data or in setting', () => {
    const m = messages({ ...FILES, 'data.bist': "data(may: 'x');" });
    assert.equal(m.length, 1, m.join('\n'));
    assert.match(m[0], /may/);
  });
  test('names that are not declared, also in a file read on its own', () => {
    const f = (v) => ({ ...FILES, 'screens/bai/xoa.bist': `test('Xoá', id: 'xoa', steps: [tap(${v})]);\n` });
    for (const v of ['data.k', 'setting.may', "'{{setting.may}} {{data.k}}'"]) for (const file of [P, 'screens/bai/xoa.bist']) assert.deepEqual(messages(f(v), file), [], v);
    for (const v of ['data.no', 'setting.no', 'setting.k', 'data.may']) for (const file of [P, 'screens/bai/xoa.bist']) assert.equal(messages(f(v), file).length, 1, `${v} ${file}`);
  });
});

describe('one file on its own', () => {
  test('a test, suite or sequence is read with a script around it', () => {
    const r = parse(FILES, 'screens/loi.bist');
    assert.deepEqual([r.issues, r.unit, r.holds, r.json.id, r.json.units.length, r.json.units[0].name], [[], true, 'suite', 'loi', 1, 'Lỗi']);
  });
  test('data, settings and functions have no tree', () => {
    for (const [f, holds] of [['data.bist', 'data'], ['setting.bist', 'setting'], ['components/common.bist', undefined]]) {
      const r = parse(FILES, f);
      assert.deepEqual([r.issues, r.library, r.json, r.holds], [[], true, null, holds], f);
    }
  });
  test('a change of it; a second item does not fit in the file', () => {
    const src = FILES['screens/loi.bist'], o = opt(FILES, 'screens/loi.bist'), j = clone(ok(FILES, 'screens/loi.bist'));
    j.units[0].units[1].name = 'Hai đổi';
    assert.equal(patchBistFiles(src, j, o).text, src.replace("'Hai'", "'Hai đổi'"));
    j.units.push({ type: 'case', name: 'x', steps: [] });
    assert.equal(patchBistFiles(src, j, o), null);
  });
});

describe('where an item is, and editing it', () => {
  test('bistUnitAt, bistUnitFile, bistGroup, bistFileOf', () => {
    const j = ok(), at = (...p) => bistUnitAt(FILES[P], p.map((i) => ['units', i]), opt(FILES));
    const text = (x) => FILES[x.file].slice(x.from, x.to);
    assert.equal(at(0), null);
    assert.equal(at(0, 0), null);
    assert.deepEqual([bistGroup(j.units[0]), bistGroup(j.units[0].units[0]), bistGroup(j.units[0].units[1])], [{ folder: 'screens' }, { folder: 'screens', name: 'Màn bài viết' }, undefined]);
    const loi = at(0, 1), hai = at(0, 1, 1);
    assert.deepEqual([loi.whole, loi.file, bistUnitFile(j.units[0].units[1])], [true, 'screens/loi.bist', 'screens/loi.bist']);
    assert.deepEqual([!!hai.whole, hai.file, bistFileOf(j.units[0].units[1].units[1])], [false, 'screens/loi.bist', 'screens/loi.bist']);
    assert.match(text(hai), /^test\('Hai'/);
  });
  test('a change is written in the file of the item, the rest keeps its text', () => {
    const j = clone(ok()); group(j, 'screens').units[1].units[1].name = 'Hai đổi';
    const r = patch(j);
    assert.equal(r.text, FILES[P]);
    assert.deepEqual([...r.files], [['screens/loi.bist', FILES['screens/loi.bist'].replace("'Hai'", "'Hai đổi'")]]);
    assert.equal(patchBist(FILES[P], j, opt(FILES)), null);
  });
  test('data and settings are written in their files', () => {
    const j = clone(ok()); j.data = { k: 2 }; j.name = 'Khác';
    const r = patch(j), f = applied(FILES, r);
    assert.match(f['data.bist'], /k: 2/);
    assert.match(f[P], /\/\/ The whole app\nscript\('Khác', id: 'all'\);/);
    assert.ok(jsonEquals(ok(f), j));
  });
  test('a new item gets a new file, a deleted one takes its file along', () => {
    const j = clone(ok()); group(j, 'workflows').units.push({ type: 'case', id: 'moi', name: 'Mới', steps: [{ cmd: 'back' }] });
    const r = patch(j);
    assert.deepEqual([...r.files.keys()], ['workflows/moi.bist']);
    assert.ok(jsonEquals(ok(applied(FILES, r)), j));
    const k = clone(ok()); group(k, 'screens').units.splice(1, 1);
    const d = patch(k);
    assert.deepEqual([d.removed, d.files.size], [['screens/loi.bist'], 0]);
    assert.ok(jsonEquals(ok(applied(FILES, d)), k));
  });
  test('another order is written in project.bist', () => {
    const j = clone(ok()); group(j, 'screens').units.reverse();
    const r = patch(j), f = applied(FILES, r);
    assert.match(f[P], /\/\/ The whole app\nscript\([^]*order: \[/);
    assert.deepEqual([r.files.size, r.removed, tree(ok(f))[0][1][0][0]], [0, [], 'Lỗi']);
  });
  test('to another folder: the file moves, its imports follow', () => {
    const j = clone(ok()), s = group(j, 'screens');
    group(j, 'workflows').units.push(s.units.splice(1, 1)[0]);
    const r = patch(j), f = applied(FILES, r);
    assert.deepEqual([...r.moved], [['screens/loi.bist', 'workflows/loi.bist']]);
    assert.match(f['workflows/loi.bist'], /\/\/ a comment/);
    assert.deepEqual(tree(ok(f)), tree(j));
  });
  test('a new name of a group is written in all its files', () => {
    const j = clone(ok()); group(j, 'screens').units[0].name = 'Bài';
    const r = patch(j);
    assert.deepEqual([...r.files.keys()].sort(), ['screens/bai/sua.bist', 'screens/bai/xoa.bist']);
    for (const t of r.files.values()) assert.match(t, /group: 'Bài'/);
  });
  test('not possible: an item beside the folders, another name of a folder', () => {
    const a = clone(ok()); a.units.push({ type: 'case', name: 'x', steps: [] });
    assert.equal(patch(a), null);
    const b = clone(ok()); b.units[0].name = 'Màn';
    assert.equal(patch(b), null);
  });
  test('code of one item sees the functions of its own file', () => {
    const r = parse();
    assert.deepEqual(parseBistUnit("test('x', steps: [moMan(), dangNhap('q')])", r.files.get('screens/loi.bist').helpers).issues, []);
    assert.equal(parseBistUnit("test('x', steps: [moMan()])", r.helpers).issues.length, 1);
  });
  test('suggestions: names of the import', () => {
    const helpers = parse(FILES, 'workflows/chinh.bist').helpers.map((h) => h.name), src = "test('t', steps: [chung.";
    assert.ok(bistCompletions(src, src.length, { helpers }).items.some((i) => i.text === 'dangNhap'));
  });
});

describe('split', () => {
  const split = (files, p, target) => splitBist(files[P], p, target, opt(files));
  test('a test becomes its own file, with its imports and functions', () => {
    const r = split(FILES, [['units', 0], ['units', 1], ['units', 0]], 'screens/mot.bist');
    assert.ok(!r.error, r.error);
    const f = applied(FILES, r);
    assert.deepEqual([...r.files.keys()].sort(), ['screens/loi.bist', 'screens/mot.bist']);
    assert.match(f['screens/mot.bist'], /^import '\.\.\/components\/common\.bist';[^]*moMan\(\) =>[^]*test\('Một', id: 'loi\.1'/);
    assert.doesNotMatch(f['screens/loi.bist'], /common\.bist|moMan/);
    assert.deepEqual(tree(ok(f))[0], ['Screens', [['Màn bài viết', ['Sửa', 'Xoá']], ['Lỗi', ['Hai']], 'Một']]);
  });
  test('a function both files need is copied, and said', () => {
    const f = { ...FILES, 'screens/loi.bist': FILES['screens/loi.bist'].replace("[tap('Y')]", '[moMan()]') };
    assert.match(split(f, [['units', 0], ['units', 1], ['units', 0]], 'screens/mot').notes[0], /moMan: used in both files/);
  });
  test('refused', () => {
    const one = [['units', 0], ['units', 1], ['units', 0]];
    assert.match(split(FILES, [['units', 0], ['units', 1]], 'screens/x.bist').error, /already in its own file/);
    assert.match(split(FILES, one, 'workflows/chinh.bist').error, /already exists/);
    assert.match(split(FILES, one, 'x.bist').error, /Put it in components, screens, workflows/);
    assert.match(splitBist("script('S', id: 's', units: [test('a', id: 'a', steps: [back()]), test('b', steps: [back()])]);", [['units', 0]], 'a.bist', { file: 's.bist' }).error, /Only a project/);
  });
});

test('import into a folder makes a file; export writes out what comes from other files', () => {
  const e = exportBist(FILES[P], [['units', 1], ['units', 0]], opt(FILES));
  assert.equal(e.expanded, true);
  assert.doesNotMatch(e.text, /import/);
  const r = importBist(FILES[P], [['units', 0]], 0, e.text, opt(FILES));
  assert.ok(!r.error, r.error);
  assert.ok([...r.files.keys()].some((p) => /^screens\/\w+\.bist$/.test(p)));
  assert.match(importBist(FILES[P], [], 0, e.text, opt(FILES)).error, /Choose a folder of the project/);
});

describe('command line', () => {
  const run = (files, args) => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-'));
    for (const [f, t] of Object.entries({ 'api/.gitkeep': '', ...files })) { fs.mkdirSync(path.dirname(path.join(dir, f)), { recursive: true }); fs.writeFileSync(path.join(dir, f), t); }
    const r = spawnSync(process.execPath, [cli, ...args], { cwd: dir, encoding: 'utf8' });
    const json = fs.existsSync(path.join(dir, 'out')) ? fs.readdirSync(path.join(dir, 'out')).sort() : [];
    return { ...r, dir, json, read: (f) => fs.readFileSync(path.join(dir, f), 'utf8') };
  };
  const S = (id, steps = 'back()') => `script('S', id: '${id}', units: [test('t', id: '${id}.t', steps: [${steps}])]);`;
  test('a project gives one .json', () => {
    const r = run(FILES, ['.', 'out']);
    assert.equal(r.status, 0, r.stderr);
    assert.deepEqual(r.json, ['all.json']);
  });
  test('scripts outside a project: one .json each, files of functions aside; --entry: only one', () => {
    const f = { 'chung.bist': 'x() => [back()];', 'a.bist': `import 'chung.bist';\n${S('a', 'x()')}`, 'b.bist': S('b') };
    const r = run(f, ['.', 'out']);
    assert.equal(r.status, 0, r.stderr);
    assert.deepEqual(r.json, ['a.json', 'b.json']);
    assert.match(r.stdout, /chung\.bist: Only functions/);
    assert.deepEqual(run(f, ['.', 'out', '--entry', 'a.bist']).json, ['a.json']);
    assert.equal(run(f, ['.', 'out', '--entry', 'x.bist']).status, 1);
  });
  test('a problem in a shared file is said once, with its file; nothing is written', () => {
    const r = run({ ...FILES, 'components/common.bist': 'dangNhap(ten) => [tapp(ten)];\ncho() => [wait(1)];' }, ['.', 'out']);
    assert.equal(r.status, 1);
    assert.equal(r.stderr.match(/components\/common\.bist:1:19: Unknown command "tapp"/g).length, 1, r.stderr);
    assert.deepEqual(r.json, []);
  });
  test('sub-folders; two files of one name; runTest of another file', () => {
    assert.deepEqual(run({ 'a/x.bist': S('x'), 'b/y.bist': S('y', "runTest('x.t')") }, ['.', 'out']).json, ['x.json', 'y.json']);
    assert.match(run({ 'a/x.bist': S('x'), 'b/x.bist': S('x') }, ['.', 'out']).stderr, /both be written to x\.json/);
    assert.match(run({ 'a/x.bist': S('x'), 'b/y.bist': S('y', "runTest('no')") }, ['.', 'out']).stderr, /no item has this id/);
  });
  test('--split', () => {
    const r = run(FILES, ['--split', 'project.bist', 'loi.1', 'screens/mot.bist']);
    assert.equal(r.status, 0, r.stderr);
    assert.match(r.read('screens/mot.bist'), /^import[^]*test\('Một'/);
    assert.doesNotMatch(r.read('screens/loi.bist'), /'Một'/);
  });
});

describe('layout of a changed script', () => {
  test('one per line only where it was written so (a comma after the last one)', () => {
    const add = (src) => { const j = clone(parseBist(src).json); j.units.push({ type: 'case', name: 'B', steps: [{ cmd: 'back' }] }); return patchBist(src, j); };
    assert.match(add("script('S', id: 's', units: [\n  test('A', steps: [back()]),\n]);\n"), /^script\('S', id: 's', units: \[\n  test\('A', steps: \[back\(\)\]\),\n  test\('B', steps: \[back\(\)\]\),\n\]\);\n$/);
    assert.match(add("script(\n  'S',\n  id: 's',\n  units: [test('A', steps: [back()])],\n);\n"), /^script\(\n  'S',\n  id: 's',\n  units: \[\n/);
  });
});
