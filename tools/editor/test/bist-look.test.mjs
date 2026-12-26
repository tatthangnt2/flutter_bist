// Unit tests of the look conditions of `expect`: colour, contrast, font, size, space
import assert from 'node:assert/strict';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const here = path.dirname(url.fileURLToPath(import.meta.url));
const { parseBist, validate, toBist, migrate, jsonEquals } = await import(url.pathToFileURL(path.join(here, '../../../bin/bist.mjs')).href);
const parse = (args) => parseBist(`script('x', id: 'x', data: {brand: '#8A3324'}, units: [test('A', steps: [expect(id: 'a'${args})])]);`);
const ok = (args) => { const r = parse(args); assert.deepEqual(r.issues, []); return r.json; };

describe('look conditions', () => {
  test('read, written back, format 1.1 only when used', () => {
    const j = ok(", color: '#1D1D1F', background: '{{data.brand}}', contrast: 4.5, font: 'Nunito', fontSize: 17, fontWeight: 700, minHeight: 48, minGap: 12, gapTo: 'b', clipped: false, ellipsis: false, keyboard: true, aboveKeyboard: true");
    assert.equal(j.bist, '1.1');
    assert.equal(ok('').bist, '1.0');
    assert.deepEqual(validate(j), []);
const again = parseBist(toBist(j));
    assert.deepEqual(again.issues, []);
    assert.ok(jsonEquals(again.json, j));
    assert.equal(migrate({ ...j, bist: '1.0' }).bist, '1.1');
  });
  test('wrong values are errors', () => {
    const err = (args) => { const r = parse(args); return [...r.issues.map((i) => i.message), ...(r.json ? validate(r.json) : [])].join('\n'); };
    assert.match(err(", color: 'red'"), /color must be a colour like/);
    assert.match(err(', contrast: 40'), /contrast must be 1\.\.21/);
    assert.match(err(', fontWeight: 50'), /fontWeight must be 100\.\.900/);
    assert.match(err(', aboveKeyboard: true, keyboard: false'), /aboveKeyboard needs the keyboard open/);
    assert.match(err(', minGap: 8'), /minGap and gapTo go together/);
    assert.match(err(", gapTo: 'b'"), /minGap and gapTo go together/);
  });
});
