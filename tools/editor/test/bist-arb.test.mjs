// arb.<key>: the texts of the app, its languages and screen sizes
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';
import fs from 'node:fs';
import path from 'node:path';
import os from 'node:os';
import { crc32, deflateRawSync, inflateRawSync } from 'node:zlib';
import * as bist from '../../../bin/bist.mjs';

const CLI = fileURLToPath(new URL('../../../bin/bist.mjs', import.meta.url));
const ARB = {
  'app_en.arb': { close: 'Close', cancel: 'Close', added: 'Added “{name}”', '@added': { placeholders: { name: { type: 'String' } } }, left: '{count, plural, =0{All done} =1{1 job left} other{{count} jobs left}}', by: '{who, select, me{Yours} other{Of {who}}}', price: '{sum} đ', '@price': { placeholders: { sum: { type: 'int', format: 'decimalPattern' } } }, on: 'On {day}', '@on': { placeholders: { day: { type: 'DateTime', format: 'yMd' } } }, settings: 'Settings' },
  'app_vi.arb': { close: 'Đóng', cancel: 'Đóng lại', added: 'Đã thêm “{name}”', left: '{count, plural, =0{Xong hết} other{Còn {count} việc}}', by: '{who, select, me{Của bạn} other{Của {who}}}', price: '{sum} đ', on: 'Ngày {day}' },
  'app_zh_Hant.arb': { close: '關閉', cancel: '關閉', added: '已新增「{name}」', left: '{count, plural, other{剩 {count} 件}}', by: '{who}', price: '{sum} đ', on: '{day}', settings: '設定' },
};
const T = bist.readTexts(Object.entries(ARB).map(([name, x]) => ({ name, text: JSON.stringify(x) })), 'app_en.arb');
const wrap = (steps, more = '') => `script('A', id: 'a', locale: 'vi'${more}, units: [test('T', id: 't', steps: [${steps}])]);`;
const read = (steps, more) => bist.parseBist(wrap(steps, more), { texts: () => T });
const steps = (r) => r.json.units[0].steps;
const bad = (s, more) => read(s, more).issues.map((i) => i.message);
const all = ", locales: ['vi', 'en', 'zh-Hant']";

test('readTexts: languages of the files, the template', () => {
  assert.equal(T.base, 'en');
  assert.deepEqual(Object.keys(T.of), ['en', 'vi', 'zh-Hant']);
  assert.match(bist.readTexts([{ name: 'x.arb', text: '{}' }]).error, /language is not known/);
  assert.match(bist.readTexts([{ name: 'app_en.arb', text: '{' }]).error, /not valid JSON/);
  assert.match(bist.readTexts([{ name: 'app_vi.arb', text: '{}' }], 'app_en.arb').error, /app_en.arb is not there/);
  assert.deepEqual(bist.readL10nYaml("arb-dir: 'lib/i18n' # here\ntemplate-arb-file: app_vi.arb\n"), { dir: 'lib/i18n', template: 'app_vi.arb', escaping: false });
});

test('arb.key: the text of each language goes in the JSON', () => {
  const r = read("tap(arb.close), expect(arb.added(name: 'Tea')), expect(arb.left(count: 1)), expect('Now {{arb.close}}')", all);
  assert.deepEqual(r.issues, []);
  assert.deepEqual(steps(r).map((s) => s.label), ['{{arb.close}}', "{{arb.added(name: 'Tea')}}", '{{arb.left(count: 1)}}', 'Now {{arb.close}}']);
  assert.equal(r.json.texts, undefined);
  const { json, warnings } = bist.withTexts(r.json, r.texts);
  assert.deepEqual(warnings, []);
  assert.deepEqual(json.texts, {
    "added(name: 'Tea')": { vi: 'Đã thêm “Tea”', en: 'Added “Tea”', 'zh-Hant': '已新增「Tea」' },
    close: { vi: 'Đóng', en: 'Close', 'zh-Hant': '關閉' },
    'left(count: 1)': { vi: 'Còn 1 việc', en: '1 job left', 'zh-Hant': '剩 1 件' },
  });
  assert.equal(json.bist, '1.1');
  assert.deepEqual(bist.validate(json), []);
});

test('arb.key: values, languages asked for, a text not translated', () => {
  const r = read("expect(arb.left(count: 0)), expect(arb.by(who: 'me')), expect(arb.by(who: 'Lan')), expect(arb.price(sum: 1500000)), expect(arb.on(day: '1/2/2026')), tap(arb.settings), expect(arb.added(name: data.kid))", ", data: {kid: 'Na {1}'}");
  assert.deepEqual(r.issues, []);
  const { json, warnings } = bist.withTexts(r.json, r.texts);
  assert.deepEqual(Object.values(json.texts).map((x) => x.vi).sort(), ['1.500.000 đ', 'Của Lan', 'Của bạn', 'Ngày 1/2/2026', 'Settings', 'Xong hết', 'Đã thêm “{{data.kid}}”'].sort());
  assert.ok(Object.values(json.texts).every((x) => Object.keys(x).join() === 'vi'));
  assert.deepEqual(warnings, ['not translated to vi (the app shows the en text): settings']);
  assert.match(bist.withTexts({ ...r.json, locales: ['vi', 'ja'] }, T).warnings[0], /no texts in ja/);
});

test('arb.key: a value that is a text of the app too', () => {
  const r = read('expect(arb.added(name: arb.close))', all);
  assert.deepEqual(r.issues, []);
  assert.deepEqual(bist.withTexts(r.json, r.texts).json.texts, { 'added(name: arb.close)': { vi: 'Đã thêm “Đóng”', en: 'Added “Close”', 'zh-Hant': '已新增「關閉」' } });
});

test('arb.key: mistakes', () => {
  assert.match(bad('tap(arb.clos)')[0], /no text called clos – did you mean arb.close\?/);
  assert.match(bad('tap(arb.added)')[0], /needs name – arb.added\(name: …\)/);
  assert.match(bad("tap(arb.added(nme: 'x'))")[0], /has no "nme"/);
  assert.match(bad("tap(arb.close(name: 'x'))")[0], /takes no values/);
  assert.match(bad('tap(arb.left(count: data.n))', ', data: {n: 2}')[0], /count must be a number/);
  assert.match(bad('tap(arb.on(day: 5))')[0], /give it as the text shown/);
  assert.match(bad('tap(arb.a.b)')[0], /has one name/);
  assert.match(bad('tap(\'{{arb.nope}}\')')[0], /no text called nope/);
  assert.match(bad('tap(arb.close)', ", locales: ['en']").join() || bist.validate(read('tap(arb.close)', ", locales: ['en']").json).join(), /not in locales/);
});

test('arb.key: read without the .arb files, but not exported', () => {
  const r = bist.parseBist(wrap('tap(arb.whatever)'), {});
  assert.deepEqual(r.issues, []);
  assert.match(bist.validate(bist.withTexts(r.json, null).json).join(), /arb.whatever has no text/);
});

test('arb.key: the JSON is written back as it was', () => {
  const src = "tap(arb.close), expect(arb.added(name: 'It\\'s {x}')), expect(arb.added(name: data.n)), expect(arb.left(count: 2))";
  const r = read(src, ", data: {n: 'a'}"), { json } = bist.withTexts(r.json, T);
  const text = bist.toBist(json);
  assert.match(text, /tap\(arb\.close\)/);
  assert.match(text, /arb\.left\(count: 2\)/);
  assert.doesNotMatch(text, /texts/);
  assert.deepEqual(bist.parseBist(text, { texts: () => T }).json, r.json);
  assert.deepEqual(json.texts["added(name: 'It\\'s {x}')"] ?? Object.entries(json.texts).find(([k]) => k.includes('u007b'))[1], { vi: 'Đã thêm “It\'s {x}”' });
});

test('arb.key: kept when the file is changed in the editor', () => {
  const src = "script('A', id: 'a', locale: 'vi', texts: 'x_{locale}.arb', units: [\n  test('T', id: 't', steps: [\n    tap(arb.close),\n  ]),\n]);\n";
  const o = { texts: () => T }, j = structuredClone(bist.parseBist(src, o).json);
  j.name = 'B'; j.units[0].steps.push({ cmd: 'tap', label: '{{arb.cancel}}' });
  const out = bist.patchBist(src, j, o);
  assert.match(out, /texts: 'x_\{locale\}\.arb'/);
  assert.match(out, /tap\(arb\.cancel\)/);
  assert.deepEqual(bist.parseBist(out, o).json, j);
});

test('a function with a value put in a text of the app', () => {
  const r = bist.parseBist("open(who) => [tap(arb.added(name: who)), wait(1)];\n" + wrap("open('Na'), open('Lan')"), { texts: () => T });
  assert.deepEqual(r.issues, []);
  assert.equal(steps(r)[2].label, "{{arb.added(name: 'Lan')}}");
  assert.ok(bist.toBist(r.json, { helpers: r.helpers }));
});

test('sizes, locales: checked', () => {
  const v = (more, unit = '') => { const r = bist.parseBist(`script('A', id: 'a'${more}, units: [test('T', id: 't'${unit}, steps: [back()])]);`); return [...r.issues.map((i) => i.message), ...(r.json ? bist.validate(r.json) : [])].join('\n'); };
  assert.equal(v(", locale: 'vi', locales: ['vi', 'en'], sizes: ['phone', 'fold=344x882']", ", sizes: ['fold']"), '');
  assert.match(v(", sizes: ['watch']"), /size "watch" must be phone, tablet, desktop/);
  assert.match(v(", sizes: ['phone']", ", sizes: ['desktop']"), /size "desktop" is not one of the script: phone/);
  assert.match(v(", locales: ['vi']"), /needs locale/);
  assert.match(v(", locale: 'vi', locales: ['vi', 'VI']"), /twice/);
  assert.deepEqual(bist.bistSize('tablet'), { name: 'tablet', width: 820, height: 1180 });
});

test('findTexts: by key or by what it says, accents aside', () => {
  const names = (w, l) => bist.findTexts(T, w, l).map((x) => x.text);
  assert.deepEqual(names('dong', 'vi').slice(0, 2), ['close', 'cancel']);
  assert.deepEqual(names('dathem', 'vi'), ['added']);
  assert.equal(names('clo', 'vi')[0], 'close');
  assert.match(bist.findTexts(T, 'close', 'en')[0].detail, /Close/);
  assert.equal(bist.findTexts(T, 'added', 'vi')[0].insert, 'added(name: )');
  const src = "test('a', steps: [tap(arb.dong", at = bist.bistCompletions(src, src.length, { texts: T, locale: 'vi' });
  assert.equal(src.slice(at.from, at.to), 'dong');
  assert.equal(at.items[0].text, 'close');
});

test('toArb: texts that are one key only', () => {
  const r = bist.toArb("go() => [tap('Đóng'), tap(label: 'Đóng lại', timeout: 5)];\ntest('Đóng', id: 'x', steps: [go(), expect('Đã thêm “Na”'), input('Đóng', id: 'q'), expect('Máy chủ'), expect('Đóng', match: TextMatch.contains)]);\n", T, 'vi');
  assert.match(r.text, /go\(\) => \[tap\(arb\.close\), tap\(label: arb\.cancel, timeout: 5\)\];/);
  assert.match(r.text, /test\('Đóng'/);
  assert.match(r.text, /input\('Đóng'/);
  assert.deepEqual(r.unsure, [{ line: 2, text: 'Đã thêm “Na”', keys: ["arb.added(name: 'Na')"] }, { line: 2, text: 'Đóng', keys: ['arb.close'] }]);
  assert.deepEqual(r.unknown, [{ line: 2, text: 'Máy chủ' }]);
  // A text given to a function that finds by it, also one in another file, through another function
  const helpers = bist.arbHelpers(["open(id, tab) => [tap(id: id), tap(tab)];\nsome(x) => [tap(x, match: TextMatch.contains)];", "twice(t) => [open('Đóng', t)];"]);
  const h = bist.toArb("test('a', id: 'a', steps: [open('Đóng', 'Đóng'), twice('Đóng'), some('Đóng')]);", T, 'vi', helpers);
  assert.match(h.text, /open\('Đóng', arb\.close\), twice\(arb\.close\), some\('Đóng'\)/);
  assert.equal(h.unsure.length, 1);
  assert.equal(bist.toArb("test('a', steps: [tap('Close')]);", T, 'en').unsure[0].keys.length, 2);
});

test('command line: the .arb files are found by l10n.yaml, or by texts:', () => {
  const dir = fs.mkdtempSync(path.join(process.env.TMPDIR ?? os.tmpdir(), 'bist-arb-'));
  const put = (p, t) => { fs.mkdirSync(path.dirname(path.join(dir, p)), { recursive: true }); fs.writeFileSync(path.join(dir, p), t); };
  const run = (...a) => { try { return { out: execFileSync(process.execPath, [CLI, ...a], { cwd: dir, encoding: 'utf8', stdio: 'pipe' }), code: 0 }; } catch (e) { return { out: `${e.stdout}${e.stderr}`, code: e.status }; } };
  try {
    for (const [n, x] of Object.entries(ARB)) put(`lib/l10n/${n}`, JSON.stringify(x));
    put('pubspec.yaml', 'name: a\n');
    put('l10n.yaml', 'arb-dir: lib/l10n\ntemplate-arb-file: app_en.arb\n');
    put('bist/project.bist', "script('A', id: 'project', locale: 'vi', locales: ['vi', 'en'], sizes: ['phone', 'desktop']);\n");
    put('bist/data.bist', 'data();\n'); put('bist/setting.bist', 'setting();\n');
    for (const d of ['api', 'components', 'workflows']) put(`bist/${d}/common.bist`, 'none() => [back()];\n');
    put('bist/screens/home.bist', "test('Home', id: 'home', steps: [tap('Đóng'), expect('Lạ')]);\n");
    let r = run('--to-arb', 'bist');
    assert.equal(r.code, 0, r.out);
    assert.match(r.out, /home\.bist: 1 changed, 0 to choose, 1 not a text/);
    r = run('bist', 'out');
    assert.equal(r.code, 0, r.out);
    const j = JSON.parse(fs.readFileSync(path.join(dir, 'out/project.json'), 'utf8'));
    assert.deepEqual(j.texts, { close: { vi: 'Đóng', en: 'Close' } });
    assert.deepEqual([j.locales, j.sizes], [['vi', 'en'], ['phone', 'desktop']]);
    fs.renameSync(path.join(dir, 'l10n.yaml'), path.join(dir, 'x.yaml'));
    fs.renameSync(path.join(dir, 'lib/l10n'), path.join(dir, 'texts'));
    r = run('bist', 'out');
    assert.equal(r.code, 1);
    assert.match(r.out, /arb files of the app are not found/);
    put('bist/project.bist', "script('A', id: 'project', locale: 'vi', texts: '../texts/app_{locale}.arb');\n");
    r = run('bist', 'out');
    assert.equal(r.code, 0, r.out);
    // Those in the folder localizations of the project come first
    put('bist/localizations/app_vi.arb', '{"close":"Thôi"}');
    r = run('bist', 'out');
    assert.equal(r.code, 0, r.out);
    assert.deepEqual(JSON.parse(fs.readFileSync(path.join(dir, 'out/project.json'), 'utf8')).texts, { close: { vi: 'Thôi' } });
  } finally { fs.rmSync(dir, { recursive: true, force: true }); }
});

test('findAppTexts: l10n.yaml above the project, texts:, the only .arb files', () => {
  const files = new Map([['l10n.yaml', 'arb-dir: lib/l10n\ntemplate-arb-file: app_vi.arb\n'], ['lib/l10n/app_vi.arb', '{"a":"Đóng"}'], ['lib/l10n/app_en.arb', '{"a":"Close"}'], ['x/t_en.arb', '{"b":"B"}']]);
  assert.equal(bist.findAppTexts(files, 'test/bist').base, 'vi');
  assert.deepEqual(Object.keys(bist.findAppTexts(files, 'test/bist', '../../x/t_{locale}.arb').of), ['en']);
  assert.match(bist.findAppTexts(files, 'test/bist', '../x/t_{locale}.arb').error, /no file/);
  assert.match(bist.findAppTexts(files, '', 'x/t.arb').error, /needs \{locale\}/);
  // From inside the folder of the scripts, as VS Code and the desktop app give them
  assert.equal(bist.findAppTexts(new Map([...files].map(([p, t]) => [`../../${p}`, t])), '').base, 'vi');
  assert.match(bist.findAppTexts(new Map([['x/t_en.arb', '{}'], ['y/t_en.arb', '{}']])).error, /several folders/);
  assert.equal(bist.findAppTexts(new Map()), null);
  // Those of the project itself come before all others
  const own = new Map([...files, ['test/bist/localizations/app_ja.arb', '{"a":"閉じる"}']]);
  for (const pattern of ['', '../../x/t_{locale}.arb']) assert.deepEqual(Object.keys(bist.findAppTexts(own, 'test/bist', pattern).of), ['ja']);
  assert.equal(bist.findAppTexts(own, 'other').base, 'vi');
});

test('arbMarks, findBist: what each arb.<key> says', () => {
  const t = bist.readTexts([{ name: 'app_en.arb', text: '{"close":"Close","added":"Added {name}","help":"Help"}' }, { name: 'app_vi.arb', text: '{"close":"Đóng","added":"Đã thêm {name}"}' }], 'app_en.arb');
  const src = "tap(arb.close), expect(arb.added(name: 'Tea (hot)')), tap('{{arb.help}}'), tap(arb.none), data.arb.close";
  assert.deepEqual(bist.arbMarks(src, t, 'vi').map((m) => [src.slice(m.from, m.to), m.text, !!m.missing]), [
    ['arb.close', 'Đóng', false], ["arb.added(name: 'Tea (hot)')", 'Đã thêm Tea (hot)', false], ['arb.help', 'Help', true]]);
  assert.equal(bist.arbMarks('expect(arb.added(name: data.x))', t, 'vi')[0].text, 'Đã thêm {{data.x}}');
  const { hits } = bist.findBist(new Map([['a.bist', src]]), 'đóng', { texts: t });
  assert.deepEqual(hits.map((h) => [src.slice(h.from, h.to), h.says]), [['arb.close', 'Đóng']]);
  // The key itself: found once
  assert.equal(bist.findBist(new Map([['a.bist', 'tap(arb.close)']]), 'close', { texts: t }).hits.length, 1);
});

/** path → text of a .zip, read by its headers */
function unzip(b) {
  const out = new Map();
  for (let i = 0; b.readUInt32LE(i) === 0x04034b50;) {
    const method = b.readUInt16LE(i + 8), crc = b.readUInt32LE(i + 14), size = b.readUInt32LE(i + 18), n = b.readUInt16LE(i + 26), from = i + 30 + n + b.readUInt16LE(i + 28);
    const raw = b.subarray(from, from + size), data = method ? inflateRawSync(raw) : raw;
    assert.equal(data.length, b.readUInt32LE(i + 22)); assert.equal(crc32(data), crc);
    out.set(b.toString('utf8', i + 30, i + 30 + n), data.toString('utf8'));
    i = from + size;
  }
  return out;
}

test('projectZip: smaller with deflate, a file that does not get smaller is stored', () => {
  const files = new Map([['a.bist', 'x'], ['b.bist', 'tap(arb.close);\n'.repeat(200)]]);
  const plain = Buffer.from(bist.projectZip(files)), small = Buffer.from(bist.projectZip(files, (b) => deflateRawSync(b)));
  assert.ok(small.length < plain.length / 5);
  assert.equal(small.readUInt16LE(8), 0);
  for (const z of [plain, small]) assert.deepEqual(unzip(z), files);
});

test('--dart: the JSON as a Dart list, for a build that must not have the scripts', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-dart-')), src = path.join(root, 'a.bist'), dart = path.join(root, 'x', 'scripts.g.dart');
  try {
    fs.writeFileSync(src, "script(\"It's ''' here\", id: 'a', locale: 'vi', units: [test('One', id: 'one', steps: [tap('\\\\ \"q\"')])]);\n");
    execFileSync(process.execPath, [CLI, src, root, '--dart', dart], { stdio: 'pipe' });
    const text = fs.readFileSync(dart, 'utf8'), raw = [...text.matchAll(/r'''([^]*?)'''/g)];
    assert.match(text, /const bistScripts = <String>\[/);
    assert.deepEqual(raw.map((m) => JSON.parse(m[1])), [JSON.parse(fs.readFileSync(path.join(root, 'a.json'), 'utf8'))]);
    assert.throws(() => execFileSync(process.execPath, [CLI, src, root, '--dart', 'x.json'], { stdio: 'pipe' }), /Usage/);
  } finally { fs.rmSync(root, { recursive: true, force: true }); }
});

test('a password typed in a script is a warning', () => {
  const warn = (steps) => bist.formatWarnings({ bist: '1.2', type: 'script', id: 'a', name: 'A', units: [{ type: 'case', id: 'c', name: 'C', steps }] }).filter((w) => /password/.test(w));
  assert.deepEqual(warn([{ cmd: 'input', id: 'login-password', value: '{{env:password}}' }, { cmd: 'input', label: 'Mật khẩu', value: '' }, { cmd: 'input', id: 'compass', label: 'Name', value: 'x' }].slice(0, 2)), []);
  assert.match(warn([{ cmd: 'input', id: 'login-password', value: 'abc' }, { cmd: 'if', steps: [{ cmd: 'input', label: 'Mật khẩu', value: 'x1' }] }])[0], /2 steps type a password/);
  assert.match(warn([{ cmd: 'input', obscured: true, value: 'x1' }])[0], /1 step types/);
});

test('--pack: the project to give out with a build', () => {
  const root = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-pack-')), app = path.join(root, 'app'), dir = path.join(app, 'bist'), zip = path.join(root, 'app.zip');
  const put = (p, t) => { fs.mkdirSync(path.dirname(path.join(app, p)), { recursive: true }); fs.writeFileSync(path.join(app, p), t); };
  const run = (...a) => execFileSync(process.execPath, [CLI, '--pack', dir, zip, ...a], { encoding: 'utf8', stdio: 'pipe' });
  try {
    put('l10n.yaml', 'arb-dir: lib/l10n\ntemplate-arb-file: app_en.arb\n');
    for (const [n, x] of Object.entries(ARB)) put(`lib/l10n/${n}`, JSON.stringify(x));
    put('bist/project.bist', "// Build: 0.9.0\nscript('A', id: 'a', locale: 'vi');\n");
    put('bist/screens/one.bist', "test('Đóng', id: 'one', steps: [tap(arb.close)]);\n");
    for (const n of ['data', 'setting']) put(`bist/${n}.bist`, `${n}();\n`);
    for (const n of ['api', 'components', 'workflows']) put(`bist/${n}/.gitkeep`, '');
    put('bist/notes.txt', 'not of the project');
    assert.match(run('--build', '1.2.0 (34) a1b2c3d'), /4 \.bist, 3 \.arb/);
    const files = unzip(fs.readFileSync(zip));
    for (const n of ['project.bist', 'screens/one.bist', 'localizations/app_vi.arb', 'api/.gitkeep']) assert.ok(files.has(n), n);
    assert.match(files.get('project.bist'), /^\/\/ Build: 1\.2\.0 \(34\) a1b2c3d\nscript\('A'/);
    assert.deepEqual(JSON.parse(files.get('localizations/app_vi.arb')), ARB['app_vi.arb']);
    assert.ok(!files.has('notes.txt'));
    assert.deepEqual(fs.readdirSync(root).sort(), ['app', 'app.zip']);
    // A script with an error is not given out
    fs.rmSync(zip); put('bist/screens/one.bist', "test('Đóng', id: 'one', steps: [tap(arb.nope)]);\n");
    assert.throws(() => run(), /nope/);
    assert.ok(!fs.existsSync(zip));
  } finally { fs.rmSync(root, { recursive: true, force: true }); }
});
