// Unit tests of `needs`: a unit that relies on earlier ones
import assert from 'node:assert/strict';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const here = path.dirname(url.fileURLToPath(import.meta.url));
const { parseBist, validate, toBist, migrate, jsonEquals, bistForApp, formatWarnings, importBist } = await import(url.pathToFileURL(path.join(here, '../../../bin/bist.mjs')).href);
const ok = (src) => { const r = parseBist(src); assert.deepEqual(r.issues, []); return r.json; };
const script = (units, more = '') => ok(`script('x', id: 'x', ${more}units: [${units}]);`);
const A = "test('Send', id: 'send', steps: [tap('Send')])", B = "test('Approve', id: 'ok', needs: ['send'], steps: [tap('Approve')])";

describe('needs', () => {
  test('read, written back, format 1.1 only when used', () => {
    const j = script(`${A}, ${B}`);
    assert.deepEqual(j.units[1].needs, ['send']);
    assert.equal(j.bist, '1.1');
    assert.equal(script(A).bist, '1.0');
    assert.deepEqual(validate(j), []);
    assert.deepEqual(formatWarnings(j), []);
    assert.ok(jsonEquals(ok(toBist(j)), j));
    assert.equal(migrate({ ...j, bist: '1.0' }).bist, '1.1');
    assert.equal(migrate({ ...script(A), bist: '1.1' }).bist, '1.0');
  });
  test('an id that is missing, later, the unit itself, its group or left out is an error', () => {
    const one = (units, more) => { const e = validate(script(units, more)); assert.equal(e.length, 1, e.join('\n')); return e[0]; };
    assert.equal(one(B), '1 "Approve": needs "send": no unit with this id in the script');
    assert.equal(one(`${B}, ${A}`), '1 "Approve": needs "send": must be a unit placed before this one in units');
    assert.equal(one(B.replace('send', 'ok')), '1 "Approve": needs "ok": a unit can not need itself');
    assert.equal(one(`suite('G', id: 'send', units: [${B}])`), '1.1 "Approve": needs "send": the group it is in');
    assert.equal(one(`${A.replace('steps', 'export: false, steps')}, ${B}`), '2 "Approve": needs "send": is left out of the app\'s JSON (export: false)');
    assert.equal(one(A, `after: [${B}], `), 'after1 "Approve": needs only works in units, not in the pre / after of the script');
  });
  test('a unit that is off is not checked; the rest goes into the .json', () => {
    const j = script(`${A}, ${B.replace('steps', 'export: false, steps')}`);
    assert.deepEqual(validate(j), []);
    assert.deepEqual(validate(migrate(bistForApp(j)), 'x.json', true), []);
  });
  test('imported next to items with the same ids: the copy needs the copy', () => {
    const src = `script('x', id: 'x', units: [${A}, ${B}]);\n`;
    const text = `script('y', id: 'y', units: [${A}, ${B}]);\n`;
    const r = importBist(src, [], 2, text, { file: 'x.bist' });
    assert.ok(!r.error, r.error);
    const j = ok(r.files.get(''));
    assert.deepEqual(validate(j), []);
    assert.deepEqual(j.units[2].units.map((u) => [u.id, u.needs]), [['send_2', undefined], ['ok_2', ['send_2']]]);
  });
});
