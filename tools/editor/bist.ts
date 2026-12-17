/**
 * BIST – write, check, bundle and export test scripts in TypeScript. A single file:
 * - **Script-writing library**: `import { BistScript, BistSuite, BistCase, tap, expect, … } from 'flutter_bist'` (resolves to this file / `bist.mjs`).
 * - **Tools**: `transpile`, `typecheck`, `bundleMjs` (shared by `editor.html` and the command line).
 * - **Editor page**: `npm run build` (in tools/editor) embeds this file into `bin/editor.html` – opens with a double click.
 * - **Export from the command line**: `node bin/bist.mjs <scripts dir> <JSON dir> [--mjs <dir>]`:
 *   `<id>.ts` → type check → standalone `<id>.mjs` (library embedded) → `node <id>.mjs` prints JSON → validate → `<id>.json` → app.
 *   The app only receives JSON (it never runs downloaded code). Needs the `typescript` package (installed here or globally).
 *
 * The JSON format (schema 5: the root is a BistScript) is identical to the Dart model (`lib/src/unit.dart`, `script.dart`, `action.dart`, exported by `package:flutter_bist/flutter_bist.dart`) – the in-app runner reads it with `BistScript.fromJson`.
 * The old format (schema 4, root BistSuite / BistSequence) is still read; `migrate(json)` converts it (the editor does it when opening a file).
 * When changing commands / validation rules here, change the Dart model too. After editing this file run `npm run build` to regenerate `bin/bist.mjs`, `bin/bist.d.ts`.
 *
 * ```ts
 * import { BistScript, BistCase, WidgetType, input, tap, expect, printJson } from 'flutter_bist';
 *
 * const login = (user: string, pass: string) => [
 *   input(user, { text: 'Username' }),
 *   input(pass, { text: 'Password' }),
 *   tap({ text: 'SIGN IN', type: WidgetType.button }),
 * ];
 *
 * printJson(BistScript({ id: 'login', name: 'Login', appIds: { 'android:com.example.app': '1.2.0' }, units: [
 *   BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ text: 'Please enter your username and password.' })] }),
 * ] }));
 * ```
 */

// Runs both in node and in the browser – no dependency on Node / DOM types
declare const console: { log(...args: unknown[]): void; error(...args: unknown[]): void; warn(...args: unknown[]): void };
declare const process: any;
declare const btoa: ((s: string) => string) | undefined;

/** JSON format version – same as `kTestScriptSchema` in the Dart model */
export const SCHEMA = 5;

/** Schema of the old format (root BistSuite / BistSequence) – still read, converted by `migrate` */
export const OLD_SCHEMA = 4;

/** Platforms of the `appIds` keys (`<platform>:<package>`) */
export const PLATFORMS = ['android', 'ios', 'web', 'macos', 'windows', 'linux'];

// ==== Types ====

/** Kind of widget for `type:` (`checkbox` also covers switches) */
export const WidgetType = { button: 'button', input: 'input', text: 'text', image: 'image', checkbox: 'checkbox', radio: 'radio', dropdown: 'dropdown' } as const;
export type WidgetType = (typeof WidgetType)[keyof typeof WidgetType];

export const LogLevel = { debug: 'debug', info: 'info', warn: 'warn', error: 'error', damage: 'damage', success: 'success' } as const;
export type LogLevel = (typeof LogLevel)[keyof typeof LogLevel];

export const SwipeDirection = { up: 'up', down: 'down', left: 'left', right: 'right' } as const;

/** How `text` / `value` is compared: exact (default), contains, regular expression */
export const TextMatch = { exact: 'exact', contains: 'contains', regex: 'regex' } as const;
export type TextMatch = (typeof TextMatch)[keyof typeof TextMatch];

/** HTTP method for mockApi */
export type HttpMethod = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
const HTTP_METHODS = ['GET', 'POST', 'PUT', 'PATCH', 'DELETE'];
export type SwipeDirection = (typeof SwipeDirection)[keyof typeof SwipeDirection];

/** One action (step) – the JSON sent to the app */
export interface BistAction {
  readonly cmd: string;
  readonly [key: string]: unknown;
}

/** Widget finder: the widget must match **all** given properties */
export interface Find {
  /** Text on screen (including input labels / hints, tooltips, Semantics labels) – exact match */
  text?: string;
  /** The widget's `Key` (`ValueKey('login.submit')`); without `text`, `match: 'contains'` / `'regex'` compares the Key too (`lab-job-`, `^lab-job-\\d+$`) */
  id?: string;
  /** Widget kind */
  type?: WidgetType;
  /** Icon of an icon-only button: Material icon name (`add`, `logout`, …) or image / SVG icon file name (`ic_save.svg` → `save`) */
  icon?: string;
  /** Only search on the screen with this route */
  route?: string;
  /** Only search inside the element with this Key (its subtree), or the closest block (card, list row, dialog) around this text */
  inside?: string;
  /** How `text` (without `text`: `id`; and expect's `value`) is compared: `exact` (default), `contains`, `regex` regular expression */
  match?: TextMatch;
}

/** Common options */
export interface Opt {
  /** Timeout (ms), default 5000 */
  timeout?: number;
  /** Note shown in Test results and the logs */
  note?: string;
  /** Take a screenshot at this step (failed steps always take one) */
  shot?: boolean;
  /** Actions to run when the step fails; if they all pass, the run continues (one level only) */
  onError?: BistAction[];
}

/** Extra conditions for expect / notExpect */
export interface FieldState {
  /** Button / field is enabled (`true`) or disabled (`false`) */
  enabled?: boolean;
  /** Current text in the input (after the app's filtering / trimming) */
  value?: string;
  /** Field has focus */
  focused?: boolean;
  /** Field hides its characters (password) */
  obscured?: boolean;
  /** Field's max length */
  maxLength?: number;
  /** Number of matching widgets on screen (e.g. a 20-row list); notExpect: any other number */
  count?: number;
  /** Checkbox / switch / radio next to the widget is on */
  checked?: boolean;
  /** Tab / chip / list item is selected */
  selected?: boolean;
}

/** Properties shared by every node in the tree */
export interface UnitProps {
  name: string;
  /** For calling it again (`runTest(id)`) and running it alone (`BIST_RUN_IDS=<id>`); unique across all files */
  id?: string;
  /** Values the steps use as `{{data.<key>}}`, merged script → suite → case (the nearest wins). No passwords / codes: use tc() */
  data?: Record<string, unknown>;
  /** Case that can't be automated (the reason) – result is "Needs tester" */
  manual?: string;
  /** Creates / changes data – only runs on non-Production servers */
  writes?: boolean;
  /**
   * Language the steps are written for (`vi`, `en-US`): the app switches to it before the first step (before a suite's
   * `pre`) and back after (`BistProvider.switchLocale`). Children of a suite use it. Steps that find by `text` only need one.
   */
  locale?: string;
  /** Labels: ids of the test cases it covers in a case store (`DN-001`) or groups (`smoke`); run with `BIST_RUN_TAGS` */
  tags?: string[];
  /** Setup / cleanup (BistSuite: around each child; BistSequence: once) */
  pre?: BistAction[];
  after?: BistAction[];
}

export interface BistCaseNode extends UnitProps {
  readonly type: 'case';
  steps: BistAction[];
}

export interface BistSuiteNode extends UnitProps {
  readonly type: 'suite' | 'sequence';
  units: BistUnitNode[];
}

export type BistUnitNode = BistCaseNode | BistSuiteNode;

/** A run setting of a script: asked in a popup before a run from the BIST box; MCP `run` / CI `BIST_SETTINGS` give values; else `default`. Steps read it as `{{data.<id>}}`. */
export interface BistSettingNode {
  id: string;
  label: string;
  type: 'text' | 'bool' | 'choice';
  default: string | boolean;
  /** Values of type choice */
  options?: string[];
  hint?: string;
}

/** Root of a script file */
export interface ScriptProps {
  name: string;
  /** Same as the file name */
  id: string;
  /** Apps it is written for: `{ 'android:com.example.app': '1.107.0' }` – `<platform>:<package>` → version name ('' = any). Another app: "Not applicable"; another version: a warning. */
  appIds?: Record<string, string>;
  /** Who published it, when (`2026-12-14`); when it was made / last saved (filled by BIST Editor) */
  publish?: string;
  publishDate?: string;
  createDate?: string;
  lastModify?: string;
  writes?: boolean;
  locale?: string;
  tags?: string[];
  /** Start of the data merge (`{{data.<key>}}`) */
  data?: Record<string, unknown>;
  settings?: BistSettingNode[];
  /** Units (a login case…) run once before the whole script; one fails → the units are "Blocked" */
  pre?: BistUnitNode[];
  /** Units run once after the whole script, always */
  after?: BistUnitNode[];
  units: BistUnitNode[];
}

export interface BistScriptNode extends ScriptProps {
  readonly type: 'script';
}

// ==== Command table (same as `_fields` in the Dart model) ====

const OPT = ['timeout', 'note', 'shot', 'onError'];
const FIND_KEYS = ['text', 'id', 'type', 'icon', 'route', 'inside', 'match'];
const FIELD_STATE = ['enabled', 'value', 'focused', 'obscured', 'maxLength', 'count', 'checked', 'selected'];
const RESERVED_VARS = ['now', 'date', 'tc', 'i', 'data', 'env'];
const STRING_KEYS = [
  'text', 'id', 'icon', 'route', 'inside', 'note', 'value', 'script', 'path', 'name', 'tag', 'start', 'end',
  'chars', 'format', 'url', 'key', 'message', 'yes', 'no', 'initial', 'hint', 'api',
];

/** Secret-looking keys / paths – getEnv, getLog refuse them */
export const SECRET_PATTERN = /token|password|passwd|secret|crypto|apikey|api_key|private|cookie|authorization|header|credential|mat_?khau/i;

/** Placeholders replaced at run time: `{{tc:group.field}}`, `{{env:key}}`, `{{data.key}}`, `{{date:+1}}` (`dd/MM/yyyy`; other format: `{{date:+1|d}}`, `{{date|dd-MM-yyyy}}`), `{{now}}`, `{{i}}`, `{{variable}}` */
export const VALUE_PATTERN = /\{\{(tc:[^{}]+|env:[^{}]+|data\.[A-Za-z0-9_.\-]+|date(?::[+-](?:\d+|[A-Za-z_][A-Za-z0-9_]*))?(?:\|[dMy/.\- ]+)?|[A-Za-z_][A-Za-z0-9_]*)\}\}/g;

const FIELDS: Record<string, { main: string[]; extra: string[]; find: boolean }> = {
  // tap, input
  tap: { main: [], extra: [], find: true },
  tapLong: { main: [], extra: [], find: true },
  tapDouble: { main: [], extra: [], find: true },
  hover: { main: [], extra: [], find: true },
  input: { main: ['value'], extra: [], find: true },
  inputDate: { main: ['value'], extra: [], find: true },
  inputDateRange: { main: ['start', 'end'], extra: [], find: true },
  pickFile: { main: ['url'], extra: ['name'], find: false },
  // check
  expect: { main: [], extra: FIELD_STATE, find: true },
  notExpect: { main: [], extra: FIELD_STATE, find: true },
  // navigate, scroll, wait
  back: { main: [], extra: [], find: false },
  swipe: { main: ['direction'], extra: [], find: true },
  wait: { main: ['ms'], extra: [], find: false },
  runTest: { main: ['script'], extra: [], find: false },
  // loops, generated data
  loop: { main: ['from', 'to', 'steps'], extra: [], find: false },
  loopWhile: { main: ['condition', 'steps'], extra: ['max'], find: false },
  randInt: { main: ['name', 'min', 'max'], extra: ['format'], find: false },
  randText: { main: ['name', 'minLength', 'maxLength'], extra: ['chars', 'format'], find: false },
  // read values
  getText: { main: ['name'], extra: [], find: true },
  getLog: { main: ['name', 'tag'], extra: ['path', 'level'], find: false },
  getEnv: { main: ['name', 'key'], extra: ['value'], find: false },
  // print, notify, ask the tester
  log: { main: ['message'], extra: [], find: false },
  toast: { main: ['message'], extra: [], find: false },
  confirm: { main: ['message'], extra: ['yes', 'no'], find: false },
  ask: { main: ['name', 'message'], extra: ['initial', 'hint'], find: false },
  // for developers
  nav: { main: ['path'], extra: [], find: false },
  server: { main: ['name'], extra: [], find: false },
  locale: { main: ['value'], extra: [], find: false },
  toggle: { main: ['id', 'on'], extra: [], find: false },
  // save what is on screen (snapshot lines) next to the screenshots, for bug reports
  snapshot: { main: [], extra: [], find: false },
  expectLog: { main: ['tag'], extra: ['level', 'since'], find: false },
  // mock server (removed automatically when the run ends)
  mockApi: { main: ['api'], extra: ['status', 'body', 'delay', 'times', 'method', 'keep'], find: false },
  offline: { main: [], extra: ['on', 'keep'], find: false },
  resetApi: { main: [], extra: [], find: false },
  // frame timing
  perf: { main: ['mode'], extra: ['budgetMs', 'maxSlowPercent', 'maxP90Ms'], find: false },
};

export const COMMANDS = Object.keys(FIELDS);

// ==== Validation ====

type Json = Record<string, unknown>;

const isInt = (v: unknown): v is number => typeof v === 'number' && Number.isInteger(v);
const isRatioOk = (v: unknown) => typeof v === 'string';

function validateStep(raw: unknown, p: string, nested: boolean, e: string[]): void {
  if (raw === null || typeof raw !== 'object' || Array.isArray(raw) || !((raw as Json).cmd as string in FIELDS)) {
    e.push(`${p}: unknown command – available: ${COMMANDS.join(', ')}`);
    return;
  }
  const st = raw as Json;
  const cmd = st.cmd as string;
  const f = FIELDS[cmd];
  const allowed = [...f.main, ...f.extra, ...(f.find ? FIND_KEYS : []), ...OPT];
  for (const k of Object.keys(st)) {
    if (k !== 'cmd' && !allowed.includes(k)) e.push(`${p}: ${cmd} has no parameter "${k}" (allowed: ${allowed.join(', ')})`);
  }
  for (const k of f.main) if (st[k] === undefined || st[k] === null) e.push(`${p}: ${cmd} is missing "${k}"`);
  for (const k of STRING_KEYS) {
    const v = st[k];
    if (v !== undefined && v !== null && typeof v !== 'string') e.push(`${p}: ${k} must be a string`);
    if (v === '' && k !== 'value') e.push(`${p}: ${k} must not be empty`);
  }
  const hasTarget = ['text', 'id', 'icon', 'type'].some((k) => st[k] != null);
  if (['tap', 'tapLong', 'tapDouble', 'hover'].includes(cmd) && !hasTarget) e.push(`${p}: ${cmd} needs at least one of text, id, icon, type`);
  if ((cmd === 'expect' || cmd === 'notExpect') && !hasTarget && st.route == null) e.push(`${p}: ${cmd} needs at least one of ${FIND_KEYS.join(', ')}`);
  for (const k of FIELD_STATE) {
    if (cmd.endsWith('xpect') && st[k] != null && !hasTarget) e.push(`${p}: ${k} needs a widget to check (text, id, icon, type)`);
  }
  for (const k of ['focused', 'obscured', 'enabled', 'shot', 'checked', 'selected', 'on', 'keep']) if (st[k] != null && typeof st[k] !== 'boolean') e.push(`${p}: ${k} must be true | false`);
  if (st.match != null) {
    if (!Object.values(TextMatch).includes(st.match as TextMatch)) e.push(`${p}: match must be ${Object.values(TextMatch).join(' | ')}`);
    if (st.text == null && st.value == null && st.route == null && st.id == null) e.push(`${p}: match needs text, id, value or route`);
    if (st.match === 'regex') {
      for (const k of ['text', 'value', 'route', ...(st.text == null ? ['id'] : [])]) {
        const v = st[k];
        if (typeof v === 'string' && !v.includes('{{')) { try { new RegExp(v); } catch { e.push(`${p}: ${k} is not a valid regex`); } }
      }
    }
  }
  if (st.count != null && !(isInt(st.count) && st.count >= 0)) e.push(`${p}: count must be an integer ≥ 0`);
  if (cmd === 'mockApi') {
    if (st.status != null && !(isInt(st.status) && st.status >= 100 && st.status <= 599)) e.push(`${p}: status must be 100..599`);
    if (st.delay != null && !(isInt(st.delay) && st.delay >= 0)) e.push(`${p}: delay must be a number of ms ≥ 0`);
    if (st.times != null && !(isInt(st.times) && st.times >= 1)) e.push(`${p}: times must be ≥ 1`);
    if (st.method != null && !HTTP_METHODS.includes(st.method as string)) e.push(`${p}: method must be ${HTTP_METHODS.join(' | ')}`);
    if (st.body != null && typeof st.body !== 'string' && typeof st.body !== 'object') e.push(`${p}: body must be JSON text, a JSON object or a list`);
  }
  if (st.since != null && !(st.since === 'case' || st.since === 'run' || (isInt(st.since) && st.since >= 1))) e.push(`${p}: since must be "case", "run" or a step number ≥ 1`);
  for (const k of ['from', 'to', 'min', 'max', 'minLength', 'maxLength']) if (st[k] != null && !isInt(st[k])) e.push(`${p}: ${k} must be an integer`);
  const mx = st.maxLength, mn = st.minLength;
  if ((isInt(mx) && mx < 0) || (isInt(mn) && (mn < 0 || (isInt(mx) && mn > mx)))) e.push(`${p}: minLength ≤ maxLength, ≥ 0`);
  if (cmd === 'randInt' && isInt(st.min) && isInt(st.max) && st.min > st.max) e.push(`${p}: min ≤ max`);
  if (cmd === 'loopWhile' && isInt(st.max) && st.max < 1) e.push(`${p}: max ≥ 1`);
  if (cmd === 'loop' && isInt(st.from) && isInt(st.to) && Math.abs(st.to - st.from) > 200) e.push(`${p}: loop allows at most 200 iterations`);
  for (const k of ['key', 'path']) {
    if ((cmd === 'getEnv' || cmd === 'getLog') && typeof st[k] === 'string' && SECRET_PATTERN.test(st[k] as string)) e.push(`${p}: secret values are not allowed (${k} "${st[k]}")`);
  }
  if (['randInt', 'randText', 'getText', 'getLog', 'getEnv', 'ask'].includes(cmd)) {
    const n = st.name;
    if (typeof n === 'string' && (!/^[A-Za-z_][A-Za-z0-9_]*$/.test(n) || RESERVED_VARS.includes(n))) {
      e.push(`${p}: variable name "${n}" may only contain letters, digits, _ and must not be ${RESERVED_VARS.join(', ')}`);
    }
  }
  if (cmd === 'locale' && typeof st.value === 'string' && !LOCALE.test(st.value) && !st.value.includes('{{')) e.push(`${p}: locale value must be a language code like vi, en or en-US`);
  if (cmd === 'pickFile' && typeof st.url === 'string' && !/^(https:\/\/|\{\{)/.test(st.url)) e.push(`${p}: url must start with https://`);
  if (st.type != null && !Object.values(WidgetType).includes(st.type as WidgetType)) e.push(`${p}: type must be ${Object.values(WidgetType).join(' | ')}`);
  if (st.direction != null && !Object.values(SwipeDirection).includes(st.direction as SwipeDirection)) e.push(`${p}: swipe direction must be ${Object.values(SwipeDirection).join(' | ')}`);
  if (st.level != null && !Object.values(LogLevel).includes(st.level as LogLevel)) e.push(`${p}: level must be ${Object.values(LogLevel).join(' | ')}`);
  if (st.timeout != null && !(isInt(st.timeout) && st.timeout > 0)) e.push(`${p}: timeout must be a number of ms > 0`);
  if (cmd === 'wait' && !(isInt(st.ms) && st.ms >= 0)) e.push(`${p}: wait needs a number of ms ≥ 0`);
  if (cmd === 'loop' || cmd === 'loopWhile') {
    const steps = st.steps;
    if (!Array.isArray(steps) || !steps.length) e.push(`${p}: ${cmd} needs steps (at least 1 action)`);
    else steps.forEach((s, j) => validateStep(s, `${p} steps[${j + 1}]`, false, e));
  }
  if (cmd === 'loopWhile') {
    const c = st.condition as Json | undefined;
    if (!c || typeof c !== 'object' || (c.cmd !== 'expect' && c.cmd !== 'notExpect')) e.push(`${p}: loopWhile needs a condition: expect(...) or notExpect(...)`);
    else validateStep(c, `${p} condition`, true, e);
  }
  const list = st.onError;
  // `onError: []` = no onError
  if (list != null && !(Array.isArray(list) && !list.length)) {
    if (nested) e.push(`${p}: commands inside onError cannot have their own onError (one level only)`);
    else if (!Array.isArray(list)) e.push(`${p}: onError must be a list of commands, e.g. [nav('login')]`);
    else list.forEach((s, j) => validateStep(s, `${p} onError[${j + 1}]`, true, e));
  }
  void isRatioOk;
}

/** Keys of `data` / ids of `settings` */
export const DATA_KEY = /^[A-Za-z_][A-Za-z0-9_-]*$/;

/** Language code of `locale`: `vi`, `en`, `en-US`, `zh-Hant-TW` (`_` is accepted for `-`) */
export const LOCALE = /^[A-Za-z]{2,3}([-_][A-Za-z0-9]{2,8})*$/;

function validateData(data: unknown, where: string, e: string[]): void {
  if (data == null) return;
  if (typeof data !== 'object' || Array.isArray(data)) return void e.push(`${where}: data must be an object, e.g. {"customer": "BIST shop"}`);
  for (const k of Object.keys(data as Json)) if (!DATA_KEY.test(k)) e.push(`${where}: data key "${k}" may only contain letters, digits, _ and -`);
}

/** Fields every node has (the root script too) */
function validateCommon(c: Json, where: string, e: string[]): void {
  if (c.manual != null && typeof c.manual !== 'string') e.push(`${where}: manual must be a string (the reason)`);
  if (c.writes != null && typeof c.writes !== 'boolean') e.push(`${where}: writes must be true | false`);
  if (c.locale != null && (typeof c.locale !== 'string' || !LOCALE.test(c.locale))) e.push(`${where}: locale must be a language code like vi, en or en-US`);
  if (c.tags != null && (!Array.isArray(c.tags) || c.tags.some((t: unknown) => typeof t !== 'string' || !/^[^\s,]+$/.test(t)))) {
    e.push(`${where}: tags must be a list of words without spaces or commas`);
  }
  validateData(c.data, where, e);
}

/** [old]: the old format (schema 4) – minVersion / maxVersion allowed there (ignored, a warning) */
function validateCase(raw: unknown, p: string, ids: Set<string>, e: string[], root = false, old = false): void {
  if (raw === null || typeof raw !== 'object' || Array.isArray(raw)) {
    e.push(`${p}: must be a BistCase / BistSuite / BistSequence`);
    return;
  }
  const c = raw as Json;
  const where = typeof c.name === 'string' ? `${p} "${c.name}"` : p;
  if (!['case', 'suite', 'sequence'].includes(c.type as string)) e.push(`${where}: type must be case | suite | sequence`);
  if (typeof c.name !== 'string' || !c.name.trim()) e.push(`${where}: name is required`);
  if (c.id != null) {
    if (typeof c.id !== 'string' || !/^[A-Za-z0-9._-]+$/.test(c.id)) e.push(`${where}: id may only contain letters, digits, . _ -`);
    if (ids.has(String(c.id))) e.push(`${where}: id "${c.id}" is duplicated`);
    ids.add(String(c.id));
  } else if (root) e.push(`${where}: the root needs an id (same as the file name)`);
  validateCommon(c, where, e);
  if (!old) for (const k of ['minVersion', 'maxVersion']) if (c[k] != null) e.push(`${where}: ${k} was removed (schema 5) – put the app version in the script appIds, a condition in a pre unit`);
  const allowed = ['type', 'id', 'name', 'manual', 'writes', 'locale', 'tags', 'data', 'pre', 'after', ...(root ? ['schema'] : []), c.type === 'case' ? 'steps' : 'units'];
  for (const k of Object.keys(c)) if (!allowed.includes(k) && k !== 'minVersion' && k !== 'maxVersion') e.push(`${where}: unknown field "${k}"`);
  const actions = (k: string, required = false) => {
    const list = c[k];
    if (list == null) {
      if (required && c.manual == null) e.push(`${where}: ${k} needs at least 1 action`);
      return;
    }
    if (!Array.isArray(list)) return void e.push(`${where}: ${k} must be a list of actions`);
    if (required && !list.length && c.manual == null) e.push(`${where}: ${k} needs at least 1 action`);
    list.forEach((s, i) => validateStep(s, `${where} ${k}[${i + 1}]`, false, e));
  };
  actions('pre');
  actions('after');
  if (c.type === 'case') actions('steps', true);
  else if (c.type === 'suite' || c.type === 'sequence') {
    const units = c.units;
    if (!Array.isArray(units) || !units.length) e.push(`${where}: units needs at least 1 item`);
    else units.forEach((x, i) => validateCase(x, `${p}.${i + 1}`.replace('Root.', ''), ids, e, false, old));
  }
}

const SCRIPT_KEYS = ['schema', 'type', 'id', 'name', 'appIds', 'publish', 'publishDate', 'createDate', 'lastModify', 'writes', 'locale', 'tags', 'data', 'settings', 'pre', 'after', 'units'];
const isDate = (v: unknown) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2}(:\d{2}(\.\d+)?)?(Z|[+-]\d{2}:?\d{2})?)?$/.test(v);

function validateSetting(raw: unknown, p: string, seen: Set<string>, e: string[]): void {
  if (raw === null || typeof raw !== 'object' || Array.isArray(raw)) return void e.push(`${p}: must be an object {"id", "label", "type", "default"}`);
  const s = raw as Json;
  for (const k of Object.keys(s)) if (!['id', 'label', 'type', 'default', 'options', 'hint'].includes(k)) e.push(`${p}: unknown field "${k}"`);
  if (typeof s.id !== 'string' || !DATA_KEY.test(s.id)) e.push(`${p}: id may only contain letters, digits, _ and -`);
  else if (seen.has(s.id)) e.push(`${p}: id "${s.id}" is duplicated`);
  else seen.add(s.id);
  if (typeof s.label !== 'string' || !s.label.trim()) e.push(`${p}: label is required`);
  if (s.hint != null && typeof s.hint !== 'string') e.push(`${p}: hint must be text`);
  if (s.type === 'text') { if (typeof s.default !== 'string') e.push(`${p}: default must be text`); }
  else if (s.type === 'bool') { if (typeof s.default !== 'boolean') e.push(`${p}: default must be true | false`); }
  else if (s.type === 'choice') {
    const o = s.options;
    if (!Array.isArray(o) || !o.length || o.some((x) => typeof x !== 'string')) e.push(`${p}: options must be a list of texts`);
    else if (!o.includes(s.default as string)) e.push(`${p}: default must be one of the options`);
  } else e.push(`${p}: type must be text | bool | choice`);
  if (s.type !== 'choice' && s.options != null) e.push(`${p}: options are only for type choice`);
}

function validateScript(c: Json, ids: Set<string>, e: string[]): void {
  const where = typeof c.name === 'string' ? `Script "${c.name}"` : 'Script';
  if (typeof c.name !== 'string' || !c.name.trim()) e.push(`${where}: name is required`);
  if (c.id == null) e.push(`${where}: the script needs an id (same as the file name)`);
  else if (typeof c.id !== 'string' || !/^[A-Za-z0-9._-]+$/.test(c.id)) e.push(`${where}: id may only contain letters, digits, . _ -`);
  else ids.add(c.id);
  for (const k of Object.keys(c)) {
    if (k === 'minVersion' || k === 'maxVersion') e.push(`${where}: ${k} was removed (schema 5) – put the app version in appIds, a condition in a pre unit`);
    else if (!SCRIPT_KEYS.includes(k)) e.push(`${where}: unknown field "${k}"`);
  }
  validateCommon(c, where, e);
  if (c.appIds != null) {
    if (typeof c.appIds !== 'object' || Array.isArray(c.appIds)) e.push(`${where}: appIds must be an object {"android:com.example.app": "1.2.0"}`);
    else for (const [k, v] of Object.entries(c.appIds as Json)) {
      if (!new RegExp(`^(${PLATFORMS.join('|')}):[^\\s:]+$`).test(k)) e.push(`${where}: appIds key "${k}" must be <platform>:<package> – platform ${PLATFORMS.join(' | ')}`);
      if (typeof v !== 'string') e.push(`${where}: appIds "${k}" must be the version name the script is for (text, "" = any)`);
    }
  }
  if (c.publish != null && typeof c.publish !== 'string') e.push(`${where}: publish must be text (who published it)`);
  for (const k of ['publishDate', 'createDate', 'lastModify']) if (c[k] != null && !isDate(c[k])) e.push(`${where}: ${k} must be a date like 2026-12-14 or 2026-12-14T09:30:00`);
  if (c.settings != null) {
    if (!Array.isArray(c.settings)) e.push(`${where}: settings must be a list`);
    else { const seen = new Set<string>(); c.settings.forEach((s, i) => validateSetting(s, `${where} settings[${i + 1}]`, seen, e)); }
  }
  const units = (key: string, num: (i: number) => string, required = false) => {
    const list = c[key];
    if (list == null) return void (required && e.push(`${where}: units needs at least 1 item`));
    if (!Array.isArray(list) || (required && !list.length)) return void e.push(required ? `${where}: units needs at least 1 item` : `${where}: ${key} must be a list of units (BistCase / BistSuite / BistSequence)`);
    list.forEach((u, i) => {
      if (u && typeof u === 'object' && (u as Json).cmd != null) return void e.push(`${where}: ${key}[${i + 1}] is an action – the pre / after of a script are units, e.g. a BistCase with steps`);
      validateCase(u, num(i), ids, e);
    });
  };
  units('pre', (i) => `pre${i + 1}`);
  units('units', (i) => `${i + 1}`, true);
  units('after', (i) => `after${i + 1}`);
}

/** Validates a script file's JSON (new or old format), returns the list of errors. [fileName]: check the root id matches the file name. Not errors: formatWarnings, localeWarnings. */
export function validate(json: Json, fileName?: string): string[] {
  const e: string[] = [];
  const old = json.type === 'suite' || json.type === 'sequence';
  if (old) { if (json.schema !== OLD_SCHEMA && json.schema !== SCHEMA) e.push(`schema must be ${SCHEMA}`); }
  else if (json.type === 'script') { if (json.schema !== SCHEMA) e.push(`schema must be ${SCHEMA}`); }
  else e.push('the root must be a BistScript ("type": "script")');
  if (fileName) {
    const base = fileName.replace(/^.*[\\/]/, '').replace(/\.(dart|m?[jt]s|json|bist)$/, '');
    if (base !== json.id) e.push(`root id "${json.id}" differs from the file name "${base}"`);
  }
  if (old) validateCase(json, 'Root', new Set(), e, true, true);
  else if (json.type === 'script') validateScript(json, new Set(), e);
  else if (json.type === 'case') validateCase(json, 'Root', new Set(), e, false, true);
  return e;
}

/** Warnings that do not stop a script (besides localeWarnings): old format, minVersion / maxVersion ignored, data keys that look secret */
export function formatWarnings(json: Json): string[] {
  const w: string[] = [];
  if (json.type !== 'script') w.push(`old format (root ${json.type === 'sequence' ? 'BistSequence' : 'BistSuite'}, schema ${json.schema}): convert it with \`dart run flutter_bist:migrate <file>\` or open it in BIST Editor and save`);
  const visit = (u: unknown, p: string) => {
    if (!u || typeof u !== 'object') return;
    const c = u as Json;
    const where = [p, typeof c.name === 'string' ? `"${c.name}"` : ''].filter(Boolean).join(' ');
    for (const k of ['minVersion', 'maxVersion']) if (c[k] != null) w.push(`${where}: ${k} ignored (removed) – put the app version in appIds, a condition in a pre unit`);
    if (c.data && typeof c.data === 'object') for (const k of Object.keys(c.data)) if (SECRET_PATTERN.test(k)) w.push(`${where}: data "${k}" looks secret – data is plain text, give passwords / codes with tc()`);
    if (c.type === 'script') {
      if (Array.isArray(c.pre)) c.pre.forEach((x, i) => visit(x, `pre${i + 1}`));
      if (Array.isArray(c.after)) c.after.forEach((x, i) => visit(x, `after${i + 1}`));
    }
    if (Array.isArray(c.units)) c.units.forEach((x, i) => visit(x, p ? `${p}.${i + 1}` : `${i + 1}`));
  };
  visit(json, '');
  return w;
}

/**
 * A script file's JSON in the new format: unchanged when it is one; the old format (root BistSuite / BistSequence, schema 4)
 * as a `"type": "script"` root with the same id and name, minVersion / maxVersion removed. A root with pre / after actions
 * (run around EACH child), manual, or a sequence becomes the one unit of the script (its tests are numbered 1.x – ids stay).
 * Same as `migrateScriptJson` of the Dart model.
 */
export function migrate(json: Json): Json {
  if (json.type === 'script') return { ...json };
  const strip = (v: unknown): unknown => {
    if (Array.isArray(v)) return v.map(strip);
    if (!v || typeof v !== 'object') return v;
    const o = v as Json, isUnit = o.cmd == null, out: Json = {};
    for (const [k, x] of Object.entries(o)) {
      if (isUnit && (k === 'minVersion' || k === 'maxVersion')) continue;
      out[k] = ['units', 'pre', 'after', 'steps'].includes(k) ? strip(x) : x;
    }
    return out;
  };
  const root = strip(json) as Json;
  const wrap = root.type === 'sequence' || (Array.isArray(root.pre) && root.pre.length > 0) || (Array.isArray(root.after) && root.after.length > 0) || root.manual != null;
  const inner: Json = {};
  for (const [k, v] of Object.entries(root)) if (k !== 'schema' && k !== 'id') inner[k] = v;
  const out: Json = { schema: SCHEMA, type: 'script' };
  if (root.id != null) out.id = root.id;
  out.name = root.name;
  if (!wrap) {
    if (root.writes === true) out.writes = true;
    if (root.locale != null) out.locale = root.locale;
    if (Array.isArray(root.tags) && root.tags.length) out.tags = root.tags;
    if (root.data && typeof root.data === 'object' && Object.keys(root.data).length) out.data = root.data;
  }
  out.units = wrap ? [inner] : root.units;
  return out;
}

/** A step that finds a widget by its text only (no `id`); a text of placeholders / digits only (`{{orderNo}}`) is data */
function findsByText(s: Json): boolean {
  const t = s.text;
  return FIELDS[s.cmd as string]?.find === true && s.id == null && typeof t === 'string' && /[^\d\s\p{P}\p{S}]/u.test(t.replace(VALUE_PATTERN, ''));
}

/**
 * Warnings (not errors – the script still runs): steps that find a widget by text only in a suite / case without
 * `locale` – they fail on a device in another language. One line each: `1 "Wrong code" step 2: finds by text but no
 * locale is set – add id or locale`.
 */
export function localeWarnings(json: Json): string[] {
  const w: string[] = [];
  const actions = (list: unknown, where: string, label: string) => {
    if (!Array.isArray(list)) return;
    list.forEach((s, i) => {
      if (s === null || typeof s !== 'object') return;
      const st = s as Json, n = `${label}${i + 1}`;
      if (findsByText(st)) w.push(`${where} step ${n}: finds by text but no locale is set – add id or locale`);
      actions(st.onError, where, `${n}.e`);
      actions(st.steps, where, `${n}.`);
      if (st.condition && typeof st.condition === 'object') actions([st.condition], where, `${n}.c`);
    });
  };
  const visit = (u: Json, p: string, hasLocale: boolean) => {
    const has = hasLocale || typeof u.locale === 'string';
    const where = [p, typeof u.name === 'string' ? `"${u.name}"` : ''].filter(Boolean).join(' ');
    const script = u.type === 'script';
    if (!has && !script) {
      actions(u.pre, where, 'pre');
      actions(u.after, where, 'after');
      actions(u.steps, where, '');
    }
    if (script) {
      if (Array.isArray(u.pre)) u.pre.forEach((x, i) => x && typeof x === 'object' && visit(x as Json, `pre${i + 1}`, has));
      if (Array.isArray(u.after)) u.after.forEach((x, i) => x && typeof x === 'object' && visit(x as Json, `after${i + 1}`, has));
    }
    if (Array.isArray(u.units)) u.units.forEach((x, i) => x && typeof x === 'object' && visit(x as Json, p ? `${p}.${i + 1}` : `${i + 1}`, has));
  };
  visit(json, '', false);
  return w;
}

/**
 * Ids a `runTest` id can become: `login.{{data.account}}` → `login.test`, `login.review` (each value of the
 * `{{data.<key>}}`: options of a choice setting, true / false of a toggle, the default of a text setting, the values of
 * `data.<key>` anywhere in the script). An id without `{{…}}` → itself. `null`: a placeholder whose values are not known
 * (another kind of `{{…}}`, a key with no value anywhere) – not checked.
 */
export function runTestIds(id: string, root: BistUnitNode | BistScriptNode): string[] | null {
  const keys = [...id.matchAll(/\{\{([^{}]+)\}\}/g)].map((m) => m[1]);
  if (!keys.length) return [id];
  let ids = [id];
  for (const key of new Set(keys)) {
    if (!key.startsWith('data.')) return null;
    const values = dataValues(root, key.slice(5));
    if (!values.length) return null;
    ids = ids.flatMap((x) => values.map((v) => x.split(`{{${key}}}`).join(v)));
  }
  return [...new Set(ids)];
}

/** Values `{{data.<path>}}` can take in [root]: from its settings and every `data` in the tree (plain values only) */
function dataValues(root: BistUnitNode | BistScriptNode, path: string): string[] {
  const out = new Set<string>();
  const plain = (v: unknown) => {
    if (typeof v === 'string' || typeof v === 'number' || typeof v === 'boolean') out.add(String(v));
  };
  if (root.type === 'script') {
    for (const s of root.settings ?? []) {
      if (s.id !== path) continue;
      if (s.type === 'choice') (s.options ?? []).forEach(plain);
      else if (s.type === 'bool') ['true', 'false'].forEach(plain);
      else plain(s.default);
    }
  }
  const read = (data: unknown) => {
    if (!data || typeof data !== 'object') return;
    const d = data as Record<string, unknown>;
    if (path in d) return plain(d[path]);
    let cur: unknown = d;
    for (const part of path.split('.')) cur = cur && typeof cur === 'object' ? (cur as Record<string, unknown>)[part] : undefined;
    plain(cur);
  };
  const visit = (n: BistUnitNode | BistScriptNode) => {
    read(n.data);
    if (n.type === 'script') [...(n.pre ?? []), ...(n.after ?? [])].forEach(visit);
    if (n.type !== 'case') n.units.forEach(visit);
  };
  visit(root);
  return [...out];
}

/** Every id and every `runTest` in the tree */
export function collectIds(root: BistUnitNode | BistScriptNode): { ids: string[]; runTests: string[] } {
  const ids: string[] = [], runTests: string[] = [];
  const actions = (list?: unknown[]) => {
    for (const a of (list ?? []) as Json[]) {
      if (a.cmd === 'runTest') runTests.push(a.script as string);
      actions(a.onError as unknown[]);
      actions(a.steps as unknown[]);
    }
  };
  const visit = (c: BistUnitNode | BistScriptNode) => {
    if (c.id) ids.push(c.id);
    if (c.type === 'script') {
      (c.pre ?? []).forEach(visit);
      (c.after ?? []).forEach(visit);
    } else {
      actions(c.pre);
      actions(c.after);
    }
    if (c.type === 'case') actions(c.steps);
    else c.units.forEach(visit);
  };
  visit(root);
  return { ids, runTests };
}

// ==== Building actions ====

function build(cmd: string, args: Record<string, unknown>): BistAction {
  const json: Json = { cmd };
  for (const [k, v] of Object.entries(args)) {
    if (v === undefined || v === null || (v === false && (k === 'shot' || k === 'keep')) || (k === 'onError' && Array.isArray(v) && !v.length)) continue;
    json[k] = v;
  }
  const e: string[] = [];
  validateStep(json, cmd, false, e);
  if (e.length) throw new Error(e.join('\n'));
  return Object.freeze(json) as BistAction;
}

const find = (f: Find = {}) => ({ text: f.text, id: f.id, type: f.type, icon: f.icon, route: f.route, inside: f.inside, match: f.match === 'exact' ? undefined : f.match });
const opt = (o: Opt = {}) => ({ timeout: o.timeout, note: o.note, shot: o.shot, onError: o.onError });
const state = (s: FieldState = {}) => ({ enabled: s.enabled, value: s.value, focused: s.focused, obscured: s.obscured, maxLength: s.maxLength, count: s.count, checked: s.checked, selected: s.selected });

/** Test data provided by the app (`BistProvider.testData`, e.g. test accounts) – keeps passwords out of scripts */
export const tc = (group: string, field: string) => `{{tc:${group}.${field}}}`;

/** Environment info used directly in text (see getEnv) */
export const env = (key: string) => `{{env:${key}}}`;

/** A value of `data` (script → suite → case, the nearest wins; the chosen settings win over all) used in text: `{{data.<key>}}`. No passwords / codes in data: use tc(). */
export const dataValue = (key: string) => `{{data.${key}}}`;

// Tap, input
/** Taps the widget matching all given properties */
export const tap = (f: Find & Opt) => build('tap', { ...find(f), ...opt(f) });
/** Long press (700 ms) */
export const tapLong = (f: Find & Opt) => build('tapLong', { ...find(f), ...opt(f) });
/** Double tap */
export const tapDouble = (f: Find & Opt) => build('tapDouble', { ...find(f), ...opt(f) });
/** Moves the mouse over the widget (web, desktop: tooltips, hover menus) */
export const hover = (f: Find & Opt) => build('hover', { ...find(f), ...opt(f) });
/** Enters text (replaces existing text, '' clears it); no finder = the focused field. Dropdown: the text of the item to pick. */
export const input = (value: string, f: Find & Opt = {}) => build('input', { value, ...find(f), ...opt(f) });
/** Picks a date `dd/MM/yyyy` (or `{{date:+1}}`) */
export const inputDate = (value: string, f: Find & Opt = {}) => build('inputDate', { value, ...find(f), ...opt(f) });
/** Picks a date range */
export const inputDateRange = (start: string, end: string, f: Find & Opt = {}) => build('inputDateRange', { start, end, ...find(f), ...opt(f) });
/** Sample file for the next file / image picker: downloads `url` (https, cached) when reached */
export const pickFile = (url: string, o: { name?: string; note?: string } = {}) => build('pickFile', { url, name: o.name, note: o.note });

// Check
/** Waits until a widget matching all properties is visible (scrolls to find it); only `route` = waits for that screen */
export const expect = (f: Find & FieldState & Opt) => build('expect', { ...find(f), ...state(f), ...opt(f) });
/** Waits until the widget is gone; with field conditions: the field must exist but not match them */
export const notExpect = (f: Find & FieldState & Opt) => build('notExpect', { ...find(f), ...state(f), ...opt(f) });

// Navigate, scroll, wait
/** Goes back / closes the dialog */
export const back = (o: Omit<Opt, 'timeout'> = {}) => build('back', opt(o));
/** Swipe: up = see content below, down = pull to refresh; with a finder, swipes inside the scrollable containing that widget */
export const swipe = (direction: SwipeDirection, f: Find & Omit<Opt, 'timeout'> = {}) => build('swipe', { direction, ...find(f), ...opt(f) });
/** Waits exactly ms milliseconds */
export const wait = (ms: number, o: { note?: string; shot?: boolean } = {}) => build('wait', { ms, ...opt(o) });
/** Runs the item with this id (a sub-script), then continues */
export const runTest = (script: string, o: { note?: string; onError?: BistAction[] } = {}) => build('runTest', { script, ...opt(o) });

// Loops, generated data
/** Repeats steps with {{i}} = from..to (at most 200 iterations) */
export const loop = (from: number, to: number, steps: BistAction[], o: { note?: string; onError?: BistAction[] } = {}) =>
  build('loop', { from, to, steps, ...opt(o) });
/** While the condition (expect / notExpect) holds, runs steps; stops when it doesn't; fails after max iterations (default 20) */
export const loopWhile = (condition: BistAction, steps: BistAction[], o: { max?: number; note?: string; onError?: BistAction[] } = {}) =>
  build('loopWhile', { condition, steps, max: o.max, ...opt(o) });
/** Random integer min..max saved to {{name}}; format may contain `{value}` */
export const randInt = (name: string, min: number, max: number, o: { format?: string; note?: string } = {}) =>
  build('randInt', { name, min, max, format: o.format, note: o.note });
/** Random text of length minLength..maxLength saved to {{name}} */
export const randText = (name: string, minLength: number, maxLength: number, o: { chars?: string; format?: string; note?: string } = {}) =>
  build('randText', { name, minLength, maxLength, chars: o.chars, format: o.format, note: o.note });

// Read values
/** Text of a widget / input → {{name}} */
export const getText = (name: string, f: Find & Omit<Opt, 'shot'>) => build('getText', { name, ...find(f), ...opt(f) });
/** Value from the newest app log whose tag contains `tag`, at `path` (e.g. responseBody.data.userId) → {{name}} */
export const getLog = (name: string, tag: string, o: { path?: string; level?: LogLevel; timeout?: number; note?: string; onError?: BistAction[] } = {}) =>
  build('getLog', { name, tag, path: o.path, level: o.level, ...opt(o) });
/** user.id, user.name, user.role, user.logged, app.id, app.name, app.version, env, server.name, server.url, route, setting:<name>, values provided by the app (`Bist.instance.values`, `BistProvider.env`) → {{name}} */
/**
 * Reads environment info [key] into variable [name]. With `value`: fails (→ `onError`) when the value differs (case-insensitive),
 * e.g. log in only when not already logged in as that user:
 * `getEnv('u', 'user.userName', { value: tc('Admin', 'userName'), onError: [runTest('logout'), ...loginSteps] })`
 */
export const getEnv = (name: string, key: string, o: { value?: string; note?: string; onError?: BistAction[] } = {}) =>
  build('getEnv', { name, key, value: o.value, ...opt(o) });

// Print, notify, ask the tester
/** Writes to the step log and the BIST| log */
export const log = (message: string, o: { note?: string } = {}) => build('log', { message, note: o.note });
/** Short message on screen (3 seconds) */
export const toast = (message: string, o: { note?: string } = {}) => build('toast', { message, note: o.note });
/** Confirmation dialog for the tester: Yes passes, No fails (waits up to 5 minutes) */
export const confirm = (message: string, o: { yes?: string; no?: string; timeout?: number; note?: string; onError?: BistAction[] } = {}) =>
  build('confirm', { message, yes: o.yes, no: o.no, ...opt(o) });
/** Dialog asking the tester for input (OTP…) → {{name}} */
export const ask = (name: string, message: string, o: { initial?: string; hint?: string; timeout?: number; note?: string; onError?: BistAction[] } = {}) =>
  build('ask', { name, message, initial: o.initial, hint: o.hint, ...opt(o) });

// For developers
/** Goes straight to a route */
export const nav = (path: string, o: Opt = {}) => build('nav', { path, ...opt(o) });
/** Switches the server, like picking one in the app's server settings */
export const server = (name: string, o: { timeout?: number; note?: string; onError?: BistAction[] } = {}) => build('server', { name, ...opt(o) });
/** Switches the app's language (`vi`, `en-US`) and waits for the rebuilt screen (`BistProvider.switchLocale`). Not switched back by itself – a suite / case `locale` is. */
export const locale = (code: string, o: { timeout?: number; note?: string; onError?: BistAction[] } = {}) => build('locale', { value: code, ...opt(o) });
/** Turns the app's test toggle `id` on / off (`BistProvider.toggles`, declared by the app's developers). Not turned back by itself. */
export const toggle = (id: string, on: boolean, o: { timeout?: number; note?: string; onError?: BistAction[] } = {}) => build('toggle', { id, on, ...opt(o) });
/** Saves every element on screen (type, label, Key, state – like MCP snapshot) as `snapshot_<phase>_<step>.txt` in the test's result folder, next to its screenshots */
export const snapshot = (o: { note?: string } = {}) => build('snapshot', { note: o.note });
/** Waits for a new app log whose tag contains `tag` – new since the previous step started, or `since`: `'case'` (the test
 *  started), `'run'` (the run started) or a step number of the test (when optional steps sit between the action and the check) */
export const expectLog = (tag: string, o: { level?: LogLevel; since?: 'case' | 'run' | number; timeout?: number; note?: string; onError?: BistAction[] } = {}) =>
  build('expectLog', { tag, level: o.level, since: o.since, ...opt(o) });

// Mock server – removed automatically when the run ends, unless `keep: true` (then until resetApi, across runs)
/** Requests whose URL contains `api` (and match `method`, if given) get a fake response: `status` (default 200), `body` (JSON text or object),
 *  after `delay` ms, for `times` requests, then it removes itself. Use it to test error screens, empty data, slow networks. */
export const mockApi = (api: string, o: { status?: number; body?: string | object; delay?: number; times?: number; method?: HttpMethod; keep?: boolean; note?: string } = {}) =>
  build('mockApi', { api, status: o.status, body: o.body == null || typeof o.body === 'string' ? o.body : JSON.stringify(o.body), delay: o.delay, times: o.times, method: o.method, keep: o.keep, note: o.note });
/** Simulates going offline (`on` defaults to true) or back online (`on: false`): every request fails with "Disconnected".
 *  `keep: true`: stays after the run until `offline({ on: false })` or `resetApi` */
export const offline = (o: { on?: boolean; keep?: boolean; note?: string } = {}) => build('offline', { on: o.on ?? true, keep: o.keep, note: o.note });
/** Removes every active mockApi / offline */
export const resetApi = (o: { note?: string } = {}) => build('resetApi', { note: o.note });
/** Frame timing of the steps in between: `perf('start')`, the steps, then `perf('stop', { maxSlowPercent: 5, maxP90Ms: 16 })`.
 * Works in release builds (Flutter `FrameTiming`); the summary goes to the step log, the `BIST|` line and `{{perf}}` (JSON).
 * Numbers from a debug build or a simulator only compare before / after. */
export const perf = (
  mode: 'start' | 'stop',
  o: { budgetMs?: number; maxSlowPercent?: number; maxP90Ms?: number; note?: string } = {},
) => build('perf', { mode, budgetMs: o.budgetMs, maxSlowPercent: o.maxSlowPercent, maxP90Ms: o.maxP90Ms, note: o.note });

// ==== Script tree ====

function node<T extends BistUnitNode>(type: T['type'], p: UnitProps, body: Record<string, unknown>): T {
  return {
    type,
    ...(p.id != null && { id: p.id }),
    name: p.name,
    ...(p.manual != null && { manual: p.manual }),
    ...(p.writes && { writes: true }),
    ...(p.locale != null && { locale: p.locale }),
    ...(p.tags?.length && { tags: p.tags }),
    ...(p.data && Object.keys(p.data).length && { data: p.data }),
    ...(p.pre?.length && { pre: p.pre }),
    ...(p.after?.length && { after: p.after }),
    ...body,
  } as unknown as T;
}

/** One test: the actions in steps */
export const BistCase = (p: UnitProps & { steps?: BistAction[] }): BistCaseNode => node('case', p, { steps: p.steps ?? [] });

/** Suite: independent children; pre / after run around each child. */
export const BistSuite = (p: UnitProps & { units: BistUnitNode[] }): BistSuiteNode => node('suite', p, { units: p.units });

/** Suite run in order: if a child fails, the remaining children are skipped; pre / after run once */
export const BistSequence = (p: UnitProps & { units: BistUnitNode[] }): BistSuiteNode => node('sequence', p, { units: p.units });

/**
 * Root of a script file: the apps it is for (`appIds`), who published it and when, `data`, run `settings`, `pre` / `after`
 * units run once before / after the whole script, and its `units`. One script file = one BistScript.
 */
export const BistScript = (p: ScriptProps): BistScriptNode =>
  ({
    type: 'script',
    ...(p.id != null && { id: p.id }),
    name: p.name,
    ...(p.appIds && Object.keys(p.appIds).length && { appIds: p.appIds }),
    ...(p.publish != null && { publish: p.publish }),
    ...(p.publishDate != null && { publishDate: p.publishDate }),
    ...(p.createDate != null && { createDate: p.createDate }),
    ...(p.lastModify != null && { lastModify: p.lastModify }),
    ...(p.writes && { writes: true }),
    ...(p.locale != null && { locale: p.locale }),
    ...(p.tags?.length && { tags: p.tags }),
    ...(p.data && Object.keys(p.data).length && { data: p.data }),
    ...(p.settings?.length && { settings: p.settings }),
    ...(p.pre?.length && { pre: p.pre }),
    ...(p.after?.length && { after: p.after }),
    units: p.units,
  }) as BistScriptNode;

/** Run settings of a script (`settings: [...]`): free text, on / off, one of a list */
export const BistSetting = {
  text: (id: string, label: string, value: string, o: { hint?: string } = {}): BistSettingNode => ({ id, label, type: 'text', default: value, ...(o.hint != null && { hint: o.hint }) }),
  toggle: (id: string, label: string, value: boolean, o: { hint?: string } = {}): BistSettingNode => ({ id, label, type: 'bool', default: value, ...(o.hint != null && { hint: o.hint }) }),
  choice: (id: string, label: string, options: string[], value: string, o: { hint?: string } = {}): BistSettingNode => ({ id, label, type: 'choice', default: value, options, ...(o.hint != null && { hint: o.hint }) }),
};

/** Script file JSON (root with schema); an old root BistSuite is converted (`migrate`) */
export const toRootJson = (root: BistScriptNode | BistSuiteNode): Json => migrate({ schema: root.type === 'script' ? SCHEMA : OLD_SCHEMA, ...root } as Json);

/** Prints the script file JSON – at the end of each `<id>.ts` file: `printJson(script)`. Throws on errors instead of printing. */
export function printJson(root: BistScriptNode | BistSuiteNode): void {
  const json = toRootJson(root);
  const e = validate(json as unknown as Json);
  if (e.length) throw new Error(`${root.name}:\n${e.join('\n')}`);
  console.log(JSON.stringify(json, null, 2));
}


// ==== .bist files: test scripts written in a small subset of Dart ====
//
// A `.bist` file is Dart code limited to: calls with positional and named arguments, strings ('…', "…", r'…', '''…'''),
// numbers, true / false / null, lists [ … ], maps { 'key': value }, // and /* */ comments, one-expression helper functions
// `name(a, b) => …;` and `main() => script(…);`. No variables, loops, if, `$x` in strings, classes. A file without
// main() is a library of helpers only (read and checked, nothing to export).
// `parseBist` reads it straight into the script JSON (no eval), every problem with its line and column; `toBist` writes a
// script JSON back as a .bist file. The app only ever receives the JSON.
//
//   login(user, pass) => [
//     input(user, text: 'Username'),
//     input(pass, text: 'Password'),
//     tap('SIGN IN', type: WidgetType.button),
//   ];
//
//   main() => script('Login', id: 'login', units: [
//     test('Sign in', id: 'login.ok', steps: [
//       login('alice', tc('Admin', 'password')),
//       expect(route: '/orders', timeout: 3000),
//     ]),
//   ]);

/** A problem in a .bist text: 1-based line and column, [from] / [to] = offsets of the wrong text */
export interface BistIssue {
  line: number;
  col: number;
  from: number;
  to: number;
  message: string;
}

interface SrcPos {
  line: number;
  col: number;
  off: number;
}
interface Tok {
  t: string;
  v?: unknown;
  pos: SrcPos;
  end: number;
}
class BistSyntaxError extends Error {
  pos: SrcPos;
  end: number;
  constructor(message: string, pos: SrcPos, end: number) {
    super(message);
    this.pos = pos;
    this.end = end;
  }
}

/** Constants written as `WidgetType.button` (a plain string `'button'` works too) */
export const BIST_ENUMS: Record<string, Record<string, string>> = {
  WidgetType,
  TextMatch,
  SwipeDirection,
  LogLevel,
  HttpMethod: { get: 'GET', post: 'POST', put: 'PUT', patch: 'PATCH', delete: 'DELETE' },
  PerfMode: { start: 'start', stop: 'stop' },
};
/** The constant group of each parameter that takes one */
const ENUM_OF: Record<string, string> = { type: 'WidgetType', match: 'TextMatch', direction: 'SwipeDirection', level: 'LogLevel', method: 'HttpMethod', mode: 'PerfMode' };

type ArgType = 'str' | 'int' | 'num' | 'bool' | 'steps' | 'step' | 'units' | 'map' | 'strMap' | 'strList' | 'settings' | 'since' | 'body' | 'any' | 'enum';

/** Type of each step parameter (the keys of FIELDS, FIND_KEYS, FIELD_STATE, OPT) */
const KEY_TYPES: Record<string, ArgType> = {
  text: 'str', id: 'str', type: 'enum', icon: 'str', route: 'str', inside: 'str', match: 'enum',
  timeout: 'int', note: 'str', shot: 'bool', onError: 'steps',
  enabled: 'bool', value: 'str', focused: 'bool', obscured: 'bool', maxLength: 'int', count: 'int', checked: 'bool', selected: 'bool',
  start: 'str', end: 'str', url: 'str', name: 'str', direction: 'enum', ms: 'int', script: 'str',
  from: 'int', to: 'int', steps: 'steps', condition: 'step', max: 'int', min: 'int', minLength: 'int', format: 'str', chars: 'str',
  tag: 'str', path: 'str', level: 'enum', key: 'str', message: 'str', yes: 'str', no: 'str', initial: 'str', hint: 'str',
  on: 'bool', since: 'since', api: 'str', status: 'int', body: 'body', delay: 'int', times: 'int', method: 'enum', keep: 'bool',
  mode: 'enum', budgetMs: 'num', maxSlowPercent: 'num', maxP90Ms: 'num',
};

const UNIT_ARGS: Record<string, ArgType> = { id: 'str', manual: 'str', writes: 'bool', locale: 'str', tags: 'strList', data: 'map', pre: 'steps', after: 'steps' };
const SCRIPT_ARGS: Record<string, ArgType> = {
  id: 'str', appIds: 'strMap', publish: 'str', publishDate: 'str', createDate: 'str', lastModify: 'str', writes: 'bool', locale: 'str',
  tags: 'strList', data: 'map', settings: 'settings', pre: 'units', after: 'units', units: 'units',
};

/** Signature of a function a .bist file can call */
export interface BistSignature {
  /** Positional parameters, in order */
  pos: [string, ArgType][];
  /** A leading `text` may be given without its name: `tap('Save')` */
  text?: boolean;
  named: Record<string, ArgType>;
  /** What the call makes */
  kind: 'step' | 'unit' | 'script' | 'setting' | 'value';
  /** Order of the keys in the JSON it makes */
  order: string[];
}

function commandSig(cmd: string): BistSignature {
  const f = FIELDS[cmd];
  const named: Record<string, ArgType> = {};
  for (const k of [...f.main, ...(f.find ? FIND_KEYS : []), ...f.extra, ...OPT]) named[k] = KEY_TYPES[k] ?? 'any';
  return {
    pos: f.main.map((k) => [k, KEY_TYPES[k] ?? 'any'] as [string, ArgType]),
    text: f.find && !f.main.length,
    named,
    kind: 'step',
    order: [...f.main, ...(f.find ? FIND_KEYS : []), ...f.extra, ...OPT],
  };
}

/** Every function of a .bist file: the BIST commands (same names as `cmd`), test / suite / sequence / script, settings, placeholders */
export const BIST_SIGNATURES: Record<string, BistSignature> = (() => {
  const s: Record<string, BistSignature> = {};
  for (const c of COMMANDS) s[c] = commandSig(c);
  const unitOrder = ['type', 'id', 'name', 'manual', 'writes', 'locale', 'tags', 'data', 'pre', 'after'];
  s.test = { pos: [['name', 'str']], named: { ...UNIT_ARGS, steps: 'steps' }, kind: 'unit', order: [...unitOrder, 'steps'] };
  s.suite = { pos: [['name', 'str']], named: { ...UNIT_ARGS, units: 'units' }, kind: 'unit', order: [...unitOrder, 'units'] };
  s.sequence = { ...s.suite };
  s.script = { pos: [['name', 'str']], named: SCRIPT_ARGS, kind: 'script', order: SCRIPT_KEYS };
  const setting = (pos: [string, ArgType][]): BistSignature => ({ pos: [['id', 'str'], ['label', 'str'], ...pos], named: { hint: 'str' }, kind: 'setting', order: ['id', 'label', 'type', 'default', 'options', 'hint'] });
  s['BistSetting.text'] = setting([['default', 'str']]);
  s['BistSetting.toggle'] = setting([['default', 'bool']]);
  s['BistSetting.choice'] = setting([['options', 'strList'], ['default', 'str']]);
  for (const v of ['tc', 'env', 'dataValue']) s[v] = { pos: v === 'tc' ? [['group', 'str'], ['field', 'str']] : [['key', 'str']], named: {}, kind: 'value', order: [] };
  return s;
})();

const DART_WORDS = new Set(('abstract as assert async await base break case catch class const continue covariant default deferred do dynamic else enum export extends ' +
  'extension external factory false final finally for Function get hide if implements import in interface is late library mixin new null of on operator part ' +
  'required rethrow return sealed set show static super switch sync this throw true try type typedef var void when while with yield main').split(' '));

// ---- Lexer ----

function lexBist(src: string): Tok[] {
  const toks: Tok[] = [];
  let i = 0, line = 1, col = 1;
  const here = (): SrcPos => ({ line, col, off: i });
  const adv = (n: number) => {
    for (let k = 0; k < n && i < src.length; k++) {
      if (src[i] === '\n') { line++; col = 1; } else col++;
      i++;
    }
  };
  const fail = (msg: string, pos: SrcPos, end: number) => { throw new BistSyntaxError(msg, pos, end); };
  while (i < src.length) {
    const c = src[i], pos = here();
    if (c === ' ' || c === '\t' || c === '\n' || c === '\r' || c === '﻿') { adv(1); continue; }
    if (src.startsWith('//', i)) { while (i < src.length && src[i] !== '\n') adv(1); continue; }
    if (src.startsWith('/*', i)) {
      const j = src.indexOf('*/', i + 2);
      if (j < 0) fail('Comment /* is not closed', pos, src.length);
      adv(j + 2 - i);
      continue;
    }
    const raw = (c === 'r' || c === 'R') && (src[i + 1] === "'" || src[i + 1] === '"');
    if (c === "'" || c === '"' || raw) {
      const q0 = raw ? i + 1 : i, q = src[q0];
      const triple = src.startsWith(q.repeat(3), q0);
      const close = triple ? q.repeat(3) : q;
      let j = q0 + close.length, out = '';
      for (;;) {
        if (j >= src.length || (!triple && src[j] === '\n')) fail('String is not closed', pos, j);
        if (src.startsWith(close, j)) { j += close.length; break; }
        const ch = src[j];
        if (!raw && ch === '\\') {
          const e = src[j + 1];
          const simple: Record<string, string> = { n: '\n', r: '\r', t: '\t', b: '\b', f: '\f', v: '\v' };
          if (e in simple) { out += simple[e]; j += 2; continue; }
          if (e === 'x' && /^[0-9a-fA-F]{2}$/.test(src.substr(j + 2, 2))) { out += String.fromCharCode(parseInt(src.substr(j + 2, 2), 16)); j += 4; continue; }
          if (e === 'u') {
            const m = /^\{([0-9a-fA-F]{1,6})\}|^([0-9a-fA-F]{4})/.exec(src.slice(j + 2));
            if (!m) fail('Bad \\u escape', pos, j + 2);
            out += String.fromCodePoint(parseInt(m![1] ?? m![2], 16));
            j += 2 + m![0].length;
            continue;
          }
          if (e === '\n' || e === undefined) fail('String is not closed', pos, j);
          out += e;
          j += 2;
          continue;
        }
        if (!raw && ch === '$') {
          const at = { line, col: col + (j - i), off: j };
          fail('`$` in a string is not supported (no variables) – write \\$ for the character, or use r\'…\'', at, j + 1);
        }
        out += ch;
        j++;
      }
      // Triple-quoted strings drop a newline right after the opening quotes (as Dart does)
      if (triple && out.startsWith('\n')) out = out.slice(1);
      else if (triple && out.startsWith('\r\n')) out = out.slice(2);
      toks.push({ t: 'str', v: out, pos, end: j });
      adv(j - i);
      continue;
    }
    let m: RegExpExecArray | null;
    if ((m = /^(0[xX][0-9a-fA-F]+|\d+(\.\d+)?([eE][+-]?\d+)?)/.exec(src.slice(i, i + 40)))) {
      toks.push({ t: 'num', v: Number(m[0]), pos, end: i + m[0].length });
      adv(m[0].length);
      continue;
    }
    if ((m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(src.slice(i, i + 200)))) {
      toks.push({ t: 'id', v: m[0], pos, end: i + m[0].length });
      adv(m[0].length);
      continue;
    }
    if (src.startsWith('=>', i)) { toks.push({ t: '=>', pos, end: i + 2 }); adv(2); continue; }
    if ('()[]{},:;.-<>?'.includes(c)) { toks.push({ t: c, pos, end: i + 1 }); adv(1); continue; }
    if (c === '$') fail('`$` is not supported (no variables)', pos, i + 1);
    if (c === '=' || c === '+' || c === '*' || c === '!' || c === '&' || c === '|') fail(`"${c}" is not supported – a .bist file has no variables, operators or conditions`, pos, i + 1);
    fail(`Unexpected character "${c}"`, pos, i + 1);
  }
  toks.push({ t: 'eof', pos: here(), end: i });
  return toks;
}

// ---- Parser ----

interface Ast {
  k: 'lit' | 'list' | 'map' | 'ref' | 'member' | 'call';
  pos: SrcPos;
  end: number;
  v?: unknown;
  items?: Ast[];
  entries?: { key: Ast; value: Ast }[];
  name?: string;
  args?: Ast[];
  named?: { name: string; pos: SrcPos; end: number; value: Ast }[];
}
/** A helper function of a .bist file: `login(user, pass) => [ … ];` */
export interface BistHelper {
  name: string;
  params: string[];
  body: Ast;
  pos: SrcPos;
  end: number;
}

class BistParser {
  p = 0;
  constructor(public toks: Tok[]) {}
  peek(n = 0) { return this.toks[Math.min(this.p + n, this.toks.length - 1)]; }
  next() { return this.toks[Math.min(this.p++, this.toks.length - 1)]; }
  fail(msg: string, t: Tok = this.peek()): never { throw new BistSyntaxError(msg, t.pos, Math.max(t.end, t.pos.off + 1)); }
  want(t: string, what = `"${t}"`): Tok {
    const k = this.peek();
    if (k.t !== t) this.fail(`Expected ${what}${k.t === 'eof' ? ' before the end of the file' : `, found ${k.v ?? `"${k.t}"`}`}`, k);
    return this.next();
  }
  /** Skips a type annotation: `List<Object>`, `String?` */
  skipType() {
    this.next();
    if (this.peek().t === '<') {
      let d = 0;
      do {
        const t = this.next();
        if (t.t === '<') d++;
        else if (t.t === '>') d--;
        else if (t.t === 'eof') this.fail('Type is not closed with ">"', t);
      } while (d > 0);
    }
    if (this.peek().t === '?') this.next();
  }
  expr(): Ast {
    const k = this.next();
    if (k.t === 'str') {
      // Adjacent strings are joined, as in Dart: 'a' 'b'
      let v = k.v as string, end = k.end;
      while (this.peek().t === 'str') { const s = this.next(); v += s.v as string; end = s.end; }
      return { k: 'lit', v, pos: k.pos, end };
    }
    if (k.t === 'num') return { k: 'lit', v: k.v, pos: k.pos, end: k.end };
    if (k.t === '-' && this.peek().t === 'num') { const n = this.next(); return { k: 'lit', v: -(n.v as number), pos: k.pos, end: n.end }; }
    if (k.t === '[') {
      const items: Ast[] = [];
      while (this.peek().t !== ']') {
        if (this.peek().t === '.' && this.peek(1).t === '.') this.fail('Spread (...) is not needed: a list inside a list of steps is flattened');
        items.push(this.expr());
        if (this.peek().t !== ']') this.want(',', '"," or "]"');
      }
      return { k: 'list', items, pos: k.pos, end: this.next().end };
    }
    if (k.t === '{') {
      const entries: { key: Ast; value: Ast }[] = [];
      while (this.peek().t !== '}') {
        const key = this.expr();
        this.want(':', '":" after the map key');
        entries.push({ key, value: this.expr() });
        if (this.peek().t !== '}') this.want(',', '"," or "}"');
      }
      return { k: 'map', entries, pos: k.pos, end: this.next().end };
    }
    if (k.t === 'id') {
      const name = k.v as string;
      if (name === 'true' || name === 'false') return { k: 'lit', v: name === 'true', pos: k.pos, end: k.end };
      if (name === 'null') return { k: 'lit', v: null, pos: k.pos, end: k.end };
      if (name === 'const' && ['[', '{'].includes(this.peek().t)) return this.expr();
      let full = name, end = k.end;
      if (this.peek().t === '.' && this.peek(1).t === 'id') {
        this.next();
        const m = this.next();
        full = `${name}.${m.v}`;
        end = m.end;
        if (this.peek().t !== '(') return { k: 'member', name: full, pos: k.pos, end };
      }
      if (this.peek().t !== '(') {
        if (DART_WORDS.has(name) && !['type'].includes(name)) this.fail(`"${name}" is not supported in a .bist file (only calls, strings, numbers, lists, maps)`, k);
        return { k: 'ref', name, pos: k.pos, end };
      }
      this.next();
      const args: Ast[] = [], named: { name: string; pos: SrcPos; end: number; value: Ast }[] = [];
      while (this.peek().t !== ')') {
        if (this.peek().t === 'id' && this.peek(1).t === ':') {
          const n = this.next();
          this.next();
          if (named.some((x) => x.name === n.v)) this.fail(`Parameter "${n.v}" is given twice`, n);
          named.push({ name: n.v as string, pos: n.pos, end: n.end, value: this.expr() });
        } else {
          if (named.length) this.fail('Positional arguments must come before named ones (name: value)');
          args.push(this.expr());
        }
        if (this.peek().t !== ')') this.want(',', '"," or ")"');
      }
      return { k: 'call', name: full, args, named, pos: k.pos, end: this.next().end };
    }
    if (k.t === 'eof') this.fail('Unexpected end of the file', k);
    this.fail(`Unexpected ${k.v != null ? `"${k.v}"` : `"${k.t}"`}`, k);
  }
  /** The file: helper functions and `main() => script(…);` (root = the body of main; null = a library of helpers) */
  program(): { helpers: Map<string, BistHelper>; root: Ast | null } {
    const helpers = new Map<string, BistHelper>();
    let root: Ast | null = null;
    while (this.peek().t !== 'eof') {
      const t = this.peek();
      if (t.t === 'id' && (t.v === 'import' || t.v === 'library' || t.v === 'part')) {
        while (this.peek().t !== ';' && this.peek().t !== 'eof') this.next();
        this.want(';');
        continue;
      }
      // Optional return type: `List<Object> login(…)`, `void main()`
      if (t.t === 'id' && (this.peek(1).t === 'id' || this.peek(1).t === '<' || this.peek(1).t === '?')) this.skipType();
      const name = this.want('id', 'a function like main() => script(…);');
      if (BIST_SIGNATURES[name.v as string]) this.fail(`"${name.v}" is a BIST command – give the helper another name`, name);
      this.want('(', '"(" – only functions are allowed at the top level: name(a, b) => …;');
      const params: string[] = [];
      while (this.peek().t !== ')') {
        if (this.peek().t === 'id' && (this.peek(1).t === 'id' || this.peek(1).t === '<' || this.peek(1).t === '?')) this.skipType();
        const pn = this.want('id', 'a parameter name');
        if (params.includes(pn.v as string)) this.fail(`Parameter "${pn.v}" is declared twice`, pn);
        params.push(pn.v as string);
        if (this.peek().t !== ')') this.want(',', '"," or ")"');
      }
      this.next();
      if (this.peek().t === '{') this.fail('Use `=> …;` – function bodies { } are not supported');
      this.want('=>', '"=>"');
      const body = this.expr();
      const end = this.want(';', '";" at the end of the function').end;
      const h: BistHelper = { name: name.v as string, params, body, pos: name.pos, end };
      if (h.name === 'main') {
        if (root) this.fail('main() is declared twice', name);
        if (params.length) this.fail('main() takes no parameters', name);
        root = body;
      } else {
        if (helpers.has(h.name)) this.fail(`Function ${h.name} is declared twice`, name);
        helpers.set(h.name, h);
      }
    }
    return { helpers, root };
  }
  /** Exactly one expression (the code of one item in BIST Editor), an optional "," or ";" after it */
  single(): Ast {
    if (this.peek().t === 'eof') this.fail('Write one test(…), suite(…) or sequence(…)');
    const a = this.expr();
    if (this.peek().t === ',' || this.peek().t === ';') this.next();
    if (this.peek().t !== 'eof') this.fail('Only one item here – the code of one test(…), suite(…) or sequence(…)');
    return a;
  }
  /** `pre: [ … ], steps: [ … ]` – the code of one item in BIST Editor */
  sections(): { name: string; pos: SrcPos; end: number; value: Ast }[] {
    const out: { name: string; pos: SrcPos; end: number; value: Ast }[] = [];
    while (this.peek().t !== 'eof') {
      const n = this.want('id', 'a section like steps: [ … ]');
      this.want(':', '":"');
      if (out.some((x) => x.name === n.v)) this.fail(`"${n.v}" is given twice`, n);
      out.push({ name: n.v as string, pos: n.pos, end: n.end, value: this.expr() });
      if (this.peek().t !== 'eof') this.want(',', '","');
    }
    return out;
  }
}

// ---- Evaluation: AST → script JSON ----

const kindOf = new WeakMap<object, string>();
const posOf = new WeakMap<object, { pos: SrcPos; end: number }>();
/** The call that made a unit / script (its named arguments: the source of pre, units… for writing a node again) */
const astOf = new WeakMap<object, Ast>();
/** Units / steps made inside a helper: the helper call in the script that made them */
const viaOf = new WeakMap<object, { name: string; pos: SrcPos; end: number }>();
/** Stands for a helper parameter while matching a helper against steps (never in real text: control characters + a tag) */
const MARK = '\u0001\u0002bist-param-';
const isMarker = (v: unknown) => typeof v === 'string' && v.startsWith(MARK) && /^\d+$/.test(v.slice(MARK.length));
const flatDeep = (v: unknown[]): unknown[] => v.flatMap((x) => (Array.isArray(x) ? flatDeep(x) : [x]));
const issueAt = (message: string, pos: SrcPos, end: number): BistIssue => ({ line: pos.line, col: pos.col, from: pos.off, to: Math.max(end, pos.off + 1), message });
const enumHint = (g: string) => Object.keys(BIST_ENUMS[g]).map((v) => `${g}.${v}`).join(' | ');

/** Closest name (for "did you mean") */
function closest(word: string, names: string[]): string | null {
  const d = (a: string, b: string) => {
    const m = Array.from({ length: a.length + 1 }, (_, i) => [i, ...Array(b.length).fill(0)]);
    for (let j = 1; j <= b.length; j++) m[0][j] = j;
    for (let i = 1; i <= a.length; i++) for (let j = 1; j <= b.length; j++) m[i][j] = Math.min(m[i - 1][j] + 1, m[i][j - 1] + 1, m[i - 1][j - 1] + (a[i - 1].toLowerCase() === b[j - 1].toLowerCase() ? 0 : 1));
    return m[a.length][b.length];
  };
  let best: string | null = null, bd = Math.max(2, Math.floor(word.length / 3)) + 1;
  for (const n of names) { const x = d(word, n); if (x < bd) { bd = x; best = n; } }
  return best;
}

class BistEval {
  issues: BistIssue[] = [];
  via: { name: string; pos: SrcPos; end: number } | null = null;
  constructor(public helpers: Map<string, BistHelper>, public lenient = false) {}
  bad(message: string, n: { pos: SrcPos; end: number }) { if (!this.lenient) this.issues.push(issueAt(message, n.pos, n.end)); }
  ev(n: Ast, env: Record<string, unknown>, depth: number): unknown {
    if (n.k === 'lit') return n.v;
    if (n.k === 'list') return n.items!.map((x) => this.ev(x, env, depth));
    if (n.k === 'map') {
      const o: Json = {};
      for (const { key, value } of n.entries!) {
        const k = this.ev(key, env, depth);
        if (typeof k !== 'string') { this.bad('Map keys must be strings', key); continue; }
        o[k] = this.ev(value, env, depth);
      }
      kindOf.set(o, 'map');
      return o;
    }
    if (n.k === 'ref') {
      if (n.name! in env) return env[n.name!];
      if (BIST_ENUMS[n.name!]) return void this.bad(`Write a value: ${enumHint(n.name!)}`, n);
      const enumOwner = Object.keys(BIST_ENUMS).find((g) => n.name! in BIST_ENUMS[g]);
      this.bad(`Unknown name "${n.name}"${enumOwner ? ` – did you mean ${enumOwner}.${n.name}?` : Object.keys(env).length ? ` (parameters: ${Object.keys(env).join(', ')})` : ''}`, n);
      return undefined;
    }
    if (n.k === 'member') {
      const [g, v] = n.name!.split('.');
      if (BIST_ENUMS[g] && v in BIST_ENUMS[g]) return BIST_ENUMS[g][v];
      this.bad(BIST_ENUMS[g] ? `${g} has no value "${v}" – ${enumHint(g)}` : `Unknown name "${n.name}"`, n);
      return undefined;
    }
    return this.call(n, env, depth);
  }
  call(n: Ast, env: Record<string, unknown>, depth: number): unknown {
    const name = n.name!;
    if (depth > 40) { this.bad('Helper functions call each other too deeply (a loop?)', n); return undefined; }
    const user = this.helpers.get(name);
    if (user) {
      if (n.named!.length) this.bad(`${name}(…) takes no named arguments`, n.named![0]);
      if (n.args!.length !== user.params.length) this.bad(`${name} takes ${user.params.length} argument(s) (${user.params.join(', ')}), not ${n.args!.length}`, n);
      const e: Record<string, unknown> = {};
      user.params.forEach((p, i) => (e[p] = n.args![i] ? this.ev(n.args![i], env, depth) : undefined));
      const outer = this.via === null;
      if (outer) this.via = { name, pos: n.pos, end: n.end };
      try { return this.ev(user.body, e, depth + 1); }
      finally { if (outer) this.via = null; }
    }
    const sig = BIST_SIGNATURES[name];
    if (!sig) {
      const near = closest(name, [...Object.keys(BIST_SIGNATURES), ...this.helpers.keys()]);
      this.bad(`Unknown command "${name}"${near ? ` – did you mean ${near}?` : ''}`, { pos: n.pos, end: n.pos.off + name.length });
      for (const a of n.args!) this.ev(a, env, depth);
      for (const a of n.named!) this.ev(a.value, env, depth);
      return undefined;
    }
    const before = this.issues.length;
    const slots = [...sig.pos, ...(sig.text ? [['text', 'str'] as [string, ArgType]] : [])];
    const vals: Record<string, unknown> = {};
    n.args!.forEach((a, i) => {
      const v = this.ev(a, env, depth);
      if (i >= slots.length) return this.bad(`${name} takes ${slots.length} positional argument(s)${slots.length ? ` (${slots.map((s) => s[0]).join(', ')})` : ''} – give the others by name, e.g. ${Object.keys(sig.named)[0] ?? 'id'}: …`, a);
      vals[slots[i][0]] = this.conv(slots[i][1], v, a, name, slots[i][0]);
    });
    for (const x of n.named!) {
      const ty = sig.named[x.name];
      const v = this.ev(x.value, env, depth);
      if (!ty) {
        const near = closest(x.name, Object.keys(sig.named));
        this.bad(`${name} has no parameter "${x.name}"${near ? ` – did you mean ${near}?` : ''} (has: ${Object.keys(sig.named).join(', ') || 'none'})`, x);
        continue;
      }
      if (x.name in vals) { this.bad(`${x.name} is already given`, x); continue; }
      vals[x.name] = this.conv(ty, v, x.value, name, x.name);
    }
    for (const [k] of sig.pos) if (!(k in vals)) this.bad(`${name} needs ${k} – ${name}(${sig.pos.map((s) => s[0]).join(', ')}${Object.keys(sig.named).length ? ', …' : ''})`, n);
    return this.make(name, sig, vals, n, before);
  }
  /** Checks a value against the parameter type; returns undefined (and reports) when wrong */
  conv(ty: ArgType, v: unknown, at: Ast, fn: string, key: string): unknown {
    if (v === undefined || v === null) return undefined;
    if (this.lenient && (isMarker(v) || (Array.isArray(v) && flatDeep(v).some(isMarker)))) return v;
    const wrong = (what: string) => void this.bad(`${fn}: ${key} must be ${what}`, at);
    switch (ty) {
      case 'str': return typeof v === 'string' ? v : wrong('a string');
      case 'int': return typeof v === 'number' && Number.isInteger(v) ? v : wrong('a whole number');
      case 'num': return typeof v === 'number' ? v : wrong('a number');
      case 'bool': return typeof v === 'boolean' ? v : wrong('true or false');
      case 'since': return v === 'case' || v === 'run' || (typeof v === 'number' && Number.isInteger(v)) ? v : wrong("'case', 'run' or a step number");
      case 'body': return typeof v === 'string' || (typeof v === 'object' && !kindOf.has(v as object)) || kindOf.get(v as object) === 'map' || Array.isArray(v) ? v : wrong('JSON text, a map or a list');
      case 'any': return v;
      case 'enum': {
        const g = ENUM_OF[key], vals = Object.values(BIST_ENUMS[g]);
        return typeof v === 'string' && vals.includes(v) ? v : wrong(enumHint(g));
      }
      case 'map': return v && typeof v === 'object' && !Array.isArray(v) && kindOf.get(v as object) === 'map' ? v : wrong("a map like {'key': 'value'}");
      case 'strMap': return v && typeof v === 'object' && !Array.isArray(v) && kindOf.get(v as object) === 'map' && Object.values(v).every((x) => typeof x === 'string') ? v : wrong("a map of strings like {'android:com.example.app': '1.0.0'}");
      case 'strList': return Array.isArray(v) && v.every((x) => typeof x === 'string') ? v : wrong("a list of strings like ['a', 'b']");
      case 'step': return v && typeof v === 'object' && kindOf.get(v as object) === 'step' ? v : wrong('a command like expect(…)');
      case 'steps':
      case 'units':
      case 'settings': {
        if (!Array.isArray(v)) return wrong(`a list [ … ] of ${ty === 'steps' ? 'commands' : ty === 'units' ? 'test(…) / suite(…) / sequence(…)' : 'BistSetting.…(…)'}`);
        const want = ty === 'steps' ? 'step' : ty === 'units' ? 'unit' : 'setting';
        const out: unknown[] = [];
        for (const x of flatDeep(v)) {
          if (x === undefined) continue;
          if (this.lenient && isMarker(x)) { out.push(x); continue; }
          if (!x || typeof x !== 'object' || kindOf.get(x as object) !== want) {
            this.bad(`${fn}: ${key} must only contain ${want === 'step' ? 'commands' : want === 'unit' ? 'test(…), suite(…), sequence(…)' : 'BistSetting.text / toggle / choice(…)'}${kindOf.get(x as object) === 'unit' ? ' – a test is not a step' : kindOf.get(x as object) === 'step' ? ` – ${(x as Json).cmd}(…) is a step, put it in steps: […]` : ''}`, posOf.get(x as object) ?? at);
            continue;
          }
          out.push(x);
        }
        return out;
      }
    }
    return v;
  }
  make(name: string, sig: BistSignature, vals: Record<string, unknown>, n: Ast, before = this.issues.length): unknown {
    if (sig.kind === 'value') {
      const s = (k: string) => (typeof vals[k] === 'string' ? vals[k] : '');
      return name === 'tc' ? tc(s('group'), s('field')) : name === 'env' ? env(s('key')) : dataValue(s('key'));
    }
    const o: Json = {};
    if (sig.kind === 'step') o.cmd = name;
    else if (sig.kind === 'unit') o.type = name === 'test' ? 'case' : name;
    else if (sig.kind === 'script') { o.schema = SCHEMA; o.type = 'script'; }
    else if (sig.kind === 'setting') vals.type = { 'BistSetting.text': 'text', 'BistSetting.toggle': 'bool', 'BistSetting.choice': 'choice' }[name];
    for (const k of sig.order) if (vals[k] !== undefined && vals[k] !== null && !(k in o)) o[k] = vals[k];
    if (name === 'test' && o.steps === undefined) o.steps = [];
    if ((name === 'suite' || name === 'sequence') && o.units === undefined) this.bad(`${name} needs units: [ … ]`, n);
    if (name === 'script' && o.units === undefined) this.bad('script needs units: [ … ]', n);
    kindOf.set(o, sig.kind);
    posOf.set(o, { pos: n.pos, end: n.end });
    if (sig.kind === 'unit' || sig.kind === 'script') astOf.set(o, n);
    if (this.via) viaOf.set(o, this.via);
    if (sig.kind === 'step' && !this.lenient && this.issues.length === before) this.checkStep(o, n);
    return o;
  }
  /** Rules of validateStep on this step only (its nested steps were checked when they were made) */
  checkStep(o: Json, n: Ast) {
    const cmd = o.cmd as string;
    const shallow: Json = { ...o };
    if (Array.isArray(o.onError)) {
      shallow.onError = [];
      for (const s of o.onError as Json[]) if (Array.isArray(s.onError) && s.onError.length) this.bad('Commands inside onError cannot have their own onError (one level only)', posOf.get(s) ?? n);
    }
    if (Array.isArray(o.steps) && o.steps.length) shallow.steps = [{ cmd: 'back' }];
    if (o.condition && typeof o.condition === 'object') {
      const c = o.condition as Json;
      shallow.condition = c.cmd === 'expect' || c.cmd === 'notExpect' ? { cmd: c.cmd, text: 'x' } : { cmd: c.cmd };
    }
    const e: string[] = [];
    validateStep(shallow, cmd, false, e);
    for (const m of e.filter((x) => !/ is missing "/.test(x))) this.bad(m.replace(new RegExp(`^${cmd}: (${cmd} )?`), `${cmd}: `), n);
  }
}

/** Result of parseBist */
export interface BistParsed {
  /** The script JSON (as the app reads it), null when the file can't be read */
  json: Json | null;
  /** Problems with line:column (empty = the file is fine; the JSON is then also checked by validate) */
  issues: BistIssue[];
  /** Helper functions of the file (toBist reuses them when writing the file back) */
  helpers: BistHelper[];
  /** No main(): a library of helper functions only – read and checked, but there is no script JSON to export */
  library?: boolean;
}

/** What to say about a file without main() */
export const BIST_LIBRARY_NOTE = 'No main() – a library of helper functions, nothing to export (write main() => script(…); to make a script)';

function syntaxIssue(e: unknown): BistIssue {
  if (e instanceof BistSyntaxError) return issueAt(e.message, e.pos, e.end);
  throw e;
}

/** Reads a .bist file (Dart subset) into the script JSON – no code is run. */
export function parseBist(src: string): BistParsed {
  let prog: ReturnType<BistParser['program']>;
  try {
    prog = new BistParser(lexBist(src)).program();
  } catch (e) {
    return { json: null, issues: [syntaxIssue(e)], helpers: [] };
  }
  const helpers = [...prog.helpers.values()];
  // No main(): a library of helpers (for import later) – checked, nothing to export
  if (!prog.root) return { json: null, issues: [], helpers, library: true };
  const ev = new BistEval(prog.helpers);
  const out = ev.ev(prog.root, {}, 0);
  if (!out || typeof out !== 'object' || kindOf.get(out as object) !== 'script') {
    if (out !== undefined || !ev.issues.length) ev.bad('main() must return script(…)', prog.root);
    return { json: null, issues: ev.issues, helpers };
  }
  return { json: out as Json, issues: ev.issues, helpers };
}

/** Reads the code of one test(…) / suite(…) / sequence(…) (BIST Editor: the code of the selected item) with the file's [helpers] */
export function parseBistUnit(src: string, helpers: BistHelper[] = []): { json: Json | null; issues: BistIssue[] } {
  let a: Ast;
  try {
    a = new BistParser(lexBist(src)).single();
  } catch (e) {
    return { json: null, issues: [syntaxIssue(e)] };
  }
  const ev = new BistEval(new Map(helpers.map((h) => [h.name, h])));
  const out = ev.ev(a, {}, 0);
  if (!out || typeof out !== 'object' || Array.isArray(out) || kindOf.get(out as object) !== 'unit') {
    if (out !== undefined || !ev.issues.length) ev.bad('Here the code must be one test(…), suite(…) or sequence(…)', a);
    return { json: null, issues: ev.issues };
  }
  return { json: ev.issues.length ? null : (out as Json), issues: ev.issues };
}

const lineIndent = (src: string, off: number) => { const s = src.lastIndexOf('\n', off - 1) + 1; return /^[ \t]*/.exec(src.slice(s, off))![0]; };

/** Where a unit of a .bist text is: [path] = [list key, index] pairs from the script (e.g. [['units', 0], ['units', 1]]) */
export interface BistUnitPlace {
  /** Offsets of its call test(…) / suite(…) / sequence(…) in the text */
  from: number;
  to: number;
  /** Indentation of the line the call starts on */
  ind: string;
  /** Made by a helper: the helper call in the script (edit the helper, not this item) */
  via: { name: string; from: number; to: number; ind: string } | null;
}
let placeCache: { src: string; json: Json | null } = { src: '', json: null };
export function bistUnitAt(src: string, path: [string, number][]): BistUnitPlace | null {
  if (placeCache.src !== src || !placeCache.json) { const r = parseBist(src); placeCache = { src, json: r.issues.length ? null : r.json }; }
  let o: unknown = placeCache.json;
  for (const [k, i] of path) o = o && Array.isArray((o as Json)[k]) ? ((o as Json)[k] as unknown[])[i] : undefined;
  if (!o || typeof o !== 'object') return null;
  const p = posOf.get(o as object), v = viaOf.get(o as object);
  if (!p) return null;
  return { from: p.pos.off, to: p.end, ind: lineIndent(src, p.pos.off), via: v ? { name: v.name, from: v.pos.off, to: v.end, ind: lineIndent(src, v.pos.off) } : null };
}

/**
 * The .bist text [src] changed to hold [json]: only the items whose own fields changed are written again (their lists of
 * steps / units that did not change keep their text, comments and helper calls); the rest of the file stays as it is.
 * null when that is not possible (the file has errors, an item made by a helper changed…) – then write the file with toBist.
 */
export function patchBist(src: string, json: Json, options: { helpers?: BistHelper[] } = {}): string | null {
  const r = parseBist(src);
  if (!r.json || r.issues.length) return null;
  const neu = migrate(json);
  if (jsonEquals(r.json, neu)) return src;
  const w = new BistWriter(helperTemplates(options.helpers ?? r.helpers));
  const edits: { from: number; to: number; text: string }[] = [];
  const kids = (o: Json, script: boolean) => (script ? ['pre', 'units', 'after'] : o.type === 'case' ? [] : ['units']);
  const head = (o: Json, keys: string[]) => { const h: Json = {}; for (const [k, v] of Object.entries(o)) if (!keys.includes(k)) h[k] = v; return h; };
  const diff = (old: Json, now: Json, script: boolean): boolean => {
    if (jsonEquals(old, now)) return true;
    const keys = kids(old, script);
    const same = old.type === now.type && jsonEquals(head(old, keys), head(now, keys)) && keys.every((k) => ((old[k] as Json[]) ?? []).length === ((now[k] as Json[]) ?? []).length);
    if (same) {
      return keys.every((k) => ((old[k] as Json[]) ?? []).every((x, i) => diff(x, (now[k] as Json[])[i], false)));
    }
    const e = rewrite(old, now, script);
    if (!e) return false;
    edits.push(e);
    return true;
  };
  const rewrite = (old: Json, now: Json, script: boolean): { from: number; to: number; text: string } | null => {
    const ast = astOf.get(old);
    if (!ast || viaOf.has(old)) return null;
    const doc = script ? w.script(now) : w.unit(now, '');
    if (doc.t !== 'call') return null;
    // Text kept as it is: [ind] = indentation of the line it starts on (its next lines are indented from there)
    const raws: { text: string; ind: string }[] = [];
    const raw = (a: Ast): Doc => { raws.push({ text: src.slice(a.pos.off, a.end), ind: lineIndent(src, a.pos.off) }); return { t: 'atom', s: `\u0003${raws.length - 1}\u0003` }; };
    const unitKeys = script ? ['pre', 'units', 'after'] : ['units'];
    for (const arg of doc.args) {
      if (!arg.name) continue;
      const k = arg.name, src0 = ast.named!.find((x) => x.name === k)?.value;
      if (!src0 || old[k] === undefined) continue;
      if (jsonEquals(old[k], now[k])) { arg.v = raw(src0); continue; }
      // A list of units that changed: units that are the same keep their text (moved, added, deleted units)
      if (unitKeys.includes(k) && src0.k === 'list' && arg.v.t === 'list') {
        const olds = old[k] as Json[], used = new Set<number>(), made = arg.v.items;
        arg.v = {
          t: 'list',
          force: true,
          items: (now[k] as Json[]).map((u, i) => {
            const j = olds.findIndex((x, jj) => !used.has(jj) && !viaOf.has(x) && jsonEquals(x, u));
            const a = j >= 0 ? src0.items!.find((it) => it.pos.off === posOf.get(olds[j])?.pos.off && it.k === 'call') : undefined;
            if (a) { used.add(j); return raw(a); }
            return made[i];
          }),
        };
      }
    }
    const ind = lineIndent(src, ast.pos.off);
    let text = renderDoc(doc, ast.pos.col - 1, ind);
    const lineStart = src.lastIndexOf('\n', ast.pos.off - 1) + 1;
    const prefix = src.slice(lineStart, ast.pos.off);
    // Raw text back, re-indented for the line it lands on
    for (let i = 0; i < raws.length; i++) {
      const m = `\u0003${i}\u0003`, at = text.indexOf(m);
      const full = prefix + text.slice(0, at), newInd = /^[ \t]*/.exec(full.slice(full.lastIndexOf('\n') + 1))![0];
      const { text: t, ind: oldInd } = raws[i];
      const moved = t.split('\n').map((l, k) => (k && l ? newInd + (l.startsWith(oldInd) ? l.slice(oldInd.length) : l.replace(/^[ \t]*/, '')) : l)).join('\n');
      text = text.slice(0, at) + moved + text.slice(at + m.length);
    }
    return { from: ast.pos.off, to: ast.end, text };
  };
  if (!diff(r.json, neu, true)) return null;
  let out = src;
  for (const e of edits.sort((a, b) => b.from - a.from)) out = out.slice(0, e.from) + e.text + out.slice(e.to);
  const check = parseBist(out);
  return check.json && !check.issues.length && jsonEquals(check.json, neu) ? out : null;
}

/** Position (line, column, offsets) in the .bist text of each unit / step of the last parse – for jumping from the tree to the code */
export function bistPosition(o: object): { line: number; col: number; from: number; to: number } | null {
  const p = posOf.get(o);
  return p ? { line: p.pos.line, col: p.pos.col, from: p.pos.off, to: p.end } : null;
}

/**
 * Reads the code of one item in BIST Editor: `pre: [ … ], steps: [ … ], after: [ … ]` ([sections] = the allowed names and
 * whether they hold steps or units; [helpers] = the helper functions of the file). Missing sections are [].
 */
export function parseBistSections(src: string, sections: Record<string, 'steps' | 'units'>, helpers: BistHelper[] = []): { values: Record<string, Json[]> | null; issues: BistIssue[] } {
  let list: ReturnType<BistParser['sections']>;
  try {
    list = new BistParser(lexBist(src)).sections();
  } catch (e) {
    return { values: null, issues: [syntaxIssue(e)] };
  }
  const ev = new BistEval(new Map(helpers.map((h) => [h.name, h])));
  const values: Record<string, Json[]> = {};
  for (const k of Object.keys(sections)) values[k] = [];
  for (const s of list) {
    if (!(s.name in sections)) { ev.bad(`Unknown section "${s.name}" – this item has ${Object.keys(sections).join(', ')}`, s); continue; }
    const v = ev.conv(sections[s.name], ev.ev(s.value, {}, 0), s.value, s.name, s.name);
    if (Array.isArray(v)) values[s.name] = v as Json[];
  }
  return { values: ev.issues.length ? null : values, issues: ev.issues };
}

// ---- Writing: JSON → .bist ----

type Doc = { t: 'atom'; s: string } | { t: 'list' | 'map'; items: Doc[]; keys?: string[]; force: boolean } | { t: 'call'; name: string; args: { name?: string; v: Doc }[]; force?: boolean };
const WIDTH = 110;

/** A Dart string literal: raw r'…' for regular expressions / backslashes, $ escaped */
export function dartString(s: string): string {
  // eslint-disable-next-line no-control-regex
  const ctl = /[\u0000-\u001f\u007f]/;
  if (/[\\$]/.test(s) && !ctl.test(s) && (!s.includes("'") || !s.includes('"'))) return s.includes("'") ? `r"${s}"` : `r'${s}'`;
  const q = s.includes("'") && !s.includes('"') ? '"' : "'";
  return q + s.replace(/[\\$\n\r\t]|[\u0000-\u001f\u007f]/g, (c) => ({ '\\': '\\\\', $: '\\$', '\n': '\\n', '\r': '\\r', '\t': '\\t' })[c] ?? `\\u{${c.charCodeAt(0).toString(16)}}`).replace(new RegExp(q, 'g'), `\\${q}`) + q;
}

function valueDoc(v: unknown, key?: string): Doc {
  if (isMarker(v)) return { t: 'atom', s: v as string };
  if (typeof v === 'string') {
    if (key && ENUM_OF[key]) {
      const g = ENUM_OF[key], name = Object.keys(BIST_ENUMS[g]).find((x) => BIST_ENUMS[g][x] === v);
      if (name) return { t: 'atom', s: `${g}.${name}` };
    }
    let m: RegExpExecArray | null;
    if ((m = /^\{\{tc:([^{}.]+)\.([^{}]+)\}\}$/.exec(v))) return { t: 'atom', s: `tc(${dartString(m[1])}, ${dartString(m[2])})` };
    if ((m = /^\{\{env:([^{}]+)\}\}$/.exec(v))) return { t: 'atom', s: `env(${dartString(m[1])})` };
    if ((m = /^\{\{data\.([A-Za-z0-9_.\-]+)\}\}$/.exec(v))) return { t: 'atom', s: `dataValue(${dartString(m[1])})` };
    return { t: 'atom', s: dartString(v) };
  }
  if (typeof v === 'number' || typeof v === 'boolean' || v === null) return { t: 'atom', s: String(v) };
  if (Array.isArray(v)) return { t: 'list', items: v.map((x) => valueDoc(x)), force: false };
  if (v && typeof v === 'object') {
    const o = v as Json;
    return { t: 'map', keys: Object.keys(o).map(dartString), items: Object.values(o).map((x) => valueDoc(x)), force: false };
  }
  throw new Error(`Can't write the value ${String(v)}`);
}

function flatDoc(d: Doc): string | null {
  if (d.t === 'atom') return d.s;
  if (d.t === 'call') {
    if (d.force) return null;
    const parts: string[] = [];
    for (const a of d.args) { const f = flatDoc(a.v); if (f == null) return null; parts.push(a.name ? `${a.name}: ${f}` : f); }
    return `${d.name}(${parts.join(', ')})`;
  }
  if (d.force) return null;
  const parts: string[] = [];
  for (let i = 0; i < d.items.length; i++) { const f = flatDoc(d.items[i]); if (f == null) return null; parts.push(d.keys ? `${d.keys[i]}: ${f}` : f); }
  return d.t === 'list' ? `[${parts.join(', ')}]` : `{${parts.join(', ')}}`;
}

/** Writes [d] starting at column [col] with indentation [ind] */
function renderDoc(d: Doc, col: number, ind: string): string {
  const flat = flatDoc(d);
  if (flat != null && col + flat.length <= WIDTH) return flat;
  if (d.t === 'atom') return d.s;
  const ind2 = ind + '  ';
  if (d.t === 'list' || d.t === 'map') {
    if (!d.items.length) return d.t === 'list' ? '[]' : '{}';
    const lines = d.items.map((x, i) => { const head = ind2 + (d.keys ? `${d.keys[i]}: ` : ''); return head + renderDoc(x, head.length, ind2) + ','; });
    return (d.t === 'list' ? '[' : '{') + '\n' + lines.join('\n') + '\n' + ind + (d.t === 'list' ? ']' : '}');
  }
  return renderCall(d as Extract<Doc, { t: 'call' }>, col, ind);
}

function renderCall(d: Extract<Doc, { t: 'call' }>, col: number, ind: string): string {
  const ind2 = ind + '  ';
  // Hug the last list / map: test('Name', id: 'x', steps: [ … ])
  const last = d.args[d.args.length - 1];
  if (!d.force && last && (last.v.t === 'list' || last.v.t === 'map')) {
    const before = d.args.slice(0, -1).map((a) => { const f = flatDoc(a.v); return f == null ? null : a.name ? `${a.name}: ${f}` : f; });
    if (before.every((x) => x != null)) {
      const head = `${d.name}(${[...before, ''].join(', ')}${last.name ? `${last.name}: ` : ''}`;
      if (col + head.length + 1 <= WIDTH) return head + renderDoc(last.v, col + head.length, ind) + ')';
    }
  }
  const lines = d.args.map((a) => { const head = ind2 + (a.name ? `${a.name}: ` : ''); return head + renderDoc(a.v, head.length, ind2) + ','; });
  return `${d.name}(\n${lines.join('\n')}\n${ind})`;
}

/** A helper toBist may call instead of writing a run of steps: [steps] with markers for the parameters */
interface Template {
  name: string;
  params: string[];
  steps: unknown[];
}

function bindTemplate(t: unknown, v: unknown, bind: unknown[]): boolean {
  if (isMarker(t)) {
    const i = Number((t as string).slice(MARK.length));
    if (bind[i] === undefined) { bind[i] = v; return true; }
    return JSON.stringify(bind[i]) === JSON.stringify(v);
  }
  if (Array.isArray(t)) return Array.isArray(v) && v.length === t.length && t.every((x, i) => bindTemplate(x, v[i], bind));
  if (t && typeof t === 'object') {
    if (!v || typeof v !== 'object' || Array.isArray(v)) return false;
    const a = Object.keys(t), b = Object.keys(v);
    return a.length === b.length && a.every((k, i) => k === b[i] && bindTemplate((t as Json)[k], (v as Json)[k], bind));
  }
  return t === v;
}

/** Templates of the helpers of a parsed file (those that return steps and use all their parameters) */
function helperTemplates(helpers: BistHelper[]): Template[] {
  const map = new Map(helpers.map((h) => [h.name, h]));
  const out: Template[] = [];
  for (const h of helpers) {
    const ev = new BistEval(map, true);
    const env: Record<string, unknown> = {};
    h.params.forEach((p, i) => (env[p] = MARK + i));
    let v: unknown;
    try { v = ev.ev(h.body, env, 0); } catch { continue; }
    if (!Array.isArray(v)) continue;
    const steps = flatDeep(v);
    if (!steps.length || steps.some((s) => !s || typeof s !== 'object' || kindOf.get(s as object) !== 'step')) continue;
    const text = JSON.stringify(steps);
    if (!h.params.every((_, i) => text.includes(JSON.stringify(MARK + i)))) continue;
    out.push({ name: h.name, params: h.params, steps: JSON.parse(text) });
  }
  return out;
}

const ascii = (s: string) => s.normalize('NFD').replace(/[̀-ͯ]/g, '').replace(/đ/g, 'd').replace(/Đ/g, 'D');
function identFrom(s: string, fallback: string): string {
  const words = ascii(s).replace(/\{\{[^}]*\}\}/g, ' ').split(/[^A-Za-z0-9]+/).filter(Boolean).slice(0, 4);
  const id = words.map((w, i) => (i ? w[0].toUpperCase() + w.slice(1).toLowerCase() : w.toLowerCase())).join('');
  return /^[a-z][A-Za-z0-9]*$/.test(id) && id.length <= 30 ? id : fallback;
}

/** Every list of steps in a script (where a run of steps can become a helper call) */
function stepLists(json: Json): Json[][] {
  const out: Json[][] = [];
  const steps = (list: unknown) => {
    if (!Array.isArray(list)) return;
    out.push(list as Json[]);
    for (const s of list as Json[]) { steps(s.onError); steps(s.steps); }
  };
  const unit = (u: Json) => {
    if (u.type === 'case') steps(u.steps);
    steps(u.pre); steps(u.after);
    if (Array.isArray(u.units)) u.units.forEach(unit);
  };
  for (const k of ['pre', 'after', 'units']) if (Array.isArray(json[k])) (json[k] as Json[]).forEach(unit);
  return out;
}

/**
 * Helpers for runs of steps repeated in the script (e.g. the same log-in steps in many tests): at least 3 steps twice, or
 * 2 steps three times; the strings that differ (at most 2) become parameters.
 */
function autoTemplates(json: Json, taken: Set<string>): Template[] {
  const lists = stepLists(json);
  const HOLE = '\u0002';
  const shape = (v: unknown, key?: string): unknown => {
    if (typeof v === 'string') return key === 'cmd' || (key && ENUM_OF[key]) ? v : HOLE;
    if (Array.isArray(v)) return v.map((x) => shape(x));
    if (v && typeof v === 'object') { const o: Json = {}; for (const [k, x] of Object.entries(v)) o[k] = shape(x, k); return o; }
    return v;
  };
  const leaves = (v: unknown, out: unknown[] = []): unknown[] => {
    if (typeof v === 'string') out.push(v);
    else if (Array.isArray(v)) v.forEach((x) => leaves(x, out));
    else if (v && typeof v === 'object') for (const [k, x] of Object.entries(v)) { if (k !== 'cmd' && !ENUM_OF[k]) leaves(x, out); else if (typeof x !== 'string') leaves(x, out); }
    return out;
  };
  type Occ = { li: number; i: number };
  const groups = new Map<string, { len: number; occ: Occ[] }>();
  lists.forEach((l, li) => {
    for (let len = 2; len <= Math.min(12, l.length); len++) {
      for (let i = 0; i + len <= l.length; i++) {
        const win = l.slice(i, i + len);
        if (win.some((s) => s.cmd === 'runTest')) continue;
        const key = JSON.stringify(shape(win));
        const g = groups.get(key) ?? { len, occ: [] };
        g.occ.push({ li, i });
        groups.set(key, g);
      }
    }
  });
  const used = lists.map((l) => new Array(l.length).fill(false));
  const result: Template[] = [];
  const cands = [...groups.values()].filter((g) => g.occ.length >= 2).sort((a, b) => b.len * b.occ.length - a.len * a.occ.length);
  for (const g of cands) {
    if (result.length >= 8) break;
    const free: Occ[] = [];
    for (const o of g.occ) {
      if (used[o.li].slice(o.i, o.i + g.len).some(Boolean)) continue;
      if (free.some((f) => f.li === o.li && o.i < f.i + g.len)) continue;
      free.push(o);
    }
    if (free.length < 2 || (g.len === 2 && free.length < 3)) continue;
    const wins = free.map((o) => lists[o.li].slice(o.i, o.i + g.len));
    const vals = wins.map((w) => leaves(w));
    const vary = vals[0].map((_, k) => vals.some((v) => v[k] !== vals[0][k]));
    const nParams = vary.filter(Boolean).length;
    if (nParams > 2 || vals[0].length - nParams < nParams * 2 + 1) continue;
    // Template: the first run, with the differing strings as markers
    let k = 0;
    const paramKeys: string[] = [];
    const mark = (v: unknown, key?: string, owner?: Json): unknown => {
      if (typeof v === 'string' && key !== 'cmd' && !(key && ENUM_OF[key])) {
        const j = k++;
        if (!vary[j]) return v;
        const idx = vary.slice(0, j).filter(Boolean).length;
        paramKeys[idx] = owner && key === 'value' && typeof owner.text === 'string' ? owner.text : key ?? 'value';
        return MARK + idx;
      }
      if (Array.isArray(v)) return v.map((x) => mark(x));
      if (v && typeof v === 'object') { const o: Json = {}; for (const [kk, x] of Object.entries(v)) o[kk] = mark(x, kk, v as Json); return o; }
      return v;
    };
    const steps = (wins[0] as unknown[]).map((s) => mark(s));
    const lastTap = [...wins[0]].reverse().find((s) => typeof s.text === 'string' && s.cmd !== 'expect' && s.cmd !== 'notExpect') ?? wins[0].find((s) => typeof s.text === 'string');
    let name = identFrom(lastTap ? String(lastTap.text) : '', `steps${result.length + 1}`);
    if (BIST_SIGNATURES[name] || DART_WORDS.has(name) || taken.has(name)) name = `${name}Steps`;
    for (let n = 2; taken.has(name) || BIST_SIGNATURES[name]; n++) name = name.replace(/\d*$/, String(n));
    const params: string[] = [];
    paramKeys.forEach((p) => { let x = identFrom(p, 'value'); if (DART_WORDS.has(x) || BIST_SIGNATURES[x]) x += 'Value'; while (params.includes(x)) x += '2'; params.push(x); });
    taken.add(name);
    result.push({ name, params, steps });
    for (const o of free) for (let j = o.i; j < o.i + g.len; j++) used[o.li][j] = true;
  }
  return result;
}

/** Options of toBist */
export interface ToBistOptions {
  /** Helpers of the file the script was read from: runs of steps they make are written as calls again */
  helpers?: BistHelper[];
  /** Also make helpers for repeated runs of steps (default true) */
  autoHelpers?: boolean;
  /** Line ending (default '\n') */
  eol?: string;
}

class BistWriter {
  used = new Set<Template>();
  constructor(public templates: Template[]) {}
  steps(list: Json[], path: string): Doc {
    const items: Doc[] = [];
    for (let i = 0; i < list.length;) {
      let hit = false;
      for (const t of this.templates) {
        if (i + t.steps.length > list.length) continue;
        const bind: unknown[] = [];
        if (!bindTemplate(t.steps, list.slice(i, i + t.steps.length), bind)) continue;
        items.push({ t: 'call', name: t.name, args: bind.map((v) => ({ v: valueDoc(v) })) });
        this.used.add(t);
        i += t.steps.length;
        hit = true;
        break;
      }
      if (!hit) { items.push(this.step(list[i], `${path}[${i + 1}]`)); i++; }
    }
    return { t: 'list', items, force: items.length > 1 };
  }
  step(s: Json, path: string): Doc {
    if (!s || typeof s !== 'object' || typeof s.cmd !== 'string') throw new Error(`${path}: not a command`);
    const sig = BIST_SIGNATURES[s.cmd];
    if (!sig || sig.kind !== 'step') throw new Error(`${path}: unknown command "${s.cmd}"`);
    const args: { name?: string; v: Doc }[] = [];
    const done = new Set(['cmd']);
    for (const [k] of sig.pos) {
      if (s[k] === undefined) break;
      args.push({ v: this.arg(s.cmd, k, s[k], path) });
      done.add(k);
    }
    if (sig.text && typeof s.text === 'string') { args.push({ v: valueDoc(s.text) }); done.add('text'); }
    for (const [k, v] of Object.entries(s)) {
      if (done.has(k) || v === undefined) continue;
      if (!sig.named[k]) throw new Error(`${path}: ${s.cmd} has no parameter "${k}"`);
      args.push({ name: k, v: this.arg(s.cmd, k, v, path) });
    }
    return { t: 'call', name: s.cmd, args };
  }
  arg(cmd: string, k: string, v: unknown, path: string): Doc {
    const ty = BIST_SIGNATURES[cmd].named[k] ?? KEY_TYPES[k];
    if (ty === 'steps' && Array.isArray(v)) return this.steps(v as Json[], `${path} ${k}`);
    if (ty === 'step' && v && typeof v === 'object') return this.step(v as Json, `${path} ${k}`);
    return valueDoc(v, k);
  }
  unit(u: Json, path: string): Doc {
    const fn = u.type === 'case' ? 'test' : u.type === 'suite' || u.type === 'sequence' ? u.type : null;
    if (!fn) throw new Error(`${path}: unknown type "${u.type}" – must be case, suite or sequence`);
    const where = `${path}${typeof u.name === 'string' ? ` "${u.name}"` : ''}`;
    if (typeof u.name !== 'string') throw new Error(`${where}: name is missing`);
    const sig = BIST_SIGNATURES[fn];
    const args: { name?: string; v: Doc }[] = [{ v: valueDoc(u.name) }];
    for (const [k, v] of Object.entries(u)) {
      if (k === 'type' || k === 'name' || v === undefined) continue;
      if (!sig.named[k]) throw new Error(`${where}: unknown field "${k}"`);
      if (k === 'pre' || k === 'after' || k === 'steps') args.push({ name: k, v: this.steps(v as Json[], `${where} ${k}`) });
      else if (k === 'units') args.push({ name: k, v: { t: 'list', items: (v as Json[]).map((x, i) => this.unit(x, `${path}.${i + 1}`)), force: true } });
      else args.push({ name: k, v: valueDoc(v, k) });
    }
    return { t: 'call', name: fn, args };
  }
  setting(s: Json, path: string): Doc {
    const fn = s.type === 'text' ? 'BistSetting.text' : s.type === 'bool' ? 'BistSetting.toggle' : s.type === 'choice' ? 'BistSetting.choice' : null;
    if (!fn) throw new Error(`${path}: setting type must be text, bool or choice`);
    for (const k of Object.keys(s)) if (!['id', 'label', 'type', 'default', 'options', 'hint'].includes(k)) throw new Error(`${path}: unknown field "${k}"`);
    const args: { name?: string; v: Doc }[] = [{ v: valueDoc(s.id) }, { v: valueDoc(s.label) }];
    if (fn === 'BistSetting.choice') args.push({ v: valueDoc(s.options) });
    args.push({ v: valueDoc(s.default) });
    if (s.hint != null) args.push({ name: 'hint', v: valueDoc(s.hint) });
    return { t: 'call', name: fn, args };
  }
  script(j: Json): Doc {
    const args: { name?: string; v: Doc }[] = [{ v: valueDoc(j.name) }];
    for (const [k, v] of Object.entries(j)) {
      if (k === 'schema' || k === 'type' || k === 'name' || v === undefined) continue;
      if (!SCRIPT_ARGS[k]) throw new Error(`Script: unknown field "${k}"`);
      if (k === 'pre' || k === 'after' || k === 'units') args.push({ name: k, v: { t: 'list', items: (v as Json[]).map((x, i) => this.unit(x, k === 'units' ? String(i + 1) : `${k}${i + 1}`)), force: true } });
      else if (k === 'settings') args.push({ name: k, v: { t: 'list', items: (v as Json[]).map((x, i) => this.setting(x, `settings[${i + 1}]`)), force: (v as Json[]).length > 1 } });
      else args.push({ name: k, v: valueDoc(v, k) });
    }
    return { t: 'call', name: 'script', args, force: true };
  }
}

/**
 * Writes a script JSON (schema 5; the old format is converted first) as a .bist file: one step per line, so a Git diff
 * shows only the changed steps. Runs of steps made by the [options.helpers] of the original file, and runs repeated in the
 * script, are written as helper calls. `parseBist(toBist(json)).json` equals the JSON.
 */
export function toBist(json: Json, options: ToBistOptions = {}): string {
  const root = migrate(json);
  if (root.type !== 'script') throw new Error('The root must be a BistScript');
  if (typeof root.name !== 'string') throw new Error('Script: name is missing');
  const known = helperTemplates(options.helpers ?? []);
  const taken = new Set(known.map((t) => t.name));
  const auto = options.autoHelpers === false ? [] : autoTemplates(root, taken);
  const all = [...known, ...auto].sort((a, b) => b.steps.length - a.steps.length);
  const w = new BistWriter(all);
  const main = 'main() => ' + renderDoc(w.script(root), 'main() => '.length, '') + ';';
  const helpers = all.filter((t) => w.used.has(t)).sort((a, b) => [...known, ...auto].indexOf(a) - [...known, ...auto].indexOf(b)).map((t) => {
    const env: Record<string, Doc> = {};
    t.params.forEach((p, i) => (env[MARK + i] = { t: 'atom', s: p }));
    const sub = (d: Doc): Doc => {
      if (d.t === 'atom') return env[d.s] ?? d;
      if (d.t === 'call') return { ...d, args: d.args.map((a) => ({ ...a, v: sub(a.v) })) };
      return { ...d, items: d.items.map(sub) };
    };
    const head = `${t.name}(${t.params.join(', ')}) => `;
    const body = sub(new BistWriter([]).steps(t.steps as Json[], t.name));
    return head + renderDoc(body.t === 'list' ? { ...body, force: true } : body, head.length, '') + ';';
  });
  const text = [...helpers, main].join('\n\n') + '\n';
  return options.eol && options.eol !== '\n' ? text.replace(/\n/g, options.eol) : text;
}

/** The steps of one list as .bist code (BIST Editor: the code of an item); [ind] = indentation of the line; runs made by [helpers] are written as their calls */
export function stepsToBist(steps: Json[], ind = '', col = ind.length, helpers: BistHelper[] = []): string {
  return renderDoc(new BistWriter(helperTemplates(helpers)).steps(steps, 'steps'), col, ind);
}

/** One unit as .bist code (BIST Editor: Format of the selected item) */
export function unitToBist(unit: Json, helpers: BistHelper[] = []): string {
  return renderDoc(new BistWriter(helperTemplates(helpers)).unit(unit, '1'), 0, '');
}

/** Units of a list as .bist code (the script's pre / after in BIST Editor) */
export function unitsToBist(units: Json[], ind = '', col = ind.length, helpers: BistHelper[] = []): string {
  const w = new BistWriter(helperTemplates(helpers));
  return renderDoc({ t: 'list', items: units.map((u, i) => w.unit(u, String(i + 1))), force: units.length > 0 }, col, ind);
}

// ---- Completion and signature help (BIST Editor) ----

/** One suggestion while typing */
export interface BistCompletion {
  /** Text inserted */
  text: string;
  /** What it is: command, unit, param, value, helper, section, id */
  kind: string;
  /** Short description (signature) */
  detail?: string;
}

interface Frame {
  ch: string;
  callee?: string;
  argIndex: number;
  named: string[];
  curKey?: string;
  /** For [ / {: the named key / positional slot of the call it is an argument of */
  key?: string;
  slot?: number;
  parent?: Frame;
}

/** Where the cursor is: innermost open bracket, inside a string, the word being typed */
function scanContext(src: string, offset: number) {
  const stack: Frame[] = [{ ch: 'top', argIndex: 0, named: [] }];
  const prev: { t: string; v?: string }[] = [];
  let i = 0;
  const top = () => stack[stack.length - 1];
  while (i < offset) {
    const c = src[i];
    if (src.startsWith('//', i)) { const j = src.indexOf('\n', i); if (j < 0 || j >= offset) return { comment: true, stack, prev, top: top() }; i = j; continue; }
    if (src.startsWith('/*', i)) { const j = src.indexOf('*/', i + 2); if (j < 0 || j + 2 > offset) return { comment: true, stack, prev, top: top() }; i = j + 2; continue; }
    const raw = (c === 'r' || c === 'R') && (src[i + 1] === "'" || src[i + 1] === '"') && !/[A-Za-z0-9_]/.test(src[i - 1] ?? '');
    if (c === "'" || c === '"' || raw) {
      const q0 = raw ? i + 1 : i, q = src[q0], triple = src.startsWith(q.repeat(3), q0), close = triple ? q.repeat(3) : q;
      let j = q0 + close.length;
      while (j < src.length && !src.startsWith(close, j) && (triple || src[j] !== '\n')) j += !raw && src[j] === '\\' ? 2 : 1;
      if (j >= offset || !src.startsWith(close, j)) return { string: true, strStart: q0 + close.length, stack, prev, top: top() };
      prev.push({ t: 'str' });
      i = j + close.length;
      continue;
    }
    const m = /^[A-Za-z_][A-Za-z0-9_]*/.exec(src.slice(i, i + 100));
    if (m) { prev.push({ t: 'id', v: m[0] }); i += m[0].length; continue; }
    if (c === '(') {
      const p1 = prev[prev.length - 1], p2 = prev[prev.length - 2], p3 = prev[prev.length - 3];
      const callee = p1?.t === 'id' ? (p2?.t === '.' && p3?.t === 'id' ? `${p3.v}.${p1.v}` : p1.v) : undefined;
      const t = top();
      stack.push({ ch: '(', callee, argIndex: 0, named: [], key: t.curKey, slot: t.argIndex, parent: t });
    } else if (c === '[' || c === '{') {
      const t = top();
      stack.push({ ch: c, argIndex: 0, named: [], key: t.ch === '(' || t.ch === 'top' ? t.curKey : t.key, slot: t.argIndex, parent: t });
    } else if (c === ')' || c === ']' || c === '}') {
      if (stack.length > 1) stack.pop();
    } else if (c === ',') {
      top().argIndex++;
      top().curKey = undefined;
    } else if (c === ':') {
      const p1 = prev[prev.length - 1];
      if (p1?.t === 'id' && (top().ch === '(' || top().ch === 'top')) { top().curKey = p1.v; top().named.push(p1.v!); }
    } else if (c === ';') {
      stack.length = 1;
      top().argIndex = 0; top().curKey = undefined; top().named = [];
    }
    if (!/\s/.test(c)) prev.push({ t: c });
    if (prev.length > 50) prev.splice(0, 25);
    i++;
  }
  return { stack, prev, top: top() };
}

/** What the slot holds: steps, units, settings… (for the list / argument the cursor is in) */
function slotType(f: Frame | undefined): ArgType | 'section' | null {
  if (!f) return null;
  if (f.ch === 'top') return 'section';
  if (f.ch === '(') {
    const sig = f.callee ? BIST_SIGNATURES[f.callee] : undefined;
    if (!sig) return null;
    if (f.curKey) return sig.named[f.curKey] ?? null;
    const slots = [...sig.pos, ...(sig.text ? [['text', 'str'] as [string, ArgType]] : [])];
    return slots[f.argIndex]?.[1] ?? null;
  }
  const p = f.parent;
  if (!p) return null;
  if (p.ch === 'top') return f.key === 'units' ? 'units' : f.key === 'pre' || f.key === 'after' || f.key === 'steps' ? 'steps' : null;
  if (p.ch === '(') {
    const sig = p.callee ? BIST_SIGNATURES[p.callee] : undefined;
    if (!sig) return p.callee ? 'steps' : null;
    if (f.key) return sig.named[f.key] ?? null;
    const slots = [...sig.pos, ...(sig.text ? [['text', 'str'] as [string, ArgType]] : [])];
    return slots[f.slot ?? 0]?.[1] ?? null;
  }
  return slotType(p);
}

/** Short signature: `tap([text], {id, type, …})` */
export function bistSignatureText(name: string): string {
  const s = BIST_SIGNATURES[name];
  if (!s) return '';
  const pos = s.pos.map(([k]) => k);
  if (s.text) pos.push('[text]');
  const named = Object.keys(s.named).filter((k) => !s.pos.some(([p]) => p === k));
  return `${name}(${[...pos, ...(named.length ? [`{${named.join(', ')}}`] : [])].join(', ')})`;
}

/**
 * Suggestions at [offset] of a .bist text (or of the code of one item when [o.sections] is given): commands and helpers in a
 * list of steps, test / suite / sequence in units, parameter names inside a call, constants (WidgetType.button), true /
 * false, ids in runTest('…'). Returns the range the suggestion replaces.
 */
export function bistCompletions(src: string, offset: number, o: { helpers?: string[]; ids?: string[]; sections?: string[]; top?: 'units' } = {}): { from: number; to: number; items: BistCompletion[] } | null {
  const ctx = scanContext(src, offset);
  if (ctx.comment) return null;
  const f = ctx.top;
  if (ctx.string) {
    if (f.ch === '(' && f.callee === 'runTest' && f.argIndex === 0 && !f.curKey && o.ids) {
      const typed = src.slice(ctx.strStart, offset);
      return { from: ctx.strStart!, to: offset, items: o.ids.filter((x) => x.startsWith(typed)).map((x) => ({ text: x, kind: 'id' })) };
    }
    return null;
  }
  let from = offset;
  while (from > 0 && /[A-Za-z0-9_]/.test(src[from - 1])) from--;
  const word = src.slice(from, offset);
  const before = src.slice(0, from).replace(/\s+$/, '');
  const startsWith = (x: BistCompletion) => !word || x.text.toLowerCase().startsWith(word.toLowerCase()) || (word.length > 1 && x.text.toLowerCase().includes(word.toLowerCase()));
  const done = (items: BistCompletion[]) => ({ from, to: offset, items: items.filter(startsWith) });
  // WidgetType.| → its values
  const mm = /([A-Za-z_][A-Za-z0-9_]*)\.$/.exec(before.slice(-60));
  if (src[from - 1] === '.' && mm && BIST_ENUMS[mm[1]]) return done(Object.keys(BIST_ENUMS[mm[1]]).map((v) => ({ text: v, kind: 'value', detail: `'${BIST_ENUMS[mm[1]][v]}'` })));
  if (src[from - 1] === '.' && mm && mm[1] === 'BistSetting') return done(['text', 'toggle', 'choice'].map((v) => ({ text: v, kind: 'unit', detail: bistSignatureText(`BistSetting.${v}`) })));
  const last = before[before.length - 1];
  const commands = (): BistCompletion[] => [
    ...(o.helpers ?? []).map((h) => ({ text: h, kind: 'helper' })),
    ...COMMANDS.map((c) => ({ text: c, kind: 'command', detail: bistSignatureText(c) })),
  ];
  const units = (): BistCompletion[] => ['test', 'suite', 'sequence'].map((c) => ({ text: c, kind: 'unit', detail: bistSignatureText(c) }));
  const valuesOf = (ty: ArgType | 'section' | null, key?: string): BistCompletion[] => {
    if (ty === 'steps' || ty === 'step') return commands();
    if (ty === 'units') return units();
    if (ty === 'settings') return ['text', 'toggle', 'choice'].map((v) => ({ text: `BistSetting.${v}`, kind: 'unit', detail: bistSignatureText(`BistSetting.${v}`) }));
    if (ty === 'bool') return [{ text: 'true', kind: 'value' }, { text: 'false', kind: 'value' }];
    if (ty === 'enum' && key && ENUM_OF[key]) return Object.keys(BIST_ENUMS[ENUM_OF[key]]).map((v) => ({ text: `${ENUM_OF[key]}.${v}`, kind: 'value' }));
    if (ty === 'str') return ['tc', 'env', 'dataValue'].map((v) => ({ text: v, kind: 'value', detail: bistSignatureText(v) }));
    return [];
  };
  if (f.ch === 'top') {
    if (o.sections) return last === ':' ? done(valuesOf(f.curKey === 'units' ? 'units' : 'steps')) : done(o.sections.filter((s) => !f.named.includes(s)).map((s) => ({ text: s, kind: 'section' })));
    if (o.top === 'units') return done(units());
    if (last === '>' && before.endsWith('=>')) return done([...commands(), { text: 'script', kind: 'unit', detail: bistSignatureText('script') }]);
    return null;
  }
  if (f.ch === '(') {
    const sig = f.callee ? BIST_SIGNATURES[f.callee] : undefined;
    if (last === ':' && f.curKey) return done(valuesOf(sig?.named[f.curKey] ?? null, f.curKey));
    if (last === '(' || last === ',') {
      const out: BistCompletion[] = [];
      if (sig) {
        const given = new Set(f.named);
        const slots = [...sig.pos, ...(sig.text ? [['text', 'str'] as [string, ArgType]] : [])];
        if (!f.named.length && f.argIndex < slots.length) out.push(...valuesOf(slots[f.argIndex][1], slots[f.argIndex][0]));
        for (const k of Object.keys(sig.named)) if (!given.has(k) && !(sig.pos.findIndex(([p]) => p === k) >= 0 && sig.pos.findIndex(([p]) => p === k) < f.argIndex)) out.push({ text: `${k}: `, kind: 'param', detail: KEY_TYPES[k] ? `${KEY_TYPES[k] === 'enum' ? ENUM_OF[k] : KEY_TYPES[k]}` : '' });
      } else if (f.callee && o.helpers?.includes(f.callee)) out.push(...valuesOf('str'));
      return done(out);
    }
    return null;
  }
  // In a list / map
  if (f.ch === '[' && (last === '[' || last === ',')) return done(valuesOf(slotType(f), f.key));
  return null;
}

/** The call the cursor is in, for the signature line: name, its parameters, the one being typed */
export function bistSignatureAt(src: string, offset: number): { name: string; text: string; param?: string } | null {
  const ctx = scanContext(src, offset);
  for (let k = ctx.stack.length - 1; k >= 0; k--) {
    const f = ctx.stack[k];
    if (f.ch !== '(' || !f.callee || !BIST_SIGNATURES[f.callee]) continue;
    const sig = BIST_SIGNATURES[f.callee];
    const slots = [...sig.pos, ...(sig.text ? [['text', 'str'] as [string, ArgType]] : [])];
    return { name: f.callee, text: bistSignatureText(f.callee), param: f.curKey ?? (f.named.length ? undefined : slots[f.argIndex]?.[0]) };
  }
  return null;
}

/** Type of a parameter for help texts: `int`, `WidgetType`… */
export function bistParamType(key: string): string {
  const t = KEY_TYPES[key] ?? UNIT_ARGS[key] ?? SCRIPT_ARGS[key];
  return t === 'enum' ? ENUM_OF[key] : t ?? '';
}


/** Same JSON, key order aside (a script round trip JSON → .bist → JSON keeps every value) */
export function jsonEquals(a: unknown, b: unknown): boolean {
  if (a === b) return true;
  if (Array.isArray(a) || Array.isArray(b)) return Array.isArray(a) && Array.isArray(b) && a.length === b.length && a.every((x, i) => jsonEquals(x, b[i]));
  if (!a || !b || typeof a !== 'object' || typeof b !== 'object') return false;
  const ka = Object.keys(a).filter((k) => (a as Json)[k] !== undefined), kb = Object.keys(b).filter((k) => (b as Json)[k] !== undefined);
  return ka.length === kb.length && ka.every((k) => jsonEquals((a as Json)[k], (b as Json)[k]));
}


// ==== Tools: transpile, type check, bundle (shared by editor.html and the command line) ====

/** Error with a line number */
export interface Diagnostic {
  line: number;
  message: string;
}

// Minimal base types for type checking / completion in the browser (no TypeScript lib.d.ts there) – shared with editor.html
export const MINI_LIB = `
interface Array<T> { length: number; [n: number]: T; map<U>(f: (v: T, i: number) => U): U[]; filter(f: (v: T, i: number) => unknown): T[]; forEach(f: (v: T, i: number) => void): void; some(f: (v: T, i: number) => unknown): boolean; every(f: (v: T, i: number) => unknown): boolean; find(f: (v: T, i: number) => unknown): T | undefined; includes(v: T): boolean; indexOf(v: T): number; slice(a?: number, b?: number): T[]; join(s?: string): string; push(...v: T[]): number; concat(...v: (T | T[])[]): T[]; }
interface ArrayConstructor { from<T>(a: { length: number }, f?: (v: unknown, i: number) => T): T[]; isArray(v: unknown): v is unknown[]; }
declare const Array: ArrayConstructor;
interface ReadonlyArray<T> { length: number; readonly [n: number]: T; }
interface Boolean {} interface Function {} interface CallableFunction {} interface NewableFunction {} interface IArguments {}
interface Number { toString(r?: number): string; } interface Object {} interface RegExp {}
interface String { length: number; replace(a: string | RegExp, b: string): string; padStart(n: number, s?: string): string; toUpperCase(): string; toLowerCase(): string; trim(): string; }
interface TemplateStringsArray extends ReadonlyArray<string> {}
type Record<K extends keyof any, T> = { [P in K]: T };
type Partial<T> = { [P in keyof T]?: T[P] };
type Pick<T, K extends keyof T> = { [P in K]: T[P] };
type Exclude<T, U> = T extends U ? never : T;
type Omit<T, K extends keyof any> = Pick<T, Exclude<keyof T, K>>;
declare const console: { log(...a: unknown[]): void };
declare const Math: { random(): number; floor(n: number): number; ceil(n: number): number; round(n: number): number; min(...n: number[]): number; max(...n: number[]): number };
declare const JSON: { stringify(v: unknown, r?: unknown, s?: number | string): string; parse(s: string): any };
`;

/** Transpiles TS → CommonJS JS (import 'flutter_bist' / '@tlt/bist' becomes require) – [ts] is the `typescript` module */
export function transpile(ts: any, source: string, fileName: string): { code: string; errors: Diagnostic[] } {
  const r = ts.transpileModule(source, { fileName, reportDiagnostics: true, compilerOptions: { target: ts.ScriptTarget.ES2022, module: ts.ModuleKind.CommonJS } });
  return { code: r.outputText, errors: toDiagnostics(ts, r.diagnostics ?? []) };
}

function toDiagnostics(ts: any, list: any[]): Diagnostic[] {
  return list.map((d) => ({
    line: d.file && d.start != null ? d.file.getLineAndCharacterOfPosition(d.start).line + 1 : 0,
    message: ts.flattenDiagnosticMessageText(d.messageText, '\n'),
  }));
}

/**
 * Type checks a script (command names, parameter names, value types). [bist]: the contents of `bist.d.ts`, or `bist.ts` itself (the browser
 * reads it directly, no build needed). [libFiles]: TypeScript lib files (the command line passes the real libs; the browser leaves it empty – minimal
 * base types are used). Only returns errors of the script file.
 */
export function typecheck(ts: any, source: string, fileName: string, bist: string, libFiles?: Record<string, string>): Diagnostic[] {
  const lib = libFiles ?? { 'lib.mini.d.ts': MINI_LIB };
  const bistFile = /\bexport declare\b/.test(bist) ? 'node_modules/flutter_bist/index.d.ts' : 'node_modules/flutter_bist/index.ts';
  const files: Record<string, string> = { [fileName]: source, [bistFile]: bist, ...lib };
  const options = {
    target: libFiles ? ts.ScriptTarget.ES2022 : ts.ScriptTarget.ES5,
    module: ts.ModuleKind.ESNext,
    moduleResolution: ts.ModuleResolutionKind.Node10,
    noLib: true,
    strict: true,
    noEmit: true,
    types: [],
    skipLibCheck: true,
  };
  const host = {
    getSourceFile: (n: string, v: any) => (n in files ? ts.createSourceFile(n, files[n], v, true) : undefined),
    getDefaultLibFileName: () => Object.keys(lib)[0],
    writeFile: () => {},
    getCurrentDirectory: () => '',
    getDirectories: () => [],
    fileExists: (n: string) => n in files,
    readFile: (n: string) => files[n],
    getCanonicalFileName: (n: string) => n,
    useCaseSensitiveFileNames: () => true,
    getNewLine: () => '\n',
    resolveModuleNames: (names: string[]) =>
      names.map((m) => (m === 'flutter_bist' || m === '@tlt/bist' ? { resolvedFileName: bistFile, extension: bistFile.endsWith('.d.ts') ? '.d.ts' : '.ts' } : undefined)),
  };
  const program = ts.createProgram([fileName, ...Object.keys(lib)], options, host);
  const sf = program.getSourceFile(fileName);
  return toDiagnostics(ts, [...program.getSyntacticDiagnostics(sf), ...program.getSemanticDiagnostics(sf)]);
}

function base64(s: string): string {
  if (typeof btoa === 'function') {
    const bytes = new TextEncoder().encode(s);
    let bin = '';
    for (const b of bytes) bin += String.fromCharCode(b);
    return btoa(bin);
  }
  return (globalThis as any).Buffer.from(s, 'utf8').toString('base64');
}
declare class TextEncoder {
  encode(s: string): Uint8Array;
}
interface Uint8Array {
  [Symbol.iterator](): IterableIterator<number>;
}

/**
 * Standalone `.mjs` file: the library embedded ([bistSource] = contents of `bist.mjs`) + the transpiled script ([code], CommonJS).
 * Run: `node <id>.mjs` (or import it in a module Web Worker) – prints JSON.
 */
export function bundleMjs(id: string, fileName: string, code: string, bistSource: string): string {
  return `// ${id}.mjs – generated from ${fileName} (flutter_bist bin/bist.mjs), run: node ${id}.mjs
const __bist = await import('data:text/javascript;base64,${base64(bistSource)}');
const exports = {};
const module = { exports };
const require = (n) => { if (n === 'flutter_bist' || n === '@tlt/bist') return __bist; throw new Error('Only flutter_bist can be imported: ' + n); };
${code}
`;
}

// ==== Command line ====
//
//   node bin/bist.mjs <scripts dir | file.bist> <JSON dir> [--mjs <dir>]
//       .bist files (and the old .ts files) → <id>.json for the app (written with line breaks). Other files in <JSON dir>
//       are never deleted (a warning lists the .json files this run did not write).
//   node bin/bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]
//       script JSON → .bist (Dart subset); checks that reading the .bist back gives the same JSON. Existing .bist files are
//       kept unless --force.

const imp = (m: string): Promise<any> => import(m);

async function main(argv: string[]): Promise<number> {
  const [fs, path, url, cp, mod] = await Promise.all(['node:fs', 'node:path', 'node:url', 'node:child_process', 'node:module'].map(imp));
  const self = url.fileURLToPath(import.meta.url);
  const here = path.dirname(self);
  const args = [...argv];
  const flag = (name: string) => { const i = args.indexOf(name); if (i < 0) return false; args.splice(i, 1); return true; };
  const rel = (p: string) => path.relative(process.cwd(), p) || '.';
  const lines = (t: string) => t.split('\n').length - (t.endsWith('\n') ? 1 : 0);

  // JSON → .bist
  if (flag('--to-bist')) {
    const force = flag('--force');
    if (!args.length || args.length > 2) {
      console.error('Usage: node bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]');
      return 2;
    }
    const input = path.resolve(args[0]);
    const files: string[] = fs.statSync(input).isDirectory()
      ? fs.readdirSync(input).filter((f: string) => f.endsWith('.json')).sort().map((f: string) => path.join(input, f))
      : [input];
    const outDir = path.resolve(args[1] ?? (fs.statSync(input).isDirectory() ? input : path.dirname(input)));
    fs.mkdirSync(outDir, { recursive: true });
    let failed = 0;
    for (const f of files) {
      const out = path.join(outDir, path.basename(f).replace(/\.json$/, '') + '.bist');
      try {
        const text = fs.readFileSync(f, 'utf8');
        const json = JSON.parse(text);
        const bist = toBist(json);
        const back = parseBist(bist);
        if (back.issues.length) throw new Error(`the .bist written can't be read back: ${back.issues[0].line}:${back.issues[0].col} ${back.issues[0].message}`);
        if (!jsonEquals(back.json, migrate(json))) throw new Error('reading the .bist back gives a different JSON');
        if (fs.existsSync(out) && !force) throw new Error(`${rel(out)} exists – add --force to overwrite`);
        fs.writeFileSync(out, bist);
        console.log(`${rel(f)} (${lines(text)} lines) → ${rel(out)} (${lines(bist)} lines)`);
      } catch (e: any) {
        console.error(`${rel(f)}: ${e.message}`);
        failed++;
      }
    }
    return failed ? 1 : 0;
  }

  const mjsFlag = args.indexOf('--mjs');
  const mjsArg = mjsFlag >= 0 ? args.splice(mjsFlag, 2)[1] : null;
  if (args.length !== 2) {
    console.error('Usage: node bist.mjs <scripts dir | file.bist> <JSON dir> [--mjs <.mjs dir>]\n       node bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]');
    return 2;
  }
  const [srcArg, outDir] = args.map((a: string) => path.resolve(a));
  const single = fs.existsSync(srcArg) && fs.statSync(srcArg).isFile();
  const srcDir = single ? path.dirname(srcArg) : srcArg;
  const files: string[] = (single ? [path.basename(srcArg)] : fs.readdirSync(srcDir))
    .filter((f: string) => f.endsWith('.bist') || (f.endsWith('.ts') && !f.endsWith('.d.ts')))
    .sort();
  if (!files.length) {
    console.error(`No .bist or .ts files in ${srcDir}`);
    return 1;
  }
  const errors: string[] = [];
  const roots = new Map<string, BistScriptNode>();
  const add = (f: string, json: Json) => {
    const e = validate(json, f);
    if (e.length) errors.push(`${f}:\n  ${e.join('\n  ')}`);
    else roots.set(json.id as string, migrate(json) as unknown as BistScriptNode);
    for (const w of [...formatWarnings(json), ...localeWarnings(json)]) console.warn(`${f}: warning: ${w}`);
  };

  // .bist: read directly (an old .bist written by BIST Editor before is JSON)
  for (const f of files.filter((x) => x.endsWith('.bist'))) {
    const text = fs.readFileSync(path.join(srcDir, f), 'utf8');
    if (/^\s*\{/.test(text)) {
      try { add(f, JSON.parse(text)); } catch (e: any) { errors.push(`${f}: not valid JSON (${e.message})`); }
      continue;
    }
    const r = parseBist(text);
    if (r.issues.length) errors.push(r.issues.map((i) => `${f}:${i.line}:${i.col}: ${i.message}`).join('\n'));
    else if (r.json) add(f, r.json);
    else if (r.library) console.log(`${f}: ${BIST_LIBRARY_NOTE}`);
  }

  // .ts (old way of writing scripts): type check, run, read the printed JSON – needs the typescript package
  const tsFiles = files.filter((x) => x.endsWith('.ts'));
  let mjsDir = '';
  if (tsFiles.length) {
    mjsDir = path.resolve(mjsArg ?? path.join(srcDir, 'build'));
    let ts: any;
    for (const from of [self, path.join(here, '..', 'tools', 'editor', 'x.js'), path.join(process.cwd(), 'x.js')]) {
      try {
        ts = mod.createRequire(from)('typescript');
        break;
      } catch {
        // try the next location
      }
    }
    if (!ts) {
      try {
        const root = cp.execSync('npm root -g', { encoding: 'utf8' }).trim();
        ts = mod.createRequire(path.join(root, 'x.js'))('typescript');
      } catch {
        console.error('Missing the typescript package (needed for .ts scripts): run `npm install` in flutter_bist/tools/editor (or `npm i -g typescript`), or convert them to .bist');
        return 2;
      }
    }
    const bistSource = fs.readFileSync(self, 'utf8');
    const dtsPath = path.join(here, 'bist.d.ts');
    if (!fs.existsSync(dtsPath)) {
      console.error(`Missing ${dtsPath}: run \`npm run build\` in flutter_bist/tools/editor`);
      return 2;
    }
    const dts = fs.readFileSync(dtsPath, 'utf8');
    const libDir = path.dirname(ts.getDefaultLibFilePath({ target: ts.ScriptTarget.ES2022 }));
    const libFiles: Record<string, string> = {};
    for (const f of fs.readdirSync(libDir)) if (/^lib\.es(5|20\d\d)(\.[a-z]+)*\.d\.ts$/.test(f) || f === 'lib.decorators.d.ts' || f === 'lib.decorators.legacy.d.ts') libFiles[f] = fs.readFileSync(path.join(libDir, f), 'utf8');
    const libOrdered = { 'lib.es2022.d.ts': libFiles['lib.es2022.d.ts'], ...libFiles };

    // tsconfig.json for VS Code (import 'flutter_bist' / '@tlt/bist' → this library), created if missing
    const tsconfig = path.join(srcDir, 'tsconfig.json');
    if (!fs.existsSync(tsconfig)) {
      const target = path.join(here, 'bist.d.ts');
      const relTarget = path.relative(srcDir, target).split(path.sep).join('/');
      const cfg = { compilerOptions: { target: 'ES2022', module: 'ESNext', moduleResolution: 'Bundler', strict: true, noEmit: true, skipLibCheck: true, lib: ['ES2022'], types: [], paths: { flutter_bist: [relTarget], '@tlt/bist': [relTarget] } }, include: ['*.ts'] };
      fs.writeFileSync(tsconfig, JSON.stringify(cfg, null, 2) + '\n');
      console.log(`Created ${rel(tsconfig)}`);
    }
    fs.mkdirSync(mjsDir, { recursive: true });
    for (const f of tsFiles) {
      const id = f.replace(/\.ts$/, '');
      const source = fs.readFileSync(path.join(srcDir, f), 'utf8');
      const diag = typecheck(ts, source, f, dts, libOrdered);
      if (diag.length) {
        errors.push(`${f}:\n  ${diag.map((d) => `Line ${d.line}: ${d.message}`).join('\n  ')}`);
        continue;
      }
      const { code } = transpile(ts, source, f);
      const mjs = path.join(mjsDir, `${id}.mjs`);
      fs.writeFileSync(mjs, bundleMjs(id, f, code, bistSource));
      let out: string;
      try {
        out = cp.execFileSync(process.execPath, [mjs], { encoding: 'utf8', stdio: ['ignore', 'pipe', 'pipe'] });
      } catch (e: any) {
        errors.push(`${f}: ${`${e.stderr ?? e.message}`.trim().split('\n').filter((l: string) => !l.startsWith('    at ')).join('\n')}`);
        continue;
      }
      try {
        add(f, JSON.parse(out.slice(out.indexOf('{'))));
      } catch (e: any) {
        errors.push(`${f}: couldn't read JSON (${e.message}) – the file must call printJson(root)`);
      }
    }
  }

  const owner = new Map<string, string>();
  for (const [file, root] of roots) {
    for (const id of collectIds(root).ids) {
      if (owner.has(id) && owner.get(id) !== file) errors.push(`id "${id}" is duplicated in ${file} and ${owner.get(id)}`);
      owner.set(id, file);
    }
  }
  for (const [file, root] of roots) {
    for (const id of collectIds(root).runTests) {
      // runTest('login.{{data.account}}'): every id it can become must exist
      const all = runTestIds(id, root);
      if (all == null) console.warn(`${file}: warning: runTest("${id}") – not checked: the values of its {{…}} are not known (only {{data.<key>}} of a setting or of data)`);
      else if (!single) for (const x of all) if (!owner.has(x)) errors.push(`${file}: runTest("${id}") – no item has ${x === id ? 'this id' : `the id "${x}"`}`);
    }
  }
  if (errors.length) {
    console.error(errors.join('\n'));
    return 1;
  }
  fs.mkdirSync(outDir, { recursive: true });
  const written = new Set<string>();
  for (const [id, json] of roots) {
    fs.writeFileSync(path.join(outDir, `${id}.json`), JSON.stringify(toRootJson(json), null, 2) + '\n');
    written.add(`${id}.json`);
  }
  // Never delete: a .json in the folder may be a script written by hand
  if (!single) {
    const other = fs.readdirSync(outDir).filter((f: string) => f.endsWith('.json') && !written.has(f));
    if (other.length) console.warn(`Kept (not written by this run, delete them if they are old exports): ${other.join(', ')}`);
  }
  console.log(`BIST: ${roots.size} script(s) → ${rel(outDir)}${mjsDir ? ` (.mjs in ${rel(mjsDir)})` : ''}`);
  return 0;
}

// Run the command line when called directly as `node bist.mjs ...` (not when imported by a script / the browser)
// (compares the file name, not the path: when called through a symlink, import.meta.url is the real path)
if (typeof process !== 'undefined' && import.meta.url.startsWith('file:') && /[\\/]bist\.m?js$/.test(process.argv?.[1] ?? '')) {
  main(process.argv.slice(2)).then((code) => process.exit(code));
}
