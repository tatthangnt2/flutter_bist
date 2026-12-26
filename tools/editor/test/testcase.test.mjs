// testcase.… and components.… in a .bist file, on the built bin/bist.mjs: `npm test`
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const root = path.resolve(path.dirname(url.fileURLToPath(import.meta.url)), '../../..');
const m = await import(url.pathToFileURL(path.join(root, 'bin/bist.mjs')).href);
const read = (f) => fs.readFileSync(path.join(root, f), 'utf8');
const script = (units) => `script('S', id: 's', units: [${units}]);`;
const errors = (units) => m.parseBist(script(units)).issues.map((i) => i.message);

describe('testcase.… and components.…', () => {
  test('the same steps as the Dart library (test/testcase_same_test.dart)', () => {
    const src = read('test/fixtures/testcases.bist'), r = m.parseBist(src), want = JSON.parse(read('test/fixtures/testcases.json'));
    assert.deepEqual(r.issues, []);
    assert.equal(r.json.units.length, want.units.length);
    r.json.units.forEach((u, i) => assert.deepEqual(u, want.units[i], u.name));
    assert.deepEqual(m.validate(r.json), []);
    // Every case BIST does by itself is there: the ones that take a widget
    const auto = m.bistLibNames().testcase.filter((x) => m.bistSignatureLines(`testcase.${x}`).length > 2);
    assert.equal(auto.length, 48);
    for (const x of auto) assert.ok(src.includes(`testcase.${x}(`), x);
    for (const x of m.bistLibNames().components) assert.ok(src.includes(`components.${x}(`), x);
  });
  test('the .bist way of finding a widget, the Dart prefix, in a helper', () => {
    const json = (units, before = '') => m.parseBist(before + script(units)).json;
    const want = json("components.button(label: 'Send', id: 'send', shows: expect(id: 'page'))");
    assert.deepEqual(json("components.button('Send', id: 'send', shows: expect(id: 'page'))"), want);
    assert.deepEqual(json("Bist.components.button('Send', id: 'send', shows: expect(id: 'page'))"), want);
    assert.deepEqual(json("test('a', steps: slide('x'))", "slide(id) => testcase.ITA_0301(id: id, shows: expect(id: 'page'));\n"), json("test('a', steps: Bist.testcase.ITA_0301(id: 'x', shows: expect(id: 'page')))"));
  });
  test('errors say what is wrong, at the call', () => {
    assert.deepEqual(errors("test('a', steps: testcase.ITA_0301(id: 'x'))"), ['testcase.ITA_0301 needs shows']);
    assert.match(errors("test('a', steps: testcase.ITA_9301(id: 'x'))")[0], /Unknown command "testcase.ITA_9301" – did you mean testcase.ITA_0301\?/);
    assert.match(errors("components.buton(id: 'x')")[0], /did you mean components.button\?/);
    const shows = "shows: expect(id: 'p')";
    assert.match(errors("components.button(id: 'x', shows: expect(id: 'p', enabled: true))")[0], /only finds the widget/);
    assert.match(errors(`components.button(id: 'x', ${shows}, skip: {'IPT-0201': 'no'})`)[0], /IPT-0201 is not a case of button/);
    assert.match(errors(`components.button(id: 'x', ${shows}, skip: {'ITA-0301': ' '})`)[0], /ITA-0301 needs a reason/);
    assert.match(errors(`components.button(id: 'x', ${shows}, steps: {'ITA-0102': 'no'})`)[0], /must be a list/);
    assert.match(errors("components.image(id: 'x')")[0], /no case to run/);
    assert.match(errors("components.input(id: 'x', required: true)")[0], /need submit and error/);
  });
  test('changing something else in the file leaves the call as it is', () => {
    const src = script("\n  components.button(id: 'x', shows: expect(id: 'p')),\n  test('old', steps: [back()]),\n");
    const json = structuredClone(m.parseBist(src).json);
    json.units[1].name = 'new';
    assert.equal(m.patchBist(src, json), src.replace("'old'", "'new'"));
  });
  test('suggestions and help', () => {
    const at = (s) => m.bistCompletions(s, s.length).items;
    assert.ok(at("script('S', units: [test('a', steps: [testcase.slid").some((i) => i.text === 'IIP_0605'));
    assert.deepEqual(at("script('S', units: [components.but").map((i) => i.text), ['button']);
    assert.ok(at("script('S', units: [components.button(id: 'a', ").some((i) => i.text === 'shows: '));
    assert.match(m.bistLibDoc('testcase.ITA_0102'), /^ITA-0102: /);
    assert.equal(m.bistLibDoc('tap'), '');
    for (const n of ['testcase.ITA_0102', ...m.bistLibNames().components.map((x) => `components.${x}`)]) {
      const f = m.bistDocUrl(n).split('/blob/main/')[1];
      assert.ok(fs.existsSync(path.join(root, f)), `${n}: ${f}`);
    }
  });
});
