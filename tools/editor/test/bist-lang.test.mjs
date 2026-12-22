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
const wrap = (steps, extra = '') => `${extra}main() => script('S', id: 's', units: [test('c', id: 'c', locale: 'en', steps: [${steps}])]);`;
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
const POS = { pickFile: ["'https://example.com/a.png'"], swipe: ['SwipeDirection.up'], locale: ["'en'"], perf: ['PerfMode.start'] };
const NAMED = { status: '200' };
const enumSample = (key) => {
  const g = Object.keys(BIST_ENUMS).find((n) => n.toLowerCase().includes(key.toLowerCase())) ?? Object.keys(BIST_ENUMS)[0];
  return `${g}.${Object.keys(BIST_ENUMS[g])[0]}`;
};
const call = (cmd) => {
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
        const v = NAMED[k] ?? (t === 'enum' ? enumSample(k) : SAMPLE[t] ?? "'x'");
        const r = parseBist(wrap(call(cmd).replace(/\)$/, `${call(cmd).endsWith('()') ? '' : ', '}${k}: ${v})`)));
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
    assert.deepEqual(stepsOf(r.json).map((s) => s.message ?? s.text), ["a'b", "c'd", '^\\d+$', 'x\ny', 'té\n$', 'ab']);
  });
  test('numbers, bool, null, lists, maps, placeholders, enums', () => {
    const r = parseBist(wrap(`wait(-0 + 0), input(tc('Quản lý', 'userName'), text: 'User'), input(env('k'), text: 'A'), input(dataValue('d'), text: 'B'), tap(type: WidgetType.button, timeout: null), mockApi('/x', method: HttpMethod.post, status: 500)`).replace('-0 + 0', '250'));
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
  test('enum values may be written as plain strings', () => {
    const r = parseBist(wrap(`tap('x', type: 'button', match: 'contains')`));
    assert.deepEqual(r.issues, []);
  });
});

describe('helpers', () => {
  const src = wrap(`login('a', 'b'), tap('Go')`, `// sign in\nlogin(u, p) => [input(u, text: 'User'), input(p, text: 'Pass'), tap('OK')];\n`);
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
    assert.match(messages(wrap(`login('a')`, `login(u, p) => [input(u, text: 'U')];\n`))[0], /login takes 2 argument/);
    assert.match(messages(wrap(`f('a')`, `f(u) => [input(x, text: 'U')];\n`))[0], /Unknown name "x".*parameters: u/);
  });
  test('a helper calling itself is stopped', () => {
    assert.match(messages(wrap(`f()`, `f() => [f()];\n`))[0], /too deeply/);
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
    ['parameter given twice', wrap(`tap('x', text: 'y')`), /text is already given/],
    ['$ in a string', wrap(`log('Hi $name')`), /`\$` in a string is not supported/],
    ['missing comma', wrap(`nav('/a') nav('/b')`), /Expected "," or "]"/],
    ['unclosed string', wrap(`log('abc)`), /string/i],
    ['missing )', `main() => script('S', id: 's', units: [];`, /Expected/],
    ['a test among steps', wrap(`test('x', steps: [])`), /steps must only contain commands – a test is not a step/],
    ['a step among units', `main() => script('S', id: 's', units: [nav('/a')]);`, /units must only contain .* nav\(…\) is a step/],
    ['suite without units', `main() => script('S', id: 's', units: [suite('A')]);`, /suite needs units/],
    ['variables are not supported', `var x = 1;\n${wrap(`nav('/a')`)}`, /./],
    ['main() returns something else', `main() => test('c', id: 'c', steps: []);`, /main\(\) must return script/],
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
    const src = `main() => script('S', id: 's', units: [\n  test('c', id: 'c', steps: [\n    nav('/a'),\n    tapp('x'),\n  ]),\n]);`;
    const i = parseBist(src).issues[0];
    assert.deepEqual([i.line, i.col], [4, 5]);
    assert.equal(src.slice(i.from, i.to), 'tapp');
  });
  test('several mistakes are all reported', () => {
    assert.equal(messages(wrap(`tapp('x'), tap('x', typo: 1), wait('a')`)).length, 3);
  });
});

describe('units and script', () => {
  test('script fields, settings, pre / after, suite / sequence', () => {
    const src = `main() => script('Demo', id: 'demo', appIds: {'ios:a.b': '1.0.0'}, publish: 'Team', locale: 'en', tags: ['smoke'], data: {'user': 'alice'},
  settings: [BistSetting.text('user', 'User', 'alice', hint: 'h'), BistSetting.toggle('fast', 'Fast', true), BistSetting.choice('lang', 'Lang', ['vi', 'en'], 'vi')],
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

describe('main() and libraries', () => {
  test('helpers before and after main()', () => {
    const src = `go() => nav('/a');\nmain() => script('S', id: 's', units: [test('c', id: 'c', steps: [go(), back2()])]);\nback2() => back();\n`;
    const r = parseBist(src);
    assert.deepEqual(r.issues, []);
    assert.deepEqual(stepsOf(r.json).map((x) => x.cmd), ['nav', 'back']);
  });
  test('main() twice', () => {
    const b = `main() => script('S', id: 's', units: []);`;
    const i = parseBist(`${b}\n${b}`).issues[0];
    assert.match(i.message, /main\(\) is declared twice/);
    assert.equal(i.line, 2);
  });
  test('a file without main() is a library of helpers: read and checked, nothing to export', () => {
    const r = parseBist(`// shared steps\nlogin(u, p) => [input(u, text: 'User'), input(p, text: 'Pass')];\nout() => tap('Sign out');\n`);
    assert.deepEqual(r.issues, []);
    assert.equal(r.json, null);
    assert.equal(r.library, true);
    assert.deepEqual(r.helpers.map((h) => h.name), ['login', 'out']);
    assert.match(m.BIST_LIBRARY_NOTE, /No main\(\)/);
  });
  test('toBist writes main() => script(…);', () => {
    const text = toBist(parseBist(`main() => script('S', id: 's', units: [test('c', id: 'c', steps: [nav('/a')])]);`).json);
    assert.match(text, /^main\(\) => script\(/m);
    assert.match(text, /\);\n?$/);
  });
});

describe('code of one item', () => {
  const src = `// file
login(u, p) => [input(u, text: 'User'), input(p, text: 'Pass')];
main() => script('S', id: 's', units: [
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
    assert.ok(at('main() => ', {}).includes('script'));
    assert.ok(at(`test('a', steps: [`, { top: 'units' }).includes('tap'));
  });
});

describe('JSON → .bist → JSON', () => {
  const demo = JSON.parse(fs.readFileSync(path.join(root, 'example/assets/bist/demo.json'), 'utf8'));
  test('demo.json gives the same JSON, same key order', () => {
    const text = roundTrip(migrate(demo));
    assert.equal(JSON.stringify(parseBist(text).json), JSON.stringify(migrate(demo)));
  });
  test('example/assets/bist/demo.bist is the source of demo.json', () => {
    const r = parseBist(fs.readFileSync(path.join(root, 'example/assets/bist/demo.bist'), 'utf8'));
    assert.deepEqual(r.issues, []);
    assert.equal(JSON.stringify(r.json), JSON.stringify(demo));
  });
  test('repeated runs of steps become helpers', () => {
    const run = (n) => [{ cmd: 'input', value: `u${n}`, text: 'User' }, { cmd: 'input', value: 'p', text: 'Pass' }, { cmd: 'tap', text: 'Sign in' }];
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
    assert.deepEqual(tap[0], { name: 'text', type: 'string', optional: true });
    assert.equal(tap.filter((p) => p.name === 'text').length, 1);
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
  test('every function has its place in docs/references/commands.md, in both languages', () => {
    for (const file of ['docs/references/commands.md', 'docs/vi/references/commands.md']) {
      const text = fs.readFileSync(path.join(root, file), 'utf8');
      const ids = [...text.matchAll(/<a id="([^"]+)"><\/a>/g)].map((x) => x[1]);
      const heads = [...text.matchAll(/^#+ (.+)$/gm)].map((x) => x[1].toLowerCase().replace(/[^\p{L}\p{N}\- ]/gu, '').replace(/ /g, '-'));
      assert.equal(new Set([...ids, ...heads]).size, ids.length + heads.length, `${file}: an anchor is there twice`);
      for (const name of Object.keys(BIST_SIGNATURES)) assert.ok(ids.includes(m.bistDocAnchor(name)), `${file}: no <a id="${m.bistDocAnchor(name)}"> for ${name}`);
    }
    assert.equal(m.bistDocUrl('tapLong'), `${m.REPO_URL}/blob/main/docs/references/commands.md#taplong`);
    assert.equal(m.bistDocUrl('nothing'), '');
  });
  test('signature of the call at the cursor', () => {
    const src = wrap(`input('a', text: )`);
    const s = m.bistSignatureAt(src, src.indexOf('text: ') + 6);
    assert.equal(s.name, 'input');
    assert.equal(s.param, 'text');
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
