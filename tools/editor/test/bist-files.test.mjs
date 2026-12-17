// Unit tests of scripts made of several .bist files (import, main() of another file, editing, split / merge, export)
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const cli = path.join(path.dirname(url.fileURLToPath(import.meta.url)), '../../../bin/bist.mjs');
const { parseBist, patchBistFiles, patchBist, bistUnitAt, splitBist, mergeBist, jsonEquals, bistResolve, bistRelative, bistCompletions, parseBistUnit, validate } = await import(url.pathToFileURL(cli).href);

const FILES = {
  'chung.bist': `// Shared steps
dangNhap(ten) => [
  input(ten, id: 'user'),
  tap('Đăng nhập'),
];

cho() => [wait(100)];
`,
  'loi.bist': `import 'chung.bist';

// Only here
moMan() => [nav('/loi')];

main() => script('Lỗi', id: 'loi', data: {'k': 1}, settings: [BistSetting.text('may', 'Máy', 'dev')], units: [
  // a comment
  test('Một', id: 'loi.1', steps: [dangNhap('a'), moMan(), tap('X')]),
  test('Hai', id: 'loi.2', steps: [tap('Y')]),
]);
`,
  'main.bist': `import 'chung.bist' as chung;
import 'loi.bist' as loi;

main() => script('Tất cả', id: 'main', units: [
  test('Đầu', id: 'dau', steps: [chung.dangNhap('b')]),
  loi.main(), // keep me
]);
`,
};
const opt = (files, file = 'main.bist') => ({ file, read: (f) => files[f] ?? null });
const parse = (files = FILES, file = 'main.bist') => parseBist(files[file], opt(files, file));
const messages = (files, file) => parse(files, file).issues.map((i) => `${i.file ?? ''}:${i.line}:${i.col} ${i.message}`);
const ok = (files = FILES, file) => { const r = parse(files, file); assert.deepEqual(r.issues, []); return r.json; };
const clone = (x) => JSON.parse(JSON.stringify(x));
const patch = (json, files = FILES) => patchBistFiles(files['main.bist'], json, opt(files));
/** The files after a patch / split / merge give [json] */
const applied = (files, r, file = 'main.bist') => { const out = { ...files }; for (const [k, v] of r.files) out[k || file] = v; if (r.text) out[file] = r.text; return out; };

describe('import', () => {
  test('functions and main() of other files', () => {
    const j = ok();
    assert.deepEqual(validate(j, 'main.bist'), []);
    assert.deepEqual(j.units[0].steps.map((s) => s.cmd), ['input', 'tap']);
    const loi = j.units[1];
    assert.deepEqual([loi.type, loi.id, loi.name, loi.data], ['suite', 'loi', 'Lỗi', { k: 1 }]);
    assert.deepEqual(loi.units[0].steps.map((s) => s.cmd), ['input', 'tap', 'nav', 'tap']);
    assert.deepEqual(j.settings.map((s) => s.id), ['may']);
    assert.ok(!('settings' in loi) && !('appIds' in loi));
  });
  test('each file only sees what it imports', () => {
    assert.match(messages({ ...FILES, 'main.bist': `import 'loi.bist';\nmain() => script('S', id: 'main', units: [test('t', steps: [cho()])]);` })[0], /Unknown command "cho"/);
  });
  test("a file's own function wins over an imported one", () => {
    const j = ok({ ...FILES, 'main.bist': `import 'chung.bist';\ncho() => [wait(5)];\nmain() => script('S', id: 'main', units: [test('t', steps: [cho()])]);` });
    assert.equal(j.units[0].steps[0].ms, 5);
  });
  test('paths are relative to the importing file', () => {
    const f = { 'a/main.bist': `import '../b/x.bist' as x;\nmain() => script('S', id: 'main', units: [x.main()]);`, 'b/x.bist': `import 'y.bist';\nmain() => script('X', id: 'x', units: [test('t', steps: [y()])]);`, 'b/y.bist': 'y() => [back()];' };
    assert.equal(ok(f, 'a/main.bist').units[0].units[0].steps[0].cmd, 'back');
    assert.equal(bistResolve('a/b/c.bist', '../../d.bist'), 'd.bist');
    assert.equal(bistResolve('c.bist', '../d.bist'), '../d.bist');
    for (const [a, b] of [['a/b/c.bist', 'd.bist'], ['c.bist', 'd/e.bist'], ['a/x.bist', 'a/y.bist'], ['a/x.bist', 'b/y.bist']]) assert.equal(bistResolve(a, bistRelative(a, b)), b);
  });
  test('errors: not found, circle, two functions of one name, no main, twice, syntax error in another file', () => {
    const main = (head, units) => `${head}\nmain() => script('S', id: 'main', units: [${units}]);`;
    const t = "test('t', steps: [back()])";
    assert.match(messages({ 'main.bist': main("import 'no.bist';", t) })[0], /^:1:1 File not found: no\.bist/);
    assert.match(parseBist(main("import 'no.bist';", t)).issues[0].message, /open the folder/);
    assert.match(messages({ 'main.bist': main("import 'a.bist';", t), 'a.bist': "import 'b.bist';\na() => [back()];", 'b.bist': "import 'a.bist';\nb() => [back()];" })[0], /^b\.bist:1:1 .*a\.bist → b\.bist → a\.bist/);
    assert.match(messages({ 'main.bist': main("import 'a.bist';\nimport 'b.bist';", t), 'a.bist': 'x() => [back()];', 'b.bist': 'x() => [wait(1)];' })[0], /^:2:1 x is declared in both a\.bist and b\.bist/);
    assert.match(messages({ ...FILES, 'main.bist': main("import 'chung.bist' as c;", 'c.main()') })[0], /chung\.bist has no main\(\)/);
    assert.match(messages({ ...FILES, 'main.bist': main("import 'loi.bist' as l;", 'l.main(), l.main()') })[0], /already part of this script/);
    const r = parse({ ...FILES, 'loi.bist': 'main() => script(' });
    assert.equal(r.issues[0].file, 'loi.bist');
    assert.deepEqual([r.issues[0].at.line, r.issues[0].at.col], [2, 1]);
  });
  test('settings: the same one twice is fine, a different one is an error', () => {
    const a = (d) => `main() => script('A', id: 'a', settings: [BistSetting.text('may', 'Máy', '${d}')], units: [test('t', steps: [back()])]);`;
    const f = (d) => ({ ...FILES, 'a.bist': a(d), 'main.bist': `import 'a.bist' as a;\nimport 'loi.bist' as loi;\nmain() => script('S', id: 'main', units: [a.main(), loi.main()]);` });
    assert.equal(ok(f('dev')).settings.length, 1);
    assert.match(messages(f('prod'))[0], /Setting "may" of loi\.bist differs from the one of a\.bist/);
  });
  test('data that a setting of another file wins over: a warning', () => {
    const r = parse({ ...FILES, 'main.bist': FILES['main.bist'].replace("id: 'main',", "id: 'main', data: {'may': 'x'},") });
    assert.deepEqual(r.issues, []);
    assert.match(r.warnings[0].message, /data "may" is never used/);
  });
  test('apps: the other script must be for every app of this one', () => {
    const loi = FILES['loi.bist'].replace("id: 'loi',", "id: 'loi', appIds: {'android:a': ''},");
    assert.match(messages({ ...FILES, 'loi.bist': loi })[0], /give this script appIds/);
    const main = (ids) => FILES['main.bist'].replace("id: 'main',", `id: 'main', appIds: {${ids}},`);
    ok({ ...FILES, 'loi.bist': loi, 'main.bist': main("'android:a': '2'") });
    assert.match(messages({ ...FILES, 'loi.bist': loi, 'main.bist': main("'android:a': '', 'ios:a': ''") })[0], /not for ios:a/);
  });
  test('pre / after units still run once: a sequence', () => {
    const f = { 'main.bist': `import 'x.bist' as x;\nmain() => script('S', id: 'main', units: [x.main()]);`, 'x.bist': `main() => script('X', id: 'x', pre: [test('Vào', id: 'vao', steps: [back()])], after: [test('Ra', steps: [wait(1)])], units: [test('t', id: 't', steps: [tap('A')])]);` };
    const u = ok(f).units[0];
    assert.equal(u.type, 'sequence');
    assert.deepEqual(u.units.map((x) => [x.type, x.name]), [['case', 'Vào'], ['suite', 'Tests']]);
    assert.deepEqual(u.after.map((s) => s.cmd), ['wait']);
    assert.deepEqual(validate(ok(f), 'main.bist'), []);
    // … and it can still be edited
    const j = clone(ok(f)); j.units[0].name = 'Đổi'; j.units[0].units[1].units[0].name = 't2';
    const r = patch(j, f);
    assert.deepEqual([...r.files.keys()], ['x.bist']);
    assert.ok(jsonEquals(ok(applied(f, r)), j));
  });
});

describe('where an item is, and editing it', () => {
  test('bistUnitAt', () => {
    const at = (...p) => bistUnitAt(FILES['main.bist'], p.map((i) => ['units', i]), opt(FILES));
    const dau = at(0);
    assert.equal(dau.file, undefined);
    assert.match(FILES['main.bist'].slice(dau.from, dau.to), /^test\('Đầu'/);
    assert.deepEqual([at(1).main, at(1).file, at(1).via.name], [true, 'loi.bist', 'loi.main']);
    const hai = at(1, 1);
    assert.equal(hai.via, null);
    assert.match(FILES['loi.bist'].slice(hai.from, hai.to), /^test\('Hai'/);
    // A file changed: read again
    const f = { ...FILES, 'loi.bist': '// longer\n' + FILES['loi.bist'] };
    assert.match(f['loi.bist'].slice(...Object.values(bistUnitAt(f['main.bist'], [['units', 1], ['units', 1]], opt(f))).slice(1, 3)), /^test\('Hai'/);
  });
  test('a change is written in the file of the item, the rest keeps its text', () => {
    const j = clone(ok()); j.units[1].units[1].name = 'Hai đổi';
    const r = patch(j);
    assert.equal(r.text, FILES['main.bist']);
    assert.deepEqual([...r.files], [['loi.bist', FILES['loi.bist'].replace("'Hai'", "'Hai đổi'")]]);
    assert.equal(patchBist(FILES['main.bist'], j, opt(FILES)), null);
  });
  test('the other script itself: name, id, data', () => {
    const j = clone(ok()); Object.assign(j.units[1], { name: 'Lỗi cũ', data: { k: 2 } });
    const r = patch(j);
    assert.equal(r.text, FILES['main.bist']);
    assert.match(r.files.get('loi.bist'), /a comment[\s\S]*dangNhap\('a'\), moMan\(\)/);
    assert.ok(jsonEquals(ok(applied(FILES, r)), j));
  });
  test('add, delete, move: calls of main() stay calls', () => {
    const add = clone(ok()); add.units.unshift({ type: 'case', name: 'Mới', steps: [{ cmd: 'back' }] }); add.units.reverse();
    const r = patch(add);
    assert.equal(r.files.size, 0);
    assert.match(r.text, /loi\.main\(\)/);
    assert.match(r.text, /chung\.dangNhap\('b'\)/);
    const both = clone(ok()); both.units[1].units.pop(); both.units.push({ type: 'case', name: 'Mới', steps: [] });
    const b = patch(both);
    assert.match(b.text, /loi\.main\(\)/);
    assert.ok(jsonEquals(ok(applied(FILES, b)), both));
    // From one file to the other
    const mv = clone(ok()); mv.units.push(mv.units[1].units.shift());
    const c = patch(mv);
    assert.ok(jsonEquals(ok(applied(FILES, c)), mv));
    assert.ok(c.files.has('loi.bist'));
  });
  test('a change of the script does not copy the settings of the other files', () => {
    const j = clone(ok()); j.name = 'Khác';
    const r = patch(j);
    assert.doesNotMatch(r.text, /settings/);
    assert.match(r.text, /loi\.main\(\)/);
  });
  test('not possible: an item made by a function, a precondition of another script', () => {
    const a = clone(ok()); a.units[0].steps[0].id = 'x'; a.units[1].manual = 'no';
    assert.equal(patch(a), null);
  });
  test('code of one item sees the functions of its own file', () => {
    const r = parse();
    assert.deepEqual(parseBistUnit("test('x', steps: [moMan(), dangNhap('q')])", r.files.get('loi.bist').helpers).issues, []);
    assert.equal(parseBistUnit("test('x', steps: [moMan()])", r.helpers).issues.length, 1);
  });
  test('suggestions: names of the import', () => {
    const helpers = parse().helpers.map((h) => h.name), names = (src, o = {}) => bistCompletions(src, src.length, { helpers, ...o }).items.map((i) => i.text);
    assert.ok(names("main() => script('S', units: [test('t', steps: [chung.").includes('dangNhap'));
    assert.ok(names("main() => script('S', units: [").includes('loi.main'));
    assert.ok(!names("main() => script('S', units: [test('t', steps: [").includes('loi.main'));
  });
});

describe('split and merge', () => {
  const one = `// Head

chung1() => [tap('A')];

// only for the suite
rieng() => [tap('B'), chung1()];

main() => script('S', id: 's', appIds: {'android:a': ''}, settings: [BistSetting.text('may', 'Máy', 'dev')], units: [
  suite('Nhóm', id: 'nhom', units: [
    // keep
    test('Một', id: 'mot', steps: [rieng(), tap('{{data.may}}')]),
  ]),
  test('Hai', id: 'hai', steps: [chung1()]),
  sequence('Ba', id: 'ba', pre: [back()], units: [test('x', steps: [tap('C')])]),
]);
`;
  const o = { file: 's.bist', read: () => null };
  const json = parseBist(one, o).json;
  test('a suite becomes its own script and back', () => {
    const r = splitBist(one, [['units', 0]], 'nhom.bist', o);
    assert.ok(!r.error, r.error);
    const f = applied({ 's.bist': one }, r, 's.bist');
    assert.match(f['s.bist'], /import 'nhom\.bist' as nhom;/);
    assert.match(f['s.bist'], /nhom\.main\(\)/);
    assert.doesNotMatch(f['s.bist'], /rieng/);
    assert.match(f['nhom.bist'], /only for the suite\nrieng\(\)[\s\S]*\/\/ keep/);
    assert.match(r.notes[0], /chung1: used in both files/);
    // Runs alone too
    const alone = parse(f, 'nhom.bist');
    assert.deepEqual(validate(alone.json, 'nhom.bist'), []);
    assert.deepEqual(alone.json.settings.map((s) => s.id), ['may']);
    const back = mergeBist(f['s.bist'], [['units', 0]], opt(f, 's.bist'));
    assert.ok(!back.error, back.error);
    const g = applied(f, back, 's.bist');
    assert.doesNotMatch(g['s.bist'], /import|main\(\),/);
    assert.match(g['s.bist'], /\/\/ keep/);
    assert.ok(jsonEquals(parseBist(g['s.bist']).json, json));
  });
  test('a test, a sequence with preconditions', () => {
    for (const [i, name] of [[1, 'hai'], [2, 'ba']]) {
      const r = splitBist(one, [['units', i]], `con/${name}.bist`, o);
      assert.ok(!r.error, r.error);
      const f = applied({ 's.bist': one }, r, 's.bist');
      assert.ok(jsonEquals(parse(f, 's.bist').json, json));
      assert.deepEqual(validate(parse(f, `con/${name}.bist`).json, `${name}.bist`), []);
      const back = mergeBist(f['s.bist'], [['units', i]], opt(f, 's.bist'));
      assert.ok(!back.error, back.error);
      assert.ok(jsonEquals(parseBist(applied(f, back, 's.bist')['s.bist']).json, json));
    }
  });
  test('inside an imported file, with its imports', () => {
    const r = splitBist(FILES['main.bist'], [['units', 1], ['units', 0]], 'a/mot.bist', opt(FILES));
    assert.ok(!r.error, r.error);
    assert.deepEqual([...r.files.keys()].sort(), ['a/mot.bist', 'loi.bist']);
    assert.match(r.files.get('a/mot.bist'), /^import '\.\.\/chung\.bist';/);
    assert.doesNotMatch(r.files.get('loi.bist'), /chung\.bist|moMan/);
  });
  test('refused', () => {
    assert.match(splitBist(FILES['main.bist'], [['units', 1]], 'x.bist', opt(FILES)).error, /already in its own file/);
    assert.match(splitBist(FILES['main.bist'], [['units', 0]], 'loi.bist', opt(FILES)).error, /already exists/);
    assert.match(mergeBist(FILES['main.bist'], [['units', 0]], opt(FILES)).error, /not in another file/);
  });
});

describe('command line', () => {
  const run = (files, args) => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-'));
    for (const [f, t] of Object.entries(files)) { fs.mkdirSync(path.dirname(path.join(dir, f)), { recursive: true }); fs.writeFileSync(path.join(dir, f), t); }
    const r = spawnSync(process.execPath, [cli, ...args], { cwd: dir, encoding: 'utf8' });
    const json = fs.existsSync(path.join(dir, 'out')) ? fs.readdirSync(path.join(dir, 'out')).sort() : [];
    return { ...r, dir, json, read: (f) => fs.readFileSync(path.join(dir, f), 'utf8') };
  };
  test('every script of the folder, libraries aside; the same ids in main and its parts are fine', () => {
    const r = run(FILES, ['.', 'out']);
    assert.equal(r.status, 0, r.stderr);
    assert.deepEqual(r.json, ['loi.json', 'main.json']);
    assert.match(r.stdout, /chung\.bist: No main\(\)/);
  });
  test('--entry: only the main script', () => {
    assert.deepEqual(run(FILES, ['.', 'out', '--entry', 'main.bist']).json, ['main.json']);
    assert.equal(run(FILES, ['.', 'out', '--entry', 'x.bist']).status, 1);
  });
  test('a problem in a shared file is said once, with its file', () => {
    const r = run({ ...FILES, 'chung.bist': 'dangNhap(ten) => [tapp(ten)];\ncho() => [wait(1)];' }, ['.', 'out']);
    assert.equal(r.status, 1);
    assert.equal(r.stderr.match(/chung\.bist:1:19: Unknown command "tapp"/g).length, 1, r.stderr);
    assert.deepEqual(r.json, []);
  });
  test('sub-folders; two files of one name; runTest of another file', () => {
    const s = (id, steps = 'back()') => `main() => script('S', id: '${id}', units: [test('t', id: '${id}.t', steps: [${steps}])]);`;
    assert.deepEqual(run({ 'a/x.bist': s('x'), 'b/y.bist': s('y', "runTest('x.t')") }, ['.', 'out']).json, ['x.json', 'y.json']);
    assert.match(run({ 'a/x.bist': s('x'), 'b/x.bist': s('x') }, ['.', 'out']).stderr, /both be written to x\.json/);
    assert.match(run({ 'a/x.bist': s('x'), 'b/y.bist': s('y', "runTest('no')") }, ['.', 'out']).stderr, /no item has this id/);
  });
  test('--split and --merge', () => {
    const r = run({ 's.bist': "main() => script('S', id: 's', units: [suite('N', id: 'n', units: [test('t', steps: [back()])])]);\n" }, ['--split', 's.bist', 'n', 'n.bist']);
    assert.equal(r.status, 0, r.stderr);
    assert.match(r.read('s.bist'), /n\.main\(\)/);
    const b = spawnSync(process.execPath, [cli, '--merge', 's.bist', 'n.bist'], { cwd: r.dir, encoding: 'utf8' });
    assert.equal(b.status, 0, b.stderr);
    assert.doesNotMatch(r.read('s.bist'), /import/);
    assert.ok(fs.existsSync(path.join(r.dir, 'n.bist')));
  });
});

describe('layout of a changed script', () => {
  test('one per line only where it was written so (a comma after the last one)', () => {
    const add = (src) => { const j = clone(parseBist(src).json); j.units.push({ type: 'case', name: 'B', steps: [{ cmd: 'back' }] }); return patchBist(src, j); };
    assert.match(add("main() => script('S', id: 's', units: [\n  test('A', steps: [back()]),\n]);\n"), /^main\(\) => script\('S', id: 's', units: \[\n  test\('A', steps: \[back\(\)\]\),\n  test\('B', steps: \[back\(\)\]\),\n\]\);\n$/);
    assert.match(add("main() => script(\n  'S',\n  id: 's',\n  units: [test('A', steps: [back()])],\n);\n"), /^main\(\) => script\(\n  'S',\n  id: 's',\n  units: \[\n/);
  });
  test('a problem in a shared function is reported once', () => {
    const f = { 'a.bist': 'x() => [tapp(1)];', 'main.bist': "import 'a.bist';\nmain() => script('S', id: 'm', units: [test('t', steps: [x(), x()])]);" };
    assert.equal(parse(f).issues.length, 1);
  });
});

test('split: the comment after an import stays with it, and goes with it', () => {
  const f = { 's.bist': 'a() => [back()];', 'o.bist': "main() => script('O', id: 'o', units: [test('o', steps: [back()])]);",
    'main.bist': "// top\nimport 's.bist'; // shared\nimport 'o.bist' as o; // orders\n\nmain() => script('M', id: 'm', units: [\n  test('T', id: 't', steps: [a()]),\n  o.main(),\n]);\n" };
  const r = splitBist(f['main.bist'], [['units', 0]], 't.bist', { file: 'main.bist', read: (p) => f[p] });
  assert.equal(r.files.get(''), "// top\nimport 'o.bist' as o; // orders\nimport 't.bist' as t;\n\nmain() => script('M', id: 'm', units: [\n  t.main(),\n  o.main(),\n]);\n");
});
