// Unit tests of formatBist (like `dart format`: a comma after the last item = one per line, else by the width)
import assert from 'node:assert/strict';
import fs from 'node:fs';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const here = path.dirname(url.fileURLToPath(import.meta.url));
const { formatBist, parseBist, jsonEquals } = await import(url.pathToFileURL(path.join(here, '../../../bin/bist.mjs')).href);
const is = (src, out) => { assert.equal(formatBist(src), out); assert.equal(formatBist(out), out, 'formatting twice changes nothing'); };

describe('formatBist', () => {
  test('no comma at the end: one line while it fits', () => {
    is("test( 'A' ,id:'a',\n  steps:[ tap('X'),\n    back( ) ] )", "test('A', id: 'a', steps: [tap('X'), back()])");
  });
  test('a comma at the end of a list: one item per line', () => {
    is("test('A', steps: [tap('X'), back(),])", "test('A', steps: [\n  tap('X'),\n  back(),\n])");
  });
  test('a comma at the end of the parameters: one parameter per line', () => {
    is("tap('X', id: 'x',)", "tap(\n  'X',\n  id: 'x',\n)");
    is("test('A', steps: [tap('X')],)", "test(\n  'A',\n  steps: [tap('X')],\n)");
    is("login(ten, {String? mk,}) => [back()];\n", "login(ten, {\n  String? mk,\n}) => [back()];\n");
  });
  test('too long: one per line, with the comma', () => {
    const a = `'${'a'.repeat(60)}'`;
    is(`f() => [tap(${a}), tap(${a})];\n`, `f() => [\n  tap(${a}),\n  tap(${a}),\n];\n`);
  });
  test('comments, blank lines, imports, strings stay', () => {
    const src = `// Top

import 'a.bist' as a;
import  "b.bist";

// About f
f(x) => [tap(x)]; // end

main() => script('S', id: 's', data: {'k': 1}, units: [
  // first
  a.main(), // keep

  /* two */
  test('It\\'s', steps: [tap(r'\\d'), wait(-1)]),
  // last
]);
// bottom
`;
    is(src, src.replace('"b.bist"', '"b.bist"').replace('import  ', 'import '));
  });
  test('can\'t be read: as it is', () => {
    for (const t of ["test('A", 'test(', 'test)', 'a(,)']) assert.equal(formatBist(t), t);
  });
  test('the script stays the same', () => {
    const t = fs.readFileSync(path.join(here, '../../../example/assets/bist/demo.bist'), 'utf8');
    assert.ok(jsonEquals(parseBist(formatBist(t)).json, parseBist(t).json));
  });
});
