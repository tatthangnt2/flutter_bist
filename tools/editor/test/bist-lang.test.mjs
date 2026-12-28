// Unit tests of the .bist reader / writer (Dart subset) in bist.ts, run on the built bin/bist.mjs: `npm test`
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const root = path.resolve(path.dirname(url.fileURLToPath(import.meta.url)), '../../..');
const cli = path.join(root, 'bin/bist.mjs');
const m = await import(url.pathToFileURL(cli).href);
const { parseBist, toBist, jsonEquals, migrate, validate, BIST_SIGNATURES, BIST_ENUMS, COMMANDS } = m;

/** A script around [steps] (Dart text of a list of steps) */
const wrap = (steps, extra = '') => `${extra}script('S', id: 's', units: [test('c', id: 'c', locale: 'en', steps: [${steps}])]);`;
const stepsOf = (json) => json.units[0].steps;
const messages = (src) => parseBist(src).issues.map((i) => i.message);
/** parse → toBist → parse gives the same JSON */
function roundTrip(json) {
  const text = toBist(json);
  const back = parseBist(text);
  assert.deepEqual(back.issues, [], `can't read back:\n${text}`);
  assert.ok(jsonEquals(back.json, json), `differs after a round trip:\n${text}`);
  return text;
}

// A valid value of each parameter type; the commands whose rules need something more precise
const SAMPLE = { str: "'x'", int: '10', num: '1.5', bool: 'true', steps: '[back()]', step: "expect('x')", map: "{'a': 'b'}", strMap: "{'a': 'b'}", strList: "['a']", any: "'x'", body: "'x'", since: "'case'" };
const POS = { pickFile: ["'https://example.com/a.png'"], swipe: ['SwipeDirection.up'], locale: ["'en'"], perf: ['PerfMode.start'], not: ["compare('a', '==', 'b')"], compare: ["'x'", "'=='", '3'], loopWhile: ["expect('x')", '[back()]'] };
const NAMED = { status: '200', color: "'#1A73E8'", background: "'#1A73E8'", contrast: '4.5', fontWeight: '700', else: '[back()]' };
POS.and = POS.or = ["[expect('x'), compare('a', '==', 'b')]"];
const enumSample = (key) => {
  const g = Object.keys(BIST_ENUMS).find((n) => n.toLowerCase().includes(key.toLowerCase())) ?? Object.keys(BIST_ENUMS)[0];
  return `${g}.${Object.keys(BIST_ENUMS[g])[0]}`;
};
const call = (cmd) => {
  if (cmd === 'if') return "if ('x' == 'y') { back() }";
  if (cmd === 'loop') return 'for (var i = 1; i <= 3; i++) { back() }';
  if (cmd === 'loopWhile') return "while (expect('x')) { back() }";
  const sig = BIST_SIGNATURES[cmd];
  const args = POS[cmd] ?? sig.pos.map(([k, t]) => (t === 'enum' ? enumSample(k) : SAMPLE[t]));
  if (!sig.pos.length && sig.text) args.push("'x'");
  return `${cmd}(${args.join(', ')})`;
};

describe('every command', () => {
  for (const cmd of COMMANDS) {
    test(cmd, () => {
      const r = parseBist(wrap(call(cmd)));
      assert.deepEqual(r.issues.map((i) => i.message), []);
      assert.equal(stepsOf(r.json)[0].cmd, cmd);
      assert.deepEqual(validate(r.json), []);
      roundTrip(r.json);
    });
  }
  test('every named parameter of every command is known and keeps its value', () => {
    for (const cmd of COMMANDS) {
      const sig = BIST_SIGNATURES[cmd];
      for (const [k, t] of Object.entries(sig.named)) {
        if (sig.pos.some(([p]) => p === k)) continue;
        // `enable: true` is the default and is not written
        const v = k === 'enable' ? 'false' : NAMED[k] ?? (t === 'enum' ? enumSample(k) : SAMPLE[t] ?? "'x'");
        if (cmd === 'if' && k === 'else') continue; // written as a block, see 'if'
        const src = cmd === 'if' ? `if ('x' == 'y', ${k}: ${v}) { back() }` : cmd === 'loop' || cmd === 'loopWhile' ? call(cmd).replace(') {', `, ${k}: ${v}) {`) : null;
        const r = parseBist(wrap(src ?? call(cmd).replace(/\)$/, `${call(cmd).endsWith('()') ? '' : ', '}${k}: ${v})`)));
        const bad = r.issues.filter((i) => /has no parameter|must be|must only/.test(i.message) && i.message.includes(k));
        assert.deepEqual(bad, [], `${cmd}(${k}: ${v})`);
        if (r.json) assert.ok(k in stepsOf(r.json)[0], `${cmd}: ${k} not in the JSON`);
      }
    }
  });
});

describe('values', () => {
  test('strings: quotes, raw, triple, escapes, adjacent', () => {
    const r = parseBist(wrap(`log('a\\'b'), log("c'd"), log(r'^\\d+$'), log('''x\ny'''), log('t\\u00e9\\n\\$'), log('a' 'b')`));
    assert.deepEqual(r.issues, []);
    assert.deepEqual(stepsOf(r.json).map((s) => s.message ?? s.label), ["a'b", "c'd", '^\\d+$', 'x\ny', 'té\n$', 'ab']);
  });
  test('numbers, bool, null, lists, maps, placeholders, enums', () => {
    const r = parseBist(wrap(`wait(-0 + 0), input(tc('Quản lý', 'userName'), label: 'User'), input(env.k, label: 'A'), input(data.d, label: 'B'), tap(type: WidgetType.button, timeout: null), mockApi('/x', method: HttpMethod.post, status: 500)`).replace('-0 + 0', '250').replace("id: 's',", "id: 's', data: {d: 1},"));
    assert.deepEqual(r.issues, []);
    const s = stepsOf(r.json);
    assert.equal(s[0].ms, 250);
    assert.equal(s[1].value, '{{tc:Quản lý.userName}}');
    assert.equal(s[2].value, '{{env:k}}');
    assert.equal(s[3].value, '{{data.d}}');
    assert.equal(s[4].type, 'button');
    assert.ok(!('timeout' in s[4]), 'null leaves the key out');
    assert.equal(s[5].method, 'POST');
  });
  test('mockApi enable: one function turns the mocks of every test on or off', () => {
    const of = (on) => parseBist(`mockOrders() => ${on};\n` + wrap(`mockApi('/a', enable: mockOrders()), mockApi('/b', enable: mockOrders())`));
    const off = of(false), on = of(true);
    assert.deepEqual([...off.issues, ...on.issues], []);
    assert.deepEqual(stepsOf(off.json).map((s) => s.enable), [false, false]);
    assert.ok(stepsOf(on.json).every((s) => !('enable' in s)), 'on is the default');
    assert.deepEqual([off.json.bist, on.json.bist], ['1.1', '1.0']);
  });
  test('enum values may be written as plain strings', () => {
    const r = parseBist(wrap(`tap('x', type: 'button', match: 'contains')`));
    assert.deepEqual(r.issues, []);
  });
});

describe('helpers', () => {
  const src = wrap(`login('a', 'b'), tap('Go')`, `// sign in\nlogin(u, p) => [input(u, label: 'User'), input(p, label: 'Pass'), tap('OK')];\n`);
  test('expand in place (nested lists flatten)', () => {
    const r = parseBist(src);
    assert.deepEqual(r.issues, []);
    assert.deepEqual(stepsOf(r.json).map((s) => s.cmd), ['input', 'input', 'tap', 'tap']);
    assert.deepEqual(r.helpers.map((h) => h.name), ['login']);
  });
  test('are written back by toBist when given', () => {
    const r = parseBist(src);
    const text = toBist(r.json, { helpers: r.helpers });
    assert.match(text, /^login\(u, p\) => \[/m);
    assert.match(text, /login\('a', 'b'\)/);
    assert.ok(jsonEquals(parseBist(text).json, r.json));
  });
  test('wrong number of arguments / unknown parameter name', () => {
    assert.match(messages(wrap(`login('a')`, `login(u, p) => [input(u, label: 'U')];\n`))[0], /login takes 2 argument/);
    assert.match(messages(wrap(`f('a')`, `f(u) => [input(x, label: 'U')];\n`))[0], /Unknown name "x".*parameters: u/);
  });
  test('a helper calling itself is stopped', () => {
    assert.match(messages(wrap(`f()`, `f() => [f()];\n`))[0], /too deeply/);
  });
});

describe('if', () => {
  const one = (src) => stepsOf(parseBist(wrap(src)).json)[0].condition;
  test('every operator; texts, numbers, bools and values of the run', () => {
    for (const op of m.COMPARE_OPS) {
      const r = parseBist(wrap(`if ('{{n}}' ${op} 3) { tap('A'), back() }`));
      assert.deepEqual(r.issues, []);
      assert.deepEqual(stepsOf(r.json)[0], { cmd: 'if', condition: { cmd: 'compare', left: '{{n}}', op, right: 3 }, steps: [{ cmd: 'tap', label: 'A' }, { cmd: 'back' }] });
      assert.equal(r.json.bist, '1.1');
      assert.match(roundTrip(r.json), new RegExp(`if \\('\\{\\{n\\}\\}' ${op} 3\\) \\{\\n`));
    }
    assert.equal(one(`if (data.role != tc('Admin', 'role')) { back() }`).right, '{{tc:Admin.role}}');
    assert.equal(one(`if (env.user.name == '') { back() }`).right, '');
    assert.equal(one(`if ('{{on}}' == false) { back() }`).right, false);
    assert.equal(one(`if ('{{n}}' > -1.5) { back() }`).right, -1.5);
  });
  test('separators: "," or ";", none after the }', () => {
    const r = parseBist(wrap(`if ('a' == 'b') { tap('A'); back(); } if ('a' != 'b') { if ('{{n}}' < 2) { back() } tap('B') } back()`));
    assert.deepEqual(r.issues, []);
    assert.deepEqual(stepsOf(r.json).map((s) => s.cmd), ['if', 'if', 'back']);
    assert.deepEqual(stepsOf(r.json)[1].steps.map((s) => s.cmd), ['if', 'tap']);
    roundTrip(r.json);
  });
  test('inside loops, onError and helpers; note and onError', () => {
    const src = wrap(`for (var i = 1; i <= 3; i++) { if ('{{i}}' == 2) { tap('X') } } tap('Y', onError: [if ('a' == 'a') { back() }]), as_('admin', 'Approve'), if ('a' == 'b', note: 'why', onError: [back(), wait(1)]) { back() }`, `as_(role, label) => [if ('{{role}}' == role) { tap(label) }, back()];\n`);
    const r = parseBist(src);
    assert.deepEqual(r.issues, []);
    assert.equal(stepsOf(r.json)[2].condition.right, 'admin');
    assert.equal(stepsOf(r.json)[4].note, 'why');
    roundTrip(r.json);
    const text = toBist(r.json, { helpers: r.helpers });
    assert.match(text, /as_\('admin', 'Approve'\)/);
    assert.match(text, /if \('\{\{role\}\}' == role\) \{/);
    assert.ok(jsonEquals(parseBist(text).json, r.json));
  });
  test('toBist never makes the operator a parameter of a helper', () => {
    const run = (op, x) => `if ('{{n}}' ${op} 1) { tap('${x}') }, tap('${x}'), wait(5), nav('/a')`;
    const r = parseBist(wrap(`${run('==', 'A')}, back(), ${run('!=', 'B')}, back(), ${run('==', 'C')}`));
    assert.deepEqual(r.issues, []);
    roundTrip(r.json);
  });
  test('mistakes', () => {
    const bad = (src, re) => { const got = messages(wrap(src)); assert.ok(got.length, src); assert.match(got[0], re); };
    bad(`if (role == 'a') { back() }`, /Unknown name "role" – a value stored during the run is written '\{\{role\}\}'/);
    bad(`if ('a') { back() }`, /compares two values/);
    bad(`if ('a' = 'b') { back() }`, /to compare: if \(a == b\)/);
    bad(`if ('a' == 'b' & 'c' == 'd') { back() }`, /write && between/);
    bad(`if ('a' == 'b' && ) { back() }`, /./);
    bad(`if (!env.a == 'b') { back() }`, /Put the comparison in \( \)/);
    bad(`if ('abc' == true) { back() }`, /not true or false/);
    bad(`if (role) { back() }`, /Unknown name "role" – a value stored during the run/);
    bad(`tap(!'a')`, /Unexpected/);
    bad(`if (('a') == 'b') { back() }`, /./);
    bad(`if ('a' == 'b' && tap('x')) { back() }`, /needs at least 2 conditions/);
    bad(`tap('a' && 'b')`, /Expected/);
    bad(`if (1 < 2 < 3) { back() }`, /two sides/);
    bad(`if ('a' == 'b') { back() } else { }`, /else needs at least one step/);
    bad(`if ('a' == 'b') { back() }, else { back() }`, /else goes right after the \}/);
    bad(`if (tap('a')) { back() }`, /condition/);
    bad(`if (3) { back() }`, /compares two values/);
    bad(`if ('a' == 'b') tap('x')`, /Expected "\{" with the steps/);
    bad(`if ('a' == 'b') { }`, /needs steps/);
    bad(`if ('{{n}}' > 'abc') { back() }`, /> compares numbers, right "abc" is not one/);
    bad(`if ('a' == ['b']) { back() }`, /must be a text, a number or true/);
    bad(`if ('a' == 'b') { test('x', steps: []) }`, /steps must only contain commands/);
    bad(`tap('a') tap('b')`, /Expected "," or "]"/);
  });
  test('format: one step per line, comments kept, stable', () => {
    const src = `script('S', id: 's', units: [test('c', id: 'c', steps: [if('{{n}}'>=3){tap('A');// why\n back()} // after\n // next\n tap('B')])]);\n`;
    const out = m.formatBist(src);
    assert.match(out, /if \('\{\{n\}\}' >= 3\) \{\n +tap\('A'\), \/\/ why\n +back\(\),\n +\}, \/\/ after\n +\/\/ next\n +tap\('B'\),/);
    assert.equal(m.formatBist(out), out);
    assert.ok(jsonEquals(parseBist(out).json, parseBist(src).json));
    const written = toBist(parseBist(src).json);
    assert.equal(m.formatBist(written), written);
  });
  test('suggestions and signature', () => {
    const at = (text) => { const src = `script('S', id: 's', units: [test('c', steps: [${text}`; return [src, src.length]; };
    const has = (text, x) => m.bistCompletions(...at(text))?.items.some((i) => i.text === x);
    assert.ok(has('i', 'if'));
    assert.ok(has(`if ('a' == 'b') { ta`, 'tap'));
    assert.ok(has(`if ('a' == 'b') { back(); ta`, 'tap'));
    assert.ok(has(`if ('a' == 'b') { back() } ta`, 'tap'));
    assert.ok(has(`if (da`, 'data.') && has(`if ('a' == se`, 'setting.') && has(`input(en`, 'env.'));
    assert.equal(m.bistSignatureAt(...at(`if ('a' == '`)).param, 'condition');
    assert.ok(has(`if (ex`, 'expect') && has(`while (`, 'notExpect') && has(`if ('a' == 'b') { back() } else { ta`, 'tap'));
    assert.ok(has('sw', 'switch') && has('wh', 'while') && has('fo', 'for'));
    assert.ok(has(`switch ('a') { case 'b': ta`, 'tap') && has(`for (var i = 1; i <= 3; i++) { ta`, 'tap'));
    assert.match(m.bistSignatureText('if'), /^if \(left == right\) \{ steps \} else \{ steps \}$/);
  });
  test('ifThen in a TypeScript script', () => {
    assert.deepEqual(JSON.parse(JSON.stringify(m.ifThen(m.compare('{{n}}', '>', 1), [m.back()], { else: [m.wait(1)] }))), { cmd: 'if', condition: { cmd: 'compare', left: '{{n}}', op: '>', right: 1 }, steps: [{ cmd: 'back' }], else: [{ cmd: 'wait', ms: 1 }] });
    assert.throws(() => m.compare('a', '~', 'b'), /op must be/);
  });
});

describe('else, switch, while, for', () => {
  const steps = (src) => { const r = parseBist(wrap(src)); assert.deepEqual(r.issues, [], src); assert.deepEqual(validate(r.json), []); return [stepsOf(r.json), roundTrip(r.json), r.json]; };
  const cmp = (left, right) => ({ cmd: 'compare', left, op: '==', right });
  const back = { cmd: 'back' };
  test('else, else if', () => {
    const [got, text] = steps(`if ('{{a}}' == 1) { back() } else if ('{{b}}' == 2) { back() } else { wait(1) } back()`);
    assert.deepEqual(got, [{ cmd: 'if', condition: cmp('{{a}}', 1), steps: [back], else: [{ cmd: 'if', condition: cmp('{{b}}', 2), steps: [back], else: [{ cmd: 'wait', ms: 1 }] }] }, back]);
    assert.match(text, /\} else if \('\{\{b\}\}' == 2\) \{\n[^]*\} else \{\n/);
  });
  test('&&, || and ( )', () => {
    const A = cmp('{{a}}', 1), B = cmp('{{b}}', 2), C = cmp('{{c}}', 3);
    const cond = (src) => { const [got, text] = steps(`if (${src}) { back() } else { wait(1) }`); assert.ok(text.includes(`if (${src}) {`), text); return got[0].condition; };
    const [a, b, c] = ["'{{a}}' == 1", "'{{b}}' == 2", "'{{c}}' == 3"];
    assert.deepEqual(cond(`${a} && ${b} && ${c}`), { cmd: 'and', conditions: [A, B, C] });
    assert.deepEqual(cond(`${a} && ${b} || ${c}`), { cmd: 'or', conditions: [{ cmd: 'and', conditions: [A, B] }, C] });
    assert.deepEqual(cond(`${a} && (${b} || ${c})`), { cmd: 'and', conditions: [A, { cmd: 'or', conditions: [B, C] }] });
    assert.deepEqual(cond(`(${a} && ${b}) && ${c}`), { cmd: 'and', conditions: [{ cmd: 'and', conditions: [A, B] }, C] });
    assert.deepEqual(cond(`expect('Hi', timeout: 200) || ${a}`), { cmd: 'or', conditions: [{ cmd: 'expect', label: 'Hi', timeout: 200 }, A] });
    cond(`env.userName != '' && (env.userRole == 'admin' || env.userRole == 'member')`);
    const [w] = steps(`while (${a} || ${b}, max: 3) { back() }`);
    assert.equal(w[0].condition.cmd, 'or');
    // A long one: still reads after formatting, which changes nothing the second time
    const long = Array.from({ length: 5 }, (_, k) => `env.some.long.key${k} == 'value ${k}'`).join(' || ');
    const src = wrap(`if ((${long}) && ${a}) { back() }`), out = m.formatBist(src);
    assert.ok(jsonEquals(parseBist(out).json, parseBist(src).json), out);
    assert.equal(m.formatBist(out), out);
    const written = toBist(parseBist(src).json);
    assert.equal(m.formatBist(written), written);
    assert.ok(jsonEquals(parseBist(written).json, parseBist(src).json));
  });
  test('a value that is true or false, and !', () => {
    const cond = (src) => { const [got, text] = steps(`if (${src}) { back() }`); assert.ok(text.includes(`if (${src}) {`), text); const f = `script('S', id: 's', units: [test('c', steps: [if (${src}) { back() }])]);`; assert.ok(m.formatBist(f).includes(`if (${src}) {`), m.formatBist(f)); return got[0].condition; };
    const on = cmp('{{env:isLogged}}', true), no = (condition) => ({ cmd: 'not', condition });
    assert.deepEqual(cond(`env.isLogged`), on);
    assert.deepEqual(cond(`!env.isLogged`), no(on));
    assert.deepEqual(cond(`'{{on}}'`), cmp('{{on}}', true));
    assert.deepEqual(cond(`!(env.a == 'b')`), no(cmp('{{env:a}}', 'b')));
    assert.deepEqual(cond(`!expect('Hi', timeout: 200) && !(env.isLogged || '{{n}}' == 1)`), { cmd: 'and', conditions: [no({ cmd: 'expect', label: 'Hi', timeout: 200 }), no({ cmd: 'or', conditions: [on, cmp('{{n}}', 1)] })] });
    steps(`while (!env.isLogged, max: 3) { wait(1) }`);
    assert.deepEqual(steps(`if (env.isLogged == true) { back() }`)[0][0].condition, on);
    const src = `script('S', id: 's', units: [test('c', steps: [if (!`;
    assert.ok(m.bistCompletions(src, src.length)?.items.some((i) => i.text === 'expect'));
  });
  test('a condition may be a check of the screen or a function of the file', () => {
    const [got, text] = steps(`if (expect('Sign in', timeout: 500)) { back() }`);
    assert.deepEqual(got[0].condition, { cmd: 'expect', label: 'Sign in', timeout: 500 });
    assert.match(text, /if \(expect\('Sign in', timeout: 500\)\) \{/);
    const r = parseBist(wrap(`if (signedOut()) { back() }`, `signedOut() => expect('Sign in', timeout: 500);\n`));
    assert.deepEqual(r.issues, []);
    assert.deepEqual(stepsOf(r.json)[0].condition, got[0].condition);
  });
  test('switch: the same as if / else if with one value', () => {
    const [got, text] = steps(`switch (env.role) { case 'admin': tap('A'); back(); break; case 'user': back(), default: wait(1) } back()`);
    assert.deepEqual(got[0], { cmd: 'if', condition: cmp('{{env:role}}', 'admin'), steps: [{ cmd: 'tap', label: 'A' }, back], else: [{ cmd: 'if', condition: cmp('{{env:role}}', 'user'), steps: [back], else: [{ cmd: 'wait', ms: 1 }] }] });
    assert.equal(got.length, 2);
    assert.match(text, /switch \(env\.role\) \{\n +case 'admin':\n +tap\('A'\),\n +back\(\),\n +case 'user':\n +back\(\),\n +default:\n +wait\(1\),\n +\}/);
    steps(`switch ('{{n}}') { case 1: back() case 2: back() }`);
  });
  test('while: a check or a comparison, with max', () => {
    const [got, text, json] = steps(`while (expect('More', timeout: 500), max: 5) { swipe(SwipeDirection.up) }`);
    assert.deepEqual(got[0], { cmd: 'loopWhile', condition: { cmd: 'expect', label: 'More', timeout: 500 }, max: 5, steps: [{ cmd: 'swipe', direction: 'up' }] });
    assert.equal(json.bist, '1.0');
    assert.match(text, /while \(expect\('More', timeout: 500\), max: 5\) \{/);
    const w = steps(`while ('{{n}}' == 'a') { getText('n', id: 'x') }`);
    assert.deepEqual(w[0][0].condition, cmp('{{n}}', 'a'));
    assert.equal(w[2].bist, '1.1');
  });
  test('for: the command loop, up or down', () => {
    const back1 = (from, to) => [{ cmd: 'loop', from, to, steps: [back] }];
    const [got, text, json] = steps(`for (var i = 1; i <= 3; i++) { back() }`);
    assert.deepEqual(got, back1(1, 3));
    assert.equal(json.bist, '1.0');
    assert.match(text, /for \(var i = 1; i <= 3; i\+\+\) \{\n/);
    assert.deepEqual(steps(`for (i = 0; i < 3; i++) { back() }`)[0], back1(0, 2));
    assert.deepEqual(steps(`for (var i = 3; i >= 1; i--) { back() }`)[0], back1(3, 1));
    assert.deepEqual(steps(`for (var i = 1; i <= 2; i++, note: 'why', onError: [wait(1)]) { back() }`)[0][0], { cmd: 'loop', from: 1, to: 2, steps: [back], note: 'why', onError: [{ cmd: 'wait', ms: 1 }] });
  });
  test('for between the parameters of a helper, up and down', () => {
    const helpers = `up(n) => [for (var i = 1; i <= n; i++) { back() }, wait(1)];\ndown(n) => [for (var i = n; i >= 1; i--) { back() }, wait(2)];\n`;
    const r = parseBist(wrap('up(3), down(4), up(2)', helpers));
    assert.deepEqual(r.issues, []);
    const text = toBist(r.json, { helpers: r.helpers }), again = parseBist(text);
    assert.deepEqual(again.issues, [], text);
    assert.ok(jsonEquals(again.json, r.json), text);
    assert.match(text, /up\(3\)/);
  });
  test('loop(…) and loopWhile(…) are gone from .bist: the message says what to write', () => {
    assert.match(messages(wrap(`loop(1, 3, [back()])`))[0], /not used in a \.bist file any more – write for \(var i = 1/);
    assert.match(messages(wrap(`loopWhile(expect('x'), [back()])`))[0], /any more – write while \(/);
    const src = `script('S', id: 's', units: [test('c', steps: [lo`;
    assert.ok(!m.bistCompletions(src, src.length)?.items.some((i) => i.text.startsWith('loop')));
  });
  test('mistakes', () => {
    const bad = (src, re) => { const got = messages(wrap(src)); assert.ok(got.length, src); assert.match(got[0], re); };
    bad(`for (var j = 1; j <= 3; j++) { back() }`, /always i/);
    bad(`for (var i = 1; i <= 3; i--) { back() }`, /Expected i\+\+/);
    bad(`for (var i = 5; i <= 3; i++) { back() }`, /never runs/);
    bad(`for (var i = 1; i <= 300; i++) { back() }`, /200/);
    bad(`switch ('a') { }`, /at least one case/);
    bad(`switch ('a') { default: back() case 'b': back() }`, /default is the last/);
    bad(`switch ('a') { case 'b': back() case 'b': back() }`, /twice/);
    bad(`switch ('a') { case 'b': case 'c': back() }`, /case needs at least one step/);
    bad(`while ('a' == 'b') { }`, /needs/);
  });
  test('format: stable, comments kept', () => {
    const src = `script('S', id: 's', units: [test('c', id: 'c', steps: [if('{{n}}'==1){back()}else{tap('A') // why\n} switch('{{a}}'){case 'x':back();// one\n tap('B'); default:back()} while(expect('M'),max:3){back()} for(var i=1;i<=3;i++){tap('{{i}}')}])]);\n`;
    const out = m.formatBist(src);
    for (const x of ["} else {", "switch ('{{a}}') {", "case 'x':", 'default:', "while (expect('M'), max: 3) {", 'for (var i = 1; i <= 3; i++) {', '// why', '// one']) assert.ok(out.includes(x), `${x}\n${out}`);
    assert.equal(m.formatBist(out), out);
    assert.ok(jsonEquals(parseBist(out).json, parseBist(src).json));
    const written = toBist(parseBist(src).json);
    assert.equal(m.formatBist(written), written);
  });
});

describe('errors have line:column', () => {
  const cases = [
    ['unknown command, with a suggestion', wrap(`tapp('x')`), /Unknown command "tapp" – did you mean tap\?/],
    ['unknown parameter', wrap(`tap('x', typo: 1)`), /tap has no parameter "typo" – did you mean type\?/],
    ['wrong type: text for a number', wrap(`wait('abc')`), /wait: ms must be a whole number/],
    ['wrong type: number for a text', wrap(`nav(3)`), /nav: path must be/],
    ['wrong enum value', wrap(`tap('x', type: WidgetType.buton)`), /WidgetType has no value "buton"/],
    ['enum value without its group', wrap(`tap('x', type: button)`), /did you mean WidgetType.button\?/],
    ['missing positional argument', wrap(`nav()`), /nav needs path/],
    ['too many positional arguments', wrap(`nav('/a', '/b')`), /nav takes 1 positional argument/],
    ['parameter given twice', wrap(`tap('x', label: 'y')`), /label is already given/],
    ['$ in a string', wrap(`log('Hi $name')`), /`\$` in a string is not supported/],
    ['missing comma', wrap(`nav('/a') nav('/b')`), /Expected "," or "]"/],
    ['unclosed string', wrap(`log('abc)`), /string/i],
    ['missing )', `script('S', id: 's', units: [];`, /Expected/],
    ['a test among steps', wrap(`test('x', steps: [])`), /steps must only contain commands – a test is not a step/],
    ['a step among units', `script('S', id: 's', units: [nav('/a')]);`, /units must only contain .* nav\(…\) is a step/],
    ['suite without units', `script('S', id: 's', units: [suite('A')]);`, /suite needs units/],
    ['variables are not supported', `var x = 1;\n${wrap(`nav('/a')`)}`, /./],
    ['a library with a syntax error', `f() => [tap('x');`, /Expected/],
    ['onError inside onError', wrap(`tap('x', onError: [tap('y', onError: [back()])])`), /one level only/],
    ['rules of the command (validateStep)', wrap(`pickFile('ftp://x')`), /url must start with https:\/\//],
  ];
  for (const [name, src, re] of cases) {
    test(name, () => {
      const r = parseBist(src);
      assert.ok(r.issues.length > 0, 'no issue');
      assert.match(r.issues[0].message, re);
      const i = r.issues[0];
      assert.ok(i.line >= 1 && i.col >= 1 && i.from <= i.to, JSON.stringify(i));
    });
  }
  test('the position points at the bad call', () => {
    const src = `script('S', id: 's', units: [\n  test('c', id: 'c', steps: [\n    nav('/a'),\n    tapp('x'),\n  ]),\n]);`;
    const i = parseBist(src).issues[0];
    assert.deepEqual([i.line, i.col], [4, 5]);
    assert.equal(src.slice(i.from, i.to), 'tapp');
  });
  test('several mistakes are all reported', () => {
    assert.equal(messages(wrap(`tapp('x'), tap('x', typo: 1), wait('a')`)).length, 3);
  });
});

describe('data.x, setting.x, env.x', () => {
  const src = (step, more = '') => `script('S', id: 's', locale: 'en', data: {lop: 'Piano', admin: {ten: 'An', email: 'a@example.com'}}, setting: {coChu: choice('Size', ['l', 'xl'], 'l'), cham: bool('Slow', false)}, ${more}units: [test('c', id: 'c', steps: [${step}])]);`;
  const read = (step) => { const r = parseBist(src(step)); assert.deepEqual(r.issues, [], step); assert.deepEqual(validate(r.json), []); return [stepsOf(r.json), roundTrip(r.json), r.json]; };
  const issues = (s) => parseBist(s).issues.map((i) => i.message);
  const bad = (s, re) => { const m = issues(s); assert.equal(m.length, 1, `${s}\n${m.join('\n')}`); assert.match(m[0], re); };
  test('they become placeholders in the JSON, and are written back the same way', () => {
    const [steps, text, json] = read(`input(data.lop, id: 'lop'), expect(data.admin.ten), tap(setting.coChu), tap(id: 'size-{{setting.coChu}}-{{data.lop}}'), expect(env.user.name), expect('Hi {{env:thu.homNay}}')`);
    assert.deepEqual(steps.map((s) => s.value ?? s.label ?? s.id), ['{{data.lop}}', '{{data.admin.ten}}', '{{data.coChu}}', 'size-{{data.coChu}}-{{data.lop}}', '{{env:user.name}}', 'Hi {{env:thu.homNay}}']);
    for (const x of ["input(data.lop, id: 'lop')", 'expect(data.admin.ten)', 'tap(setting.coChu)', "'size-{{setting.coChu}}-{{data.lop}}'", 'expect(env.user.name)', "'Hi {{env:thu.homNay}}'", "admin: {ten: 'An'", "coChu: choice('Size'"]) assert.ok(text.includes(x), `${x}\n${text}`);
    assert.deepEqual(json.data, { lop: 'Piano', admin: { ten: 'An', email: 'a@example.com' } });
    assert.deepEqual(json.settings, [{ id: 'coChu', label: 'Size', type: 'choice', options: ['l', 'xl'], default: 'l' }, { id: 'cham', label: 'Slow', type: 'bool', default: false }]);
  });
  test('as conditions', () => {
    const [steps, text] = read(`if (setting.cham && !env.isLogged && data.lop == 'Piano') { back() }`);
    assert.deepEqual(steps[0].condition.conditions.map((c) => c.cmd), ['compare', 'not', 'compare']);
    assert.ok(text.includes(`if (setting.cham && !env.isLogged && data.lop == 'Piano') {`), text);
  });
  test('a name nobody declared, or declared in the other one', () => {
    for (const x of ['data.no', 'data.admin.no', 'setting.no', 'data.coChu', 'setting.lop', "'{{data.no}}'", "'{{setting.no}}'"]) bad(src(`tap(${x})`), /./);
    bad(src('tap(setting.coChu.x)'), /./);
  });
  test('names are like the names of variables', () => {
    const decl = (d, s = '') => `script('S', id: 's', data: {${d}}, setting: {${s}}, units: [test('c', steps: [back()])]);`;
    for (const d of ["'co-chu': 1", "'cỡ': 1", "'1a': 1", "a: {'b-c': 1}"]) bad(decl(d), /./);
    bad(decl('', "'co-chu': bool('x', true)"), /./);
    assert.deepEqual(issues(decl('coChu: 1, co_chu: 2, _a1: 3')), []);
    bad(decl('x: 1', "x: bool('x', true)"), /in data and in setting/);
  });
  test('data, setting, env, arb are not names of functions, parameters, imports', () => {
    const t = "script('S', id: 's', units: [test('c', steps: [back()])]);";
    for (const n of ['data', 'setting', 'env', 'arb']) { assert.ok(issues(`${n}() => [back()];\n${t}`).length, n); assert.ok(issues(`f(${n}) => [tap(${n})];\n${t}`).length, n); }
  });
  test('what a project declares, for a file on its own', () => {
    const files = { 'data.bist': "data(lop: 'x', admin: {ten: 'An'});", 'setting.bist': "setting(cham: bool('Slow', false));" };
    const n = m.projectNames({ file: 'screens/a.bist', project: 'project.bist', read: (p) => files[p] ?? null });
    assert.deepEqual([[...n.data], [...n.setting]], [['lop', 'admin', 'admin.ten'], ['cham']]);
  });
  test('suggestions after the dot', () => {
    const names = { data: ['lop', 'admin.ten', 'admin.email'], setting: ['coChu'], env: ['user.name'] };
    const at = (code) => { const s = `script('S', id: 's', units: [test('c', steps: [${code}`; return m.bistCompletions(s, s.length, { names })?.items.map((i) => i.text); };
    assert.deepEqual(at('tap(data.'), ['lop', 'admin']);
    assert.deepEqual(at('tap(data.admin.'), ['ten', 'email']);
    assert.deepEqual(at('if (!setting.'), ['coChu']);
    assert.deepEqual(at('tap(env.us'), ['user']);
  });
});

describe('units and script', () => {
  test('script fields, settings, pre / after, suite / sequence', () => {
    const src = `script('Demo', id: 'demo', appIds: {'ios:a.b': '1.0.0'}, publish: 'Team', locale: 'en', tags: ['smoke'], data: {customer: 'alice'},
  setting: {user: text('User', 'alice', hint: 'h'), fast: bool('Fast', true), lang: choice('Lang', ['vi', 'en'], 'vi')},
  pre: [test('Start', id: 'start', steps: [nav('/')])],
  after: [test('End', id: 'end', steps: [nav('/')])],
  units: [suite('A', id: 'a', pre: [nav('/a')], units: [test('a1', id: 'a1', manual: 'Check by eye', steps: [])]), sequence('B', id: 'b', units: [test('b1', id: 'b1', writes: true, steps: [back()])])]);`;
    const r = parseBist(src);
    assert.deepEqual(r.issues, []);
    assert.equal(r.json.bist, '1.0');
    assert.equal(r.json.type, 'script');
    assert.deepEqual(r.json.settings.map((s) => s.type), ['text', 'bool', 'choice']);
    assert.deepEqual(r.json.units.map((u) => u.type), ['suite', 'sequence']);
    assert.equal(r.json.units[0].units[0].type, 'case');
    assert.deepEqual(validate(r.json), []);
    roundTrip(r.json);
  });
});

describe('the item of a file, and files of functions', () => {
  test('helpers before and after the script', () => {
    const src = `go() => nav('/a');\nscript('S', id: 's', units: [test('c', id: 'c', steps: [go(), back2()])]);\nback2() => back();\n`;
    const r = parseBist(src);
    assert.deepEqual(r.issues, []);
    assert.deepEqual(stepsOf(r.json).map((x) => x.cmd), ['nav', 'back']);
  });
  test('two items', () => {
    const b = `script('S', id: 's', units: []);`;
    const i = parseBist(`${b}\n${b}`).issues[0];
    assert.match(i.message, /A file holds one item/);
    assert.equal(i.line, 2);
  });
  test('a file without an item is a library of helpers: read and checked, nothing to export', () => {
    const r = parseBist(`// shared steps\nlogin(u, p) => [input(u, label: 'User'), input(p, label: 'Pass')];\nout() => tap('Sign out');\n`);
    assert.deepEqual(r.issues, []);
    assert.equal(r.json, null);
    assert.equal(r.library, true);
    assert.deepEqual(r.helpers.map((h) => h.name), ['login', 'out']);
    assert.match(m.BIST_LIBRARY_NOTE, /Only functions/);
  });
  test('toBist writes script(…);', () => {
    const text = toBist(parseBist(`script('S', id: 's', units: [test('c', id: 'c', steps: [nav('/a')])]);`).json);
    assert.match(text, /^script\(/m);
    assert.match(text, /\);\n?$/);
  });
});

describe('code of one item', () => {
  const src = `// file
login(u, p) => [input(u, label: 'User'), input(p, label: 'Pass')];
script('S', id: 's', units: [
  suite('Login', id: 'login', pre: [nav('/login')], units: [
    // empty fields
    test('Empty', id: 'empty', steps: [
      login('', ''),
      tap('Sign in'), // press
    ]),
    test('Ok', id: 'ok', steps: [login('a', 'b')]),
  ]),
  made('X'),
]);
made(n) => test(n, id: 'm', steps: [back()]);
`;
  test('parseBistUnit reads one item with the helpers of the file', () => {
    const { helpers } = parseBist(src);
    const r = m.parseBistUnit(`test('Empty', id: 'empty', steps: [login('', '')]),`, helpers);
    assert.deepEqual(r.issues, []);
    assert.equal(r.json.steps.length, 2);
    assert.match(m.parseBistUnit(`nav('/a')`, helpers).issues[0].message, /test\(…\), suite\(…\) or sequence/);
    assert.match(m.parseBistUnit(`test('a', steps: []), test('b', steps: [])`, helpers).issues[0].message, /Only one item/);
  });
  test('bistUnitAt gives the text of the item, comments and helper calls kept', () => {
    const p = m.bistUnitAt(src, [['units', 0], ['units', 0]]);
    const text = src.slice(p.from, p.to);
    assert.match(text, /^test\('Empty'/);
    assert.match(text, /login\('', ''\)/);
    assert.match(text, /\/\/ press/);
    assert.equal(p.ind, '    ');
    assert.equal(p.via, null);
    assert.match(src.slice(m.bistUnitAt(src, [['units', 0]]).from), /^suite\('Login'/);
  });
  test('an item made by a helper points at the helper call', () => {
    const p = m.bistUnitAt(src, [['units', 1]]);
    assert.equal(p.via.name, 'made');
    assert.equal(src.slice(p.via.from, p.via.to), "made('X')");
  });
  const json = () => JSON.parse(JSON.stringify(parseBist(src).json));
  const outside = (a, b, from, to) => { assert.equal(b.slice(0, from), a.slice(0, from)); assert.equal(b.slice(b.length - (a.length - to)), a.slice(to)); };
  test('patchBist: renaming an item changes only its first line', () => {
    const j = json();
    j.units[0].units[0].name = 'Empty fields';
    const out = m.patchBist(src, j);
    assert.ok(out);
    assert.equal(out, src.replace("test('Empty',", "test('Empty fields',"));
  });
  test('patchBist: steps changed – only that item is written again, the rest is the same byte for byte', () => {
    const j = json();
    j.units[0].units[1].steps.push({ cmd: 'back' });
    const out = m.patchBist(src, j);
    assert.ok(out);
    const p = m.bistUnitAt(src, [['units', 0], ['units', 1]]);
    outside(src, out, p.from, p.to);
    assert.ok(jsonEquals(parseBist(out).json, j));
  });
  test('patchBist: moving, adding, deleting items keeps the text of the others', () => {
    const j = json();
    const s = j.units[0].units;
    s.reverse();
    s.push({ type: 'case', id: 'new', name: 'New', steps: [{ cmd: 'back' }] });
    const out = m.patchBist(src, j);
    assert.ok(out);
    assert.match(out, /\/\/ press/);
    assert.match(out, /login\('', ''\)/);
    assert.ok(jsonEquals(parseBist(out).json, j));
    s.splice(0, 1);
    const out2 = m.patchBist(src, j);
    assert.ok(jsonEquals(parseBist(out2).json, j));
    assert.match(out2, /\/\/ press/);
  });
  test('patchBist: an item made by a helper that changed cannot be patched', () => {
    const j = json();
    j.units[1].name = 'Y';
    assert.equal(m.patchBist(src, j), null);
  });
  test('completions for the code of an item', () => {
    const at = (code, o) => m.bistCompletions(code, code.length, o)?.items.map((x) => x.text) ?? [];
    assert.ok(at('', { top: 'units' }).includes('suite'));
    assert.ok(at('', { top: 'units' }).includes('test'));
    assert.ok(at('', {}).includes('script'));
    assert.ok(at(`test('a', steps: [`, { top: 'units' }).includes('tap'));
  });
});

describe('JSON → .bist → JSON', () => {
  const demo = JSON.parse(fs.readFileSync(path.join(root, 'example/assets/bist/demo.json'), 'utf8'));
  test('demo.json gives the same JSON, same key order', () => {
    const text = roundTrip(migrate(demo));
    assert.equal(JSON.stringify(parseBist(text).json), JSON.stringify(migrate(demo)));
  });
  test('example/demo is the source of demo.json', () => {
    const out = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-demo-'));
    execFileSync('node', [cli, path.join(root, 'example/demo'), out]);
    assert.equal(fs.readFileSync(path.join(out, 'demo.json'), 'utf8'), fs.readFileSync(path.join(root, 'example/assets/bist/demo.json'), 'utf8'));
    fs.rmSync(out, { recursive: true, force: true });
  });
  test('repeated runs of steps become helpers', () => {
    const run = (n) => [{ cmd: 'input', value: `u${n}`, label: 'User' }, { cmd: 'input', value: 'p', label: 'Pass' }, { cmd: 'tap', label: 'Sign in' }];
    const json = migrate({ bist: '1.0', type: 'script', id: 's', name: 'S', locale: 'en', units: [1, 2, 3].map((n) => ({ type: 'case', id: `c${n}`, name: `c${n}`, steps: run(n) })) });
    const text = roundTrip(json);
    assert.match(text, /^signIn\(\w+\) => \[/m);
    assert.equal(roundTrip(json), toBist(json));
    assert.doesNotMatch(toBist(json, { autoHelpers: false }), /=> \[/);
  });
  test('line ending', () => {
    assert.match(toBist(migrate(demo), { eol: '\r\n' }), /\r\n/);
    assert.ok(parseBist(toBist(migrate(demo), { eol: '\r\n' })).json);
  });
  test('special strings survive', () => {
    const steps = ["a'b", 'c"d', "e'f\"g", '$x', '\\d', 'x\ny', 'tab\t', '{{tc:A.b}} and more', '\u0001'].map((v) => ({ cmd: 'log', message: v }));
    roundTrip({ bist: '1.0', type: 'script', id: 's', name: 'S', units: [{ type: 'case', id: 'c', name: 'c', steps }] });
  });
});

describe('editor help', () => {
  test('commands in a list of steps', () => {
    const src = wrap('');
    const off = src.indexOf('steps: [') + 8;
    const r = m.bistCompletions(src, off, { helpers: ['login'] });
    const texts = r.items.map((i) => i.text);
    assert.ok(texts.includes('tap') && texts.includes('expect') && texts.includes('login'));
  });
  test('parameter names inside a call, minus those given', () => {
    const src = wrap(`tap('x', ti)`);
    const off = src.indexOf('ti)') + 2;
    const r = m.bistCompletions(src, off);
    assert.ok(r.items.some((i) => i.text.startsWith('timeout')));
    assert.equal(src.slice(r.from, r.to), 'ti');
  });
  test('constants after a parameter', () => {
    const src = wrap(`tap('x', type: )`);
    const r = m.bistCompletions(src, src.indexOf('type: ') + 6);
    assert.ok(r.items.some((i) => i.text === 'WidgetType.button'));
  });
  test('ids in runTest', () => {
    const src = wrap(`runTest('lo')`);
    const r = m.bistCompletions(src, src.indexOf("lo')") + 2, { ids: ['login', 'logout', 'other'] });
    assert.deepEqual(r.items.map((i) => i.text).sort(), ['login', 'logout']);
  });
  test('help box: a line for each parameter, with its type', () => {
    const tap = m.bistSignatureLines('tap');
    assert.deepEqual(tap[0], { name: 'label', type: 'string', optional: true });
    assert.equal(tap.filter((p) => p.name === 'label').length, 1);
    const type = (name, p) => m.bistSignatureLines(name).find((x) => x.name === p)?.type;
    assert.equal(type('tap', 'match'), 'TextMatch');
    assert.equal(type('tap', 'onError'), 'step[]');
    assert.equal(type('test', 'name'), 'string');
    assert.equal(type('suite', 'units'), 'unit[]');
    assert.equal(type('script', 'pre'), 'unit[]');
    assert.equal(m.bistParamType('pre', 'script'), 'unit[]');
    assert.equal(m.bistParamType('pre', 'test'), 'step[]');
    for (const name of Object.keys(BIST_SIGNATURES)) for (const p of m.bistSignatureLines(name)) assert.ok(p.type && !['str', 'num', 'enum'].includes(p.type), `${name}.${p.name}: ${p.type}`);
    assert.deepEqual(m.bistSignatureLines('nothing'), []);
  });
  test('every function has its place in docs/references/scripts.md, in both languages', () => {
    for (const file of ['docs/references/scripts.md', 'docs/vi/references/scripts.md']) {
      const text = fs.readFileSync(path.join(root, file), 'utf8');
      const ids = [...text.matchAll(/<a id="([^"]+)"><\/a>/g)].map((x) => x[1]);
      const heads = [...text.matchAll(/^#+ (.+)$/gm)].map((x) => x[1].toLowerCase().replace(/[^\p{L}\p{N}\- ]/gu, '').replace(/ /g, '-'));
      assert.equal(new Set([...ids, ...heads]).size, ids.length + heads.length, `${file}: an anchor is there twice`);
      for (const name of Object.keys(BIST_SIGNATURES)) assert.ok(ids.includes(m.bistDocAnchor(name)), `${file}: no <a id="${m.bistDocAnchor(name)}"> for ${name}`);
    }
    assert.equal(m.bistDocUrl('tapLong'), `${m.REPO_URL}/blob/main/docs/references/scripts.md#taplong`);
    assert.equal(m.bistDocUrl('nothing'), '');
  });
  test('signature of the call at the cursor', () => {
    const src = wrap(`input('a', label: )`);
    const s = m.bistSignatureAt(src, src.indexOf('label: ') + 7);
    assert.equal(s.name, 'input');
    assert.equal(s.param, 'label');
    assert.match(s.text, /^input\(value/);
  });
  test('sections of one item', () => {
    const r = m.parseBistSections(`pre: [nav('/a')],\nsteps: [tap('x'), wait(1)],`, { pre: 'steps', steps: 'steps', after: 'steps' });
    assert.deepEqual(r.issues, []);
    assert.deepEqual(Object.fromEntries(Object.entries(r.values).map(([k, v]) => [k, v.length])), { pre: 1, steps: 2, after: 0 });
    assert.match(m.parseBistSections(`foo: []`, { steps: 'steps' }).issues[0].message, /Unknown section "foo"/);
  });
});

describe('command line', () => {
  const tmp = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-cli-'));
  const run = (...args) => {
    try {
      return { code: 0, out: execFileSync(process.execPath, [cli, ...args], { encoding: 'utf8', stdio: 'pipe' }) };
    } catch (e) {
      return { code: e.status, out: `${e.stdout}${e.stderr}` };
    }
  };
  test('.bist → pretty .json, existing files are kept', () => {
    const src = path.join(tmp, 'src'), out = path.join(tmp, 'out');
    fs.mkdirSync(src);
    fs.mkdirSync(out);
    fs.writeFileSync(path.join(src, 's.bist'), wrap(`nav('/a')`));
    fs.writeFileSync(path.join(out, 'old.json'), '{}');
    const r = run(src, out);
    assert.equal(r.code, 0, r.out);
    const text = fs.readFileSync(path.join(out, 's.json'), 'utf8');
    assert.match(text, /^\{\n {2}"bist": "1.0",/);
    assert.ok(text.endsWith('}\n'));
    assert.ok(fs.existsSync(path.join(out, 'old.json')), 'old.json was deleted');
  });
  test('errors: file:line:col and exit code 1', () => {
    const src = path.join(tmp, 'bad');
    fs.mkdirSync(src);
    fs.writeFileSync(path.join(src, 's.bist'), wrap(`tapp('x')`));
    const r = run(src, path.join(tmp, 'bad-out'));
    assert.equal(r.code, 1);
    assert.match(r.out, /s\.bist:1:\d+: Unknown command "tapp"/);
  });
  test('--to-bist checks the round trip and does not overwrite', () => {
    const dir = path.join(tmp, 'tb');
    fs.mkdirSync(dir);
    const r = run('--to-bist', path.join(root, 'example/assets/bist/demo.json'), dir);
    assert.equal(r.code, 0, r.out);
    assert.ok(fs.existsSync(path.join(dir, 'demo.bist')));
    assert.notEqual(run('--to-bist', path.join(root, 'example/assets/bist/demo.json'), dir).code, 0);
    assert.equal(run('--to-bist', path.join(root, 'example/assets/bist/demo.json'), dir, '--force').code, 0);
  });
});

describe('format version', () => {
  const json = (v) => ({ ...v, type: 'script', id: 's', name: 'S', locale: 'en', units: [{ type: 'case', name: 'c', steps: [{ cmd: 'log', message: 'x' }] }] });
  test('read: 1.0, schema 5 and a newer 1.x (with a warning); written as 1.0', () => {
    for (const v of [{ bist: '1.0' }, { schema: 5 }, { bist: '1.7' }]) {
      assert.deepEqual(validate(json(v)), []);
      assert.deepEqual(migrate(json(v)), json({ bist: '1.0' }));
      assert.equal(m.formatWarnings(json(v)).length, v.bist === '1.7' ? 1 : 0);
      assert.ok(jsonEquals(parseBist(toBist(json(v))).json, json({ bist: '1.0' })));
    }
  });
  test('another major or a newer schema is refused, not written as 1.0', () => {
    for (const [v, name] of [[{ bist: '2.0' }, 'format 2.0'], [{ schema: 6 }, 'schema 6']]) {
      assert.deepEqual(validate(json(v)), [`needs a newer flutter_bist: BIST ${name}, this one reads 1.x`]);
      assert.deepEqual(migrate(json(v)), json(v));
      assert.throws(() => toBist(json(v)), /needs a newer flutter_bist/);
    }
  });
  test('a missing or wrong version is an error', () => {
    for (const v of [{}, { schema: 3 }]) assert.match(validate(json(v)).join(), /is missing/);
    for (const bist of [1, '1', '1.0.0', 'x', '0.9']) assert.deepEqual(validate(json({ bist })), ['"bist" must be the format version, e.g. "1.0"']);
  });
});
