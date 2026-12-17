// Unit tests of `export: false`: an item stays in the .bist file and is left out of the app's .json
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const cli = path.join(path.dirname(url.fileURLToPath(import.meta.url)), '../../../bin/bist.mjs');
const { parseBist, patchBistFiles, splitBist, mergeBist, exportBist, importBist, toBist, jsonEquals, validate, bistForApp, formatWarnings, localeWarnings, BistScript, BistCase, tap } = await import(url.pathToFileURL(cli).href);

const ok = (text, o = {}) => { const r = parseBist(text, o); assert.deepEqual(r.issues, []); return r.json; };
const clone = (x) => JSON.parse(JSON.stringify(x));
const ONE = `main() => script('All', id: 'all', units: [
  test('A', id: 'a', steps: [tap('A')]), // kept comment
  suite('S', id: 's', export: false, units: [
    test('B', id: 'b', steps: [tap('B')]),
  ]),
  suite('T', id: 't', units: [
    test('C', id: 'c', export: false, steps: [tap('C')]),
    test('D', id: 'd', export: true, steps: [tap('D')]),
  ]),
]);
`;
const names = (j) => j && j.units.map((u) => (u.units ? [u.name, names(u)] : u.name));

describe('bistForApp', () => {
  test('leaves out the item, a suite with everything in it, and the field itself', () => {
    const j = ok(ONE), app = bistForApp(j);
    assert.deepEqual(names(app), ['A', ['T', ['D']]]);
    assert.ok(!JSON.stringify(app).includes('export'));
    assert.deepEqual(validate(app, 'all.json', true), []);
    assert.equal(j.units.length, 3, 'the script itself is not changed');
  });
  test('a suite with nothing left goes too; nothing at all left: null', () => {
    assert.deepEqual(names(bistForApp(ok(ONE.replace('export: true', 'export: false')))), ['A']);
    assert.equal(bistForApp(ok(`main() => script('x', id: 'x', units: [suite('s', units: [test('a', export: false, steps: [tap('A')])])]);`)), null);
    assert.equal(bistForApp(ok(`main() => script('x', id: 'x', export: false, units: [test('a', steps: [tap('A')])]);`)), null);
  });
  test('pre / after units of the script can be off', () => {
    const app = bistForApp(ok(`main() => script('x', id: 'x', pre: [test('p', export: false, steps: [tap('P')])], after: [test('q', steps: [tap('Q')]), test('r', export: false, steps: [tap('R')])], units: [test('a', steps: [tap('A')])]);`));
    assert.ok(!('pre' in app));
    assert.deepEqual(app.after.map((u) => u.name), ['q']);
  });
  test('a script without the field stays the same', () => {
    const j = ok(`main() => script('x', id: 'x', units: [test('a', tags: [], steps: [])]);`);
    assert.ok(jsonEquals(bistForApp(j), j));
  });
});

describe('validate', () => {
  test('items that are off are not checked, the numbers of the others stay', () => {
    const j = ok(`main() => script('x', id: 'x', units: [
      test('a', id: 'same', export: false, steps: []),
      test('b', id: 'same', steps: [tap('B')]),
      test('c', steps: []),
    ]);`);
    assert.deepEqual(validate(j), ['3 "c": steps needs at least 1 action']);
  });
  test('the value must be true or false; the .json has no such field', () => {
    assert.match(parseBist(`main() => script('x', id: 'x', units: [test('a', export: 'no', steps: [tap('A')])]);`).issues[0].message, /export/);
    assert.deepEqual(validate({ bist: '1.0', type: 'script', id: 'x', name: 'x', units: [{ type: 'case', name: 'a', export: 1, steps: [{ cmd: 'back' }] }] }), ['1 "a": export must be true | false']);
    assert.deepEqual(validate(ok(ONE), undefined, true), ['2 "S": unknown field "export"', '3.1 "C": unknown field "export"', '3.2 "D": unknown field "export"']);
  });
  test('no warnings about items that are off', () => {
    const j = ok(`main() => script('x', id: 'x', units: [suite('s', export: false, data: {'password': 'x'}, units: [test('a', steps: [tap('Lưu')])]), test('b', steps: [tap(id: 'k')])]);`);
    assert.deepEqual([...formatWarnings(j), ...localeWarnings(j)], []);
  });
});

describe('writing it', () => {
  test('toBist and back, in the order of the fields', () => {
    const j = ok(ONE);
    assert.match(toBist(j), /suite\('S', id: 's', export: false, units:/);
    assert.ok(jsonEquals(ok(toBist(j)), j));
  });
  test('switching it changes that item only; off and on again gives the same text', () => {
    const j = clone(ok(ONE));
    j.units[0] = { type: 'case', id: 'a', name: 'A', export: false, steps: j.units[0].steps };
    const off = patchBistFiles(ONE, j).text;
    assert.equal(off, ONE.replace("id: 'a', steps", "id: 'a', export: false, steps"));
    delete j.units[0].export;
    assert.equal(patchBistFiles(off, j).text, ONE);
  });
  test('the old .ts scripts', () => {
    const j = { bist: '1.0', ...BistScript({ id: 'x', name: 'x', units: [BistCase({ name: 'a', export: false, steps: [tap({ text: 'A' })] }), BistCase({ name: 'b', steps: [tap({ text: 'B' })] })] }) };
    assert.deepEqual(names(bistForApp(j)), ['b']);
  });
});

describe('several files', () => {
  const main = `import 'p.bist' as p;

main() => script('All', id: 'all', units: [test('A', id: 'a', steps: [tap('A')]), p.main()]);
`;
  const SUITE = `main() => script('P', id: 'p', units: [test('B', id: 'b', steps: [tap('B')]), test('C', id: 'c', steps: [tap('C')])]);\n`;
  const TEST = `main() => script('P', id: 'p', units: [test('P', steps: [tap('B')])]);\n`;
  const SEQ = `main() => script('P', id: 'p', pre: [test('in', steps: [tap('In')])], after: [test('out', steps: [tap('Out')]), test('old', export: false, locale: 'vi', steps: [tap('Cũ')])], units: [test('B', id: 'b', steps: [tap('B')])]);\n`;
  const opt = (p) => ({ file: 'main.bist', read: (f) => (f === 'p.bist' ? p : null) });
  for (const [what, p] of [['a suite', SUITE], ['one test', TEST], ['with pre / after units', SEQ]]) {
    test(`${what}: written in its own file, and back`, () => {
      const j = clone(ok(main, opt(p)));
      j.units[1].export = false;
      const r = patchBistFiles(main, j, opt(p));
      assert.equal(r.text, main);
      const off = r.files.get('p.bist');
      assert.match(off, /script\('P', id: 'p', export: false, /);
      const back = ok(main, opt(off));
      assert.deepEqual(names(bistForApp(back)), ['A']);
      const on = clone(back); delete on.units[1].export;
      assert.ok(jsonEquals(ok(main, opt(patchBistFiles(main, on, opt(off)).files.get('p.bist'))), ok(main, opt(p))));
    });
  }
  test('the flag on the one test of a file stays there', () => {
    const p = TEST.replace("test('P', ", "test('P', export: false, ");
    const j = ok(main, opt(p));
    assert.equal(j.units[1].export, false);
    const on = clone(j); delete on.units[1].export;
    assert.equal(patchBistFiles(main, on, opt(p)).files.get('p.bist'), TEST);
  });
  test('an after unit that is off is not run; all tests off: no log in for nothing', () => {
    assert.deepEqual(ok(main, opt(SEQ)).units[1].after.map((s) => s.text), ['Out']);
    assert.deepEqual(names(bistForApp(ok(main, opt(SEQ.replace("id: 'b', ", "id: 'b', export: false, "))))), ['A']);
  });
  test('split, merge, export to a file and import keep it', () => {
    for (const path of [[['units', 1]], [['units', 2], ['units', 0]]]) {
      const s = splitBist(ONE, path, 'new.bist', { file: 'all.bist', read: () => null });
      assert.ok(!s.error, s.error);
      const o = { file: 'all.bist', read: (f) => s.files.get(f) ?? null };
      assert.ok(jsonEquals(ok(s.files.get(''), o), ok(ONE)));
      const m = mergeBist(s.files.get(''), path, o);
      assert.ok(!m.error, m.error);
      assert.ok(jsonEquals(ok(m.files.get('')), ok(ONE)));
      const e = exportBist(ONE, path, { file: 'all.bist', read: () => null });
      assert.match(e.text, /export: false/);
      const i = importBist(ONE, [], 0, e.text, { file: 'all.bist', read: () => null });
      assert.ok(!i.error, i.error);
      assert.equal(ok(i.files.get('')).units[0].export, false);
    }
  });
});

describe('command line', () => {
  const run = (files, args = []) => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-off-')), src = path.join(dir, 'src'), out = path.join(dir, 'out');
    fs.mkdirSync(src);
    for (const [f, t] of Object.entries(files)) fs.writeFileSync(path.join(src, f), t);
    const r = spawnSync(process.execPath, [cli, args[0] === 'file' ? path.join(src, args[1]) : src, out, ...(args[0] === 'file' ? [] : args)], { encoding: 'utf8' });
    const json = fs.existsSync(out) ? Object.fromEntries(fs.readdirSync(out).map((f) => [f, JSON.parse(fs.readFileSync(path.join(out, f), 'utf8'))])) : {};
    fs.rmSync(dir, { recursive: true });
    return { code: r.status, text: r.stdout + r.stderr, json };
  };
  test('the .json has only what is on', () => {
    const r = run({ 'all.bist': ONE });
    assert.equal(r.code, 0, r.text);
    assert.deepEqual(names(r.json['all.json']), ['A', ['T', ['D']]]);
    assert.ok(!JSON.stringify(r.json).includes('"export"'));
  });
  test('a script that is off gives no .json: said in a folder, an error when it is the one asked for', () => {
    const off = `main() => script('B', id: 'b', export: false, units: [test('B1', steps: [tap('B')])]);`;
    const r = run({ 'all.bist': ONE, 'b.bist': off });
    assert.equal(r.code, 0, r.text);
    assert.deepEqual(Object.keys(r.json), ['all.json']);
    assert.match(r.text, /b\.bist: not exported \(the script has export: false\)/);
    const one = run({ 'b.bist': off }, ['file', 'b.bist']);
    assert.equal(one.code, 1);
    assert.match(one.text, /nothing to export/);
  });
  test('runTest of an item that is left out is an error', () => {
    const r = run({ 'all.bist': ONE.replace("tap('A')", "tap('A'), runTest('b')") });
    assert.equal(r.code, 1);
    assert.match(r.text, /runTest\("b"\) – this id is left out of the \.json \(export: false in all\.bist\)/);
  });
});
