// The layout of a project: folders api, components, screens, workflows; files data.bist, setting.bist
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { describe, test } from 'node:test';
import url from 'node:url';

const cli = path.join(path.dirname(url.fileURLToPath(import.meta.url)), '../../../bin/bist.mjs');
const { newProjectFiles, inProject, projectIssues, isProjectFile, parseBist, validate, formatBist } = await import(url.pathToFileURL(cli).href);
const DIRS = ['api', 'components', 'screens', 'workflows'];
const parse = (files) => parseBist(files.get('project.bist'), { file: 'project.bist', read: (p) => files.get(p) ?? null, list: () => files.keys() });
/** What the command line and the editor say about the files */
const messages = (files, dirs = DIRS) => [...projectIssues('project.bist', files.keys(), dirs), ...parse(files).issues].map((i) => `${i.file ?? 'project.bist'}: ${i.message}`);
/** The new project with some files changed (null: deleted) */
const project = (change = {}) => { const f = newProjectFiles('My App'); for (const [p, t] of Object.entries(change)) if (t == null) f.delete(p); else f.set(p, typeof t === 'function' ? t(f.get(p)) : t); return f; };
const one = (files, re, dirs) => { const m = messages(files, dirs); assert.equal(m.length, 1, m.join('\n')); assert.match(m[0], re); };

describe('project folders', () => {
  test('a new project is right, formatted, and has something in every folder', () => {
    const f = project();
    assert.deepEqual(messages(f), []);
    assert.deepEqual([...new Set([...f.keys()].filter((p) => p.includes('/')).map((p) => p.split('/')[0]))].sort(), [...DIRS].sort());
    for (const [p, t] of f) assert.equal(formatBist(t), t, p);
    const r = parse(f);
    assert.deepEqual(validate(r.json, 'project.json'), []);
    assert.deepEqual(r.json.units.map((u) => u.id), ['project.components', 'project.screens', 'project.workflows']);
    assert.deepEqual(r.json.settings.map((s) => s.id), ['language']);
  });
  test('missing folders, files', () => {
    one(project(), /Missing folders api, screens:/, ['components', 'workflows']);
    one(project({ 'setting.bist': null }), /Missing file setting\.bist:/);
    assert.deepEqual(messages(project({ 'data.bist': 'data();\n' })), []);
  });
  test('the item a file must have', () => {
    const s = "script('M', id: 'more', units: [test('a', steps: [back()])]);";
    one(project({ 'screens/more.bist': s }), /^screens\/more\.bist: /);
    one(project({ 'data.bist': s }), /^data\.bist: /);
    one(project({ 'api/sample_api.bist': (t) => `${t}\ntest('a', id: 'a', steps: [back()]);` }), /^api\/sample_api\.bist: /);
    one(project({ 'project.bist': "suite('a', id: 'a', units: []);" }), /^project\.bist: /);
  });
  test('units, data, settings of the script in project.bist: each has its own place', () => {
    for (const x of ["units: [test('a', steps: [back()])]", "data: {a: 'b'}", "setting: {slow: bool('Slow', false)}"]) one(project({ 'project.bist': `script('My App', id: 'project', ${x});` }), /^project\.bist: /);
    assert.deepEqual(messages(project({ 'screens/screen_1.bist': (t) => t.replace("id: 'screen_1.1',", "id: 'screen_1.1', data: {a: 'b'},") })), [], 'one test can have its own data');
  });
  test('files outside the folders are ignored and can not be imported', () => {
    assert.deepEqual(messages(project({ 'more.bist': "test('a', steps: [back()]);", 'old/broken.bist': 'script(' })), []);
    const g = project({ 'notes.bist': 'home() => [back()];', 'screens/screen_1.bist': (t) => `import '../notes.bist';\n${t}` });
    one(g, /^screens\/screen_1\.bist: Can't import it: notes\.bist is not part of the project/);
    const alone = (project) => parseBist(g.get('screens/screen_1.bist'), { file: 'screens/screen_1.bist', project, read: (p) => g.get(p) ?? null }).issues.length;
    assert.equal(alone('project.bist'), 1); assert.equal(alone(undefined), 0);
  });
  test('localizations: only the .arb files right in it, not needed', () => {
    assert.ok(inProject('localizations/app_en.arb'));
    for (const p of ['localizations/a.bist', 'localizations/old/app_en.arb', 'screens.arb', 'more/app_en.arb']) assert.ok(!inProject(p), p);
    assert.deepEqual(messages(project(), [...DIRS, 'localizations']), []);
  });
  test('which file is a project', () => {
    assert.ok(isProjectFile('project.bist') && isProjectFile('a/project.bist'));
    assert.ok(!isProjectFile('main.bist'));
  });
  test('command line: one .json without --entry; a wrong layout writes nothing', () => {
    const dir = fs.mkdtempSync(path.join(os.tmpdir(), 'bist-project-')), src = path.join(dir, 'src'), out = path.join(dir, 'out');
    try {
      for (const [p, t] of project()) { fs.mkdirSync(path.dirname(path.join(src, p)), { recursive: true }); fs.writeFileSync(path.join(src, p), t); }
      const run = () => spawnSync(process.execPath, [cli, src, out], { encoding: 'utf8' });
      let r = run();
      assert.equal(r.status, 0, r.stderr);
      assert.deepEqual(fs.readdirSync(out), ['project.json']);
      fs.mkdirSync(path.join(src, 'old')); fs.writeFileSync(path.join(src, 'old/a.bist'), 'script('); fs.writeFileSync(path.join(src, 'notes.bist'), 'script(');
      r = run();
      assert.equal(r.status, 0, r.stderr);
      assert.match(r.stdout, /Ignored, not part of the project: notes\.bist, old\//);
      assert.deepEqual(fs.readdirSync(out), ['project.json']);
      fs.rmSync(out, { recursive: true }); fs.rmSync(path.join(src, 'api'), { recursive: true });
      r = run();
      assert.equal(r.status, 1);
      assert.match(r.stderr, /project\.bist:1:1: Missing folder api:/);
      assert.ok(!fs.existsSync(out));
    } finally { fs.rmSync(dir, { recursive: true }); }
  });
});
