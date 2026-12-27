/**
 * BIST – write, check, bundle and export test scripts in TypeScript. A single file:
 * - **Script-writing library**: `import { BistScript, BistSuite, BistCase, tap, expect, … } from 'flutter_bist'` (resolves to this file / `bist.mjs`).
 * - **Tools**: `transpile`, `typecheck`, `bundleMjs` (shared by `editor.html` and the command line).
 * - **Editor page**: `npm run build` (in tools/editor) embeds this file into `bin/editor.html` – opens with a double click.
 * - **Export from the command line**: `node bin/bist.mjs <scripts dir> <JSON dir> [--mjs <dir>]`:
 *   `<id>.ts` → type check → standalone `<id>.mjs` (library embedded) → `node <id>.mjs` prints JSON → validate → `<id>.json` → app.
 *   The app only receives JSON (it never runs downloaded code). Needs the `typescript` package (installed here or globally).
 *
 * The JSON format (BIST format 1.0: the root is a BistScript) is identical to the Dart model (`lib/src/unit.dart`, `script.dart`, `action.dart`, exported by `package:flutter_bist/flutter_bist.dart`) – the in-app runner reads it with `BistScript.fromJson`.
 * The old format (schema 4, root BistSuite / BistSequence) is still read; `migrate(json)` converts it (the editor does it when opening a file).
 * When changing commands / validation rules here, change the Dart model too. After editing this file run `npm run build` to regenerate `bin/bist.mjs`, `bin/bist.d.ts`.
 *
 * ```ts
 * import { BistScript, BistCase, WidgetType, input, tap, expect, printJson } from 'flutter_bist';
 *
 * const login = (user: string, pass: string) => [
 *   input(user, { label: 'Username' }),
 *   input(pass, { label: 'Password' }),
 *   tap({ label: 'SIGN IN', type: WidgetType.button }),
 * ];
 *
 * printJson(BistScript({ id: 'login', name: 'Login', appIds: { 'android:com.example.app': '1.2.0' }, units: [
 *   BistCase({ name: 'Missing fields', steps: [...login('', ''), expect({ label: 'Please enter your username and password.' })] }),
 * ] }));
 * ```
 */
import { CASE_FILES, CASES, CHECKLISTS } from './cases.js';

// Runs both in node and in the browser – no dependency on Node / DOM types
declare const console: { log(...args: unknown[]): void; error(...args: unknown[]): void; warn(...args: unknown[]): void };
declare const process: any;
declare const btoa: ((s: string) => string) | undefined;

/** Where this package lives: the link of BIST Editor and of the help texts */
export const REPO_URL = 'https://github.com/tatthangnt2/flutter_bist';

/**
 * Version of the BIST JSON format, at the root of a script file: `"bist": "1.0"`.
 * Not the version of flutter_bist, nor the one of BIST Editor. A new minor only adds things, a new major changes what is
 * there: every 1.x is read (a newer minor with a warning), another major is refused.
 *
 * What is written: 1.0, so that apps not updated yet read the file, and 1.1 when a unit has `needs`, an `expect` checks
 * how a widget looks, or the script has languages, sizes, texts of the app ([formatFor]).
 */
export const FORMAT = '1.0';

/** The newest format this version reads and writes – same as `kBistFormat` in the Dart model */
export const NEWEST_FORMAT = '1.1';

/** The version to write in [json]: the lowest one that has everything it uses */
export function formatFor(json: unknown): string {
  const uses = (u: unknown): boolean => !!u && typeof u === 'object' && ((u as Json).needs != null || (u as Json).sizes != null || (u as Json).locales != null || (u as Json).texts != null || ['pre', 'units', 'after'].some((k) => Array.isArray((u as Json)[k]) && ((u as Json)[k] as unknown[]).some(uses)));
  return uses(json) || usesNewStep(json) ? NEWEST_FORMAT : FORMAT;
}

/** Conditions of expect / notExpect on how a widget looks – same as `kLookKeys` in the Dart model */
export const LOOK_KEYS = ['color', 'background', 'contrast', 'font', 'fontSize', 'fontWeight', 'width', 'height', 'minWidth', 'minHeight', 'minGap', 'gapTo', 'clipped', 'ellipsis', 'keyboard', 'aboveKeyboard'];

/** Commands only format 1.1 has */
const NEW_COMMANDS = ['toBackground', 'touchDown', 'touchMove', 'touchUp', 'if', 'compare', 'and', 'or', 'not'];

/** A step only format 1.1 has: a look condition, one of `NEW_COMMANDS`, a `mockApi` turned off */
function usesNewStep(v: unknown): boolean {
  if (Array.isArray(v)) return v.some(usesNewStep);
  if (!v || typeof v !== 'object') return false;
  const o = v as Record<string, unknown>;
  if (typeof o.cmd === 'string' && o.cmd.endsWith('xpect') && LOOK_KEYS.some((k) => o[k] != null)) return true;
  if (NEW_COMMANDS.includes(o.cmd as string) || (o.cmd === 'mockApi' && o.enable === false)) return true;
  return ['steps', 'else', 'pre', 'after', 'onError', 'condition', 'conditions', 'units'].some((k) => usesNewStep(o[k]));
}

/** `schema` of files written before `"bist"` (the same format as 1.0) – still read, never written */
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

/** How `label` / `value` is compared: exact (default), contains, regular expression */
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
  label?: string;
  /** The widget's `Key` (`ValueKey('login.submit')`); without `label`, `match: 'contains'` / `'regex'` compares the Key too (`lab-job-`, `^lab-job-\\d+$`) */
  id?: string;
  /** Widget kind */
  type?: WidgetType;
  /** Icon of an icon-only button: Material icon name (`add`, `logout`, …) or image / SVG icon file name (`ic_save.svg` → `save`) */
  icon?: string;
  /** Only search on the screen with this route */
  route?: string;
  /** Only search inside the element with this Key (its subtree), or the closest block (card, list row, dialog) around this text */
  inside?: string;
  /** How `label` (without `label`: `id`; and expect's `value`) is compared: `exact` (default), `contains`, `regex` regular expression */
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
  /** Colour of its text (or icon), `#RRGGBB`. Look conditions compare with the design: take the numbers from there, not from the code */
  color?: string;
  /** Colour behind its text, `#RRGGBB` */
  background?: string;
  /** Contrast between text and background is at least this (WCAG: 4.5 for text, 3 for large text and icons) */
  contrast?: number;
  /** Font family */
  font?: string;
  /** Font size, before the phone's text size setting */
  fontSize?: number;
  /** Font weight, 100..900 */
  fontWeight?: number;
  /** Width in logical pixels (± 0.5) */
  width?: number;
  /** Height in logical pixels (± 0.5) */
  height?: number;
  /** Width is at least this */
  minWidth?: number;
  /** Height is at least this (48: easy to tap) */
  minHeight?: number;
  /** At least this far from the widget `gapTo`; one inside the other: the padding */
  minGap?: number;
  /** Id of the widget `minGap` is measured to */
  gapTo?: string;
  /** `false`: no text in it is cut in the middle (box too low or narrow, edge of the screen) */
  clipped?: boolean;
  /** `false`: no text in it is shortened with "…" */
  ellipsis?: boolean;
  /** The on-screen keyboard is open / closed; the page is checked as it is, without scrolling or closing the keyboard */
  keyboard?: boolean;
  /** With the keyboard open, the whole widget is above it; checked without scrolling or closing the keyboard */
  aboveKeyboard?: boolean;
}

/** Properties shared by every node in the tree */
export interface UnitProps {
  name: string;
  /** For calling it again (`runTest(id)`) and running it alone (`BIST_RUN_IDS=<id>`); unique across all files */
  id?: string;
  /**
   * `false`: stays in the .bist file but is left out of the app's .json, with everything in it (a test being written, a
   * backup). Missing = exported. The .json never has this field.
   */
  export?: boolean;
  /** Values the steps use as `{{data.<key>}}`, merged script → suite → case (the nearest wins). No passwords / codes: use tc() */
  data?: Record<string, unknown>;
  /** Case that can't be automated (the reason) – result is "Needs tester" */
  manual?: string;
  /** Creates / changes data – only runs on non-Production servers */
  writes?: boolean;
  /**
   * Language the steps are written for (`vi`, `en-US`): the app switches to it before the first step (before a suite's
   * `pre`) and back after (`BistProvider.switchLocale`). Children of a suite use it. Steps that find by `label` only need one.
   */
  locale?: string;
  /** Screen sizes it is for (`['desktop']`, names of the script's `sizes`); "Not applicable" in the others. Children of a suite use it. */
  sizes?: string[];
  /** Labels: ids of the test cases it covers in a case store (`DN-001`) or groups (`smoke`); run with `BIST_RUN_TAGS` */
  tags?: string[];
  /**
   * Ids of the units this one relies on, placed earlier in the same script. One of them did not pass: this one is
   * "Blocked" instead of failing too. Running this one alone runs them first.
   */
  needs?: string[];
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
  /** `false`: this file gives no .json */
  export?: boolean;
  /** Apps it is written for: `{ 'android:com.example.app': '1.107.0' }` – `<platform>:<package>` → version name ('' = any). Another app: "Not applicable"; another version: a warning. */
  appIds?: Record<string, string>;
  /** Who published it, when (`2026-12-14`); when it was made / last saved (filled by BIST Editor) */
  publish?: string;
  publishDate?: string;
  createDate?: string;
  lastModify?: string;
  writes?: boolean;
  /** Language it is written for: the first one it runs in */
  locale?: string;
  /** Languages a full run covers, [locale] among them */
  locales?: string[];
  /** Screen sizes a full run covers, the first one before the others: `phone`, `tablet`, `desktop`, or its own `fold=344x882` */
  sizes?: string[];
  /** Text of the app the steps read as `{{arb.<key>}}`, in each language: filled when the .json is made ([withTexts]) */
  texts?: Record<string, Record<string, string>>;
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
const FIND_KEYS = ['label', 'id', 'type', 'icon', 'route', 'inside', 'match'];
const FIELD_STATE = ['enabled', 'value', 'focused', 'obscured', 'maxLength', 'count', 'checked', 'selected', ...LOOK_KEYS];
const RESERVED_VARS = ['now', 'date', 'tc', 'i', 'data', 'env', 'arb'];
const STRING_KEYS = [
  'label', 'id', 'icon', 'route', 'inside', 'note', 'value', 'script', 'path', 'name', 'tag', 'start', 'end',
  'chars', 'format', 'url', 'key', 'message', 'yes', 'no', 'initial', 'hint', 'api',
];

/** Secret-looking keys / paths – getEnv, getLog refuse them */
export const SECRET_PATTERN = /token|password|passwd|secret|crypto|apikey|api_key|private|cookie|authorization|header|credential|mat_?khau/i;

/** Placeholders replaced at run time: `{{tc:group.field}}`, `{{env:key}}`, `{{data.key}}`, `{{arb.key}}`, `{{date:+1}}` (`dd/MM/yyyy`; other format: `{{date:+1|d}}`, `{{date|dd-MM-yyyy}}`), `{{now}}`, `{{i}}`, `{{variable}}` */
export const VALUE_PATTERN = /\{\{(tc:[^{}]+|env:[^{}]+|arb\.[^{}]+|data\.[A-Za-z0-9_.\-]+|date(?::[+-](?:\d+|[A-Za-z_][A-Za-z0-9_]*))?(?:\|[dMy/.\- ]+)?|[A-Za-z_][A-Za-z0-9_]*)\}\}/g;

const FIELDS: Record<string, { main: string[]; extra: string[]; find: boolean }> = {
  // tap, input
  tap: { main: [], extra: [], find: true },
  tapLong: { main: [], extra: [], find: true },
  tapDouble: { main: [], extra: [], find: true },
  hover: { main: [], extra: [], find: true },
  touchDown: { main: [], extra: [], find: true },
  touchMove: { main: [], extra: ['dx', 'dy'], find: true },
  touchUp: { main: [], extra: [], find: false },
  input: { main: ['value'], extra: [], find: true },
  inputDate: { main: ['value'], extra: [], find: true },
  inputDateRange: { main: ['start', 'end'], extra: [], find: true },
  pickFile: { main: ['url'], extra: ['name'], find: false },
  // check
  expect: { main: [], extra: FIELD_STATE, find: true },
  notExpect: { main: [], extra: FIELD_STATE, find: true },
  compare: { main: ['left', 'op', 'right'], extra: [], find: false },
  and: { main: ['conditions'], extra: [], find: false },
  or: { main: ['conditions'], extra: [], find: false },
  not: { main: ['condition'], extra: [], find: false },
  // navigate, scroll, wait
  back: { main: [], extra: [], find: false },
  swipe: { main: ['direction'], extra: [], find: true },
  wait: { main: ['ms'], extra: [], find: false },
  toBackground: { main: ['ms'], extra: [], find: false },
  runTest: { main: ['script'], extra: [], find: false },
  // loops, generated data
  loop: { main: ['from', 'to', 'steps'], extra: [], find: false },
  loopWhile: { main: ['condition', 'steps'], extra: ['max'], find: false },
  if: { main: ['condition', 'steps'], extra: ['else'], find: false },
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
  mockApi: { main: ['api'], extra: ['status', 'body', 'delay', 'times', 'method', 'keep', 'enable'], find: false },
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

function validateLook(st: Json, p: string, e: string[]): void {
  const num = (v: unknown): v is number => typeof v === 'number' && Number.isFinite(v);
  for (const k of ['color', 'background']) {
    const v = st[k];
    if (v != null && !(typeof v === 'string' && (v.includes('{{') || /^#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/.test(v)))) e.push(`${p}: ${k} must be a colour like "#1A73E8"`);
  }
  for (const k of ['font', 'gapTo']) if (st[k] != null && (typeof st[k] !== 'string' || st[k] === '')) e.push(`${p}: ${k} must be a string that is not empty`);
  for (const k of ['fontSize', 'width', 'height', 'minWidth', 'minHeight', 'minGap']) {
    const v = st[k];
    if (v != null && !(num(v) && v >= 0)) e.push(`${p}: ${k} must be a number ≥ 0`);
  }
  for (const k of ['clipped', 'ellipsis', 'keyboard', 'aboveKeyboard']) if (st[k] != null && typeof st[k] !== 'boolean') e.push(`${p}: ${k} must be true / false`);
  if (st.aboveKeyboard === true && st.keyboard === false) e.push(`${p}: aboveKeyboard needs the keyboard open`);
  if (st.contrast != null && !(num(st.contrast) && st.contrast >= 1 && st.contrast <= 21)) e.push(`${p}: contrast must be 1..21, e.g. 4.5`);
  if (st.fontWeight != null && !(isInt(st.fontWeight) && st.fontWeight >= 100 && st.fontWeight <= 900)) e.push(`${p}: fontWeight must be 100..900`);
  if ((st.minGap == null) !== (st.gapTo == null)) e.push(`${p}: minGap and gapTo go together (gapTo: the id of the other widget)`);
}

/** Operators of the command `compare` – same as `kCompareOps` in the Dart model */
export const COMPARE_OPS = ['==', '!=', '>', '>=', '<', '<='];
const CONDITIONS = ['expect', 'notExpect', 'compare', 'and', 'or', 'not'];
const isCondition = (c: unknown) => !!c && typeof c === 'object' && CONDITIONS.includes((c as Json).cmd as string);

function validateCompare(st: Json, p: string, e: string[]): void {
  const op = st.op as string, known = COMPARE_OPS.includes(op);
  if (st.op != null && !known) e.push(`${p}: op must be ${COMPARE_OPS.join(' | ')}`);
  for (const k of ['left', 'right']) {
    const v = st[k];
    if (v === undefined || v === null) continue;
    if (!['string', 'number', 'boolean'].includes(typeof v)) e.push(`${p}: ${k} must be a text, a number or true | false`);
    else if (known && (op === '==' || op === '!=') && typeof st[k === 'left' ? 'right' : 'left'] === 'boolean' && typeof v !== 'boolean' && !(typeof v === 'string' && (v.includes('{{') || /^\s*(true|false)?\s*$/i.test(v)))) e.push(`${p}: "${v}" is not true or false`);
    else if (known && op !== '==' && op !== '!=' && typeof v !== 'number' && !(typeof v === 'string' && (v.includes('{{') || /^[+-]?\d+(\.\d+)?$/.test(v.trim())))) e.push(`${p}: ${op} compares numbers, ${k} "${v}" is not one`);
  }
}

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
  const hasTarget = ['label', 'id', 'icon', 'type'].some((k) => st[k] != null);
  if (['tap', 'tapLong', 'tapDouble', 'hover', 'touchDown'].includes(cmd) && !hasTarget) e.push(`${p}: ${cmd} needs at least one of label, id, icon, type`);
  if (cmd === 'touchMove') {
    for (const k of ['dx', 'dy']) if (st[k] != null && typeof st[k] !== 'number') e.push(`${p}: ${k} must be a number of logical pixels`);
    if (hasTarget === (st.dx != null || st.dy != null)) e.push(`${p}: touchMove needs either a widget to leave (label, id, icon, type) or a distance (dx, dy)`);
  }
  if ((cmd === 'expect' || cmd === 'notExpect') && !hasTarget && st.route == null) e.push(`${p}: ${cmd} needs at least one of ${FIND_KEYS.join(', ')}`);
  for (const k of FIELD_STATE) {
    if (cmd.endsWith('xpect') && st[k] != null && !hasTarget) e.push(`${p}: ${k} needs a widget to check (label, id, icon, type)`);
  }
  for (const k of ['focused', 'obscured', 'enabled', 'shot', 'checked', 'selected', 'on', 'keep', 'enable']) if (st[k] != null && typeof st[k] !== 'boolean') e.push(`${p}: ${k} must be true | false`);
  if (cmd.endsWith('xpect')) validateLook(st, p, e);
  if (st.match != null) {
    if (!Object.values(TextMatch).includes(st.match as TextMatch)) e.push(`${p}: match must be ${Object.values(TextMatch).join(' | ')}`);
    if (st.label == null && st.value == null && st.route == null && st.id == null) e.push(`${p}: match needs label, id, value or route`);
    if (st.match === 'regex') {
      for (const k of ['label', 'value', 'route', ...(st.label == null ? ['id'] : [])]) {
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
  if ((cmd === 'wait' || cmd === 'toBackground') && !(isInt(st.ms) && st.ms >= 0)) e.push(`${p}: ${cmd} needs a number of ms ≥ 0`);
  if (cmd === 'compare') validateCompare(st, p, e);
  if (cmd === 'and' || cmd === 'or') {
    const list = st.conditions;
    if (!Array.isArray(list) || list.length < 2 || !list.every(isCondition)) e.push(`${p}: ${cmd} needs at least 2 conditions: expect(...), notExpect(...), compare(...), and([...]), or([...]) or not(...)`);
    else list.forEach((c, j) => validateStep(c, `${p} conditions[${j + 1}]`, true, e));
  }
  if (cmd === 'if' && st.else != null) {
    if (!Array.isArray(st.else) || !st.else.length) e.push(`${p}: else must be a list with at least 1 action`);
    else st.else.forEach((s, j) => validateStep(s, `${p} else[${j + 1}]`, false, e));
  }
  if (cmd === 'loop' || cmd === 'loopWhile' || cmd === 'if') {
    const steps = st.steps;
    if (!Array.isArray(steps) || !steps.length) e.push(`${p}: ${cmd} needs steps (at least 1 action)`);
    else steps.forEach((s, j) => validateStep(s, `${p} steps[${j + 1}]`, false, e));
  }
  if (cmd === 'loopWhile' || cmd === 'if' || cmd === 'not') {
    const c = st.condition as Json | undefined;
    if (!isCondition(c)) e.push(`${p}: ${cmd} needs a condition: expect(...), notExpect(...), compare(...), and([...]), or([...]) or not(...)`);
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
export const DATA_KEY = /^[A-Za-z_][A-Za-z0-9_]*$/;

/** Language code of `locale`: `vi`, `en`, `en-US`, `zh-Hant-TW` (`_` is accepted for `-`) */
export const LOCALE = /^[A-Za-z]{2,3}([-_][A-Za-z0-9]{2,8})*$/;

const nameRule = (name: string) => `name "${name}" may only contain letters without accents, digits and _, and must not start with a digit`;

function validateData(data: unknown, where: string, e: string[]): void {
  if (data == null) return;
  if (typeof data !== 'object' || Array.isArray(data)) return void e.push(`${where}: data must be an object, e.g. {"customer": "BIST shop"}`);
  const look = (v: unknown): void => {
    if (Array.isArray(v)) return v.forEach(look);
    if (!v || typeof v !== 'object') return;
    for (const [k, x] of Object.entries(v)) {
      if (!DATA_KEY.test(k)) e.push(`${where}: data ${nameRule(k)}`);
      look(x);
    }
  };
  look(data);
}

/** Screen sizes every script can use – same as `kBistSizes` in the Dart model */
export const BIST_SIZES: Record<string, [number, number]> = { phone: [390, 844], tablet: [820, 1180], desktop: [1280, 800] };
/** `fold=344x882` → its name and size; `phone` → the size it has here; null: not a size */
export function bistSize(v: unknown): { name: string; width: number; height: number } | null {
  const m = typeof v === 'string' ? /^([A-Za-z_][A-Za-z0-9_]*)(?:=(\d{2,4})x(\d{2,4}))?$/.exec(v) : null;
  const own = m && (m[2] ? [+m[2], +m[3]] : BIST_SIZES[m[1]]);
  return own ? { name: m![1], width: own[0], height: own[1] } : null;
}
const sameLocale = (a: string, b: string) => a.replace(/_/g, '-').toLowerCase() === b.replace(/_/g, '-').toLowerCase();

/** `sizes` of a unit: names of those of the script ([known]) */
function validateSizes(c: Json, where: string, e: string[], known?: string[]): void {
  const v = c.sizes;
  if (v == null) return;
  if (c.type !== 'script' && !known) { if (!Array.isArray(v) || !v.length || v.some((x) => typeof x !== 'string' || !DATA_KEY.test(x))) e.push(`${where}: sizes must be a list like ['phone', 'desktop']`); return; }
  if (!Array.isArray(v) || !v.length) return void e.push(`${where}: sizes must be a list like ['phone', 'desktop']`);
  const seen = new Set<string>();
  for (const x of v) {
    const name = typeof x === 'string' ? x.split('=')[0] : '';
    if (known ? !known.includes(x as string) : !bistSize(x)) e.push(`${where}: size "${x}" ${known ? `is not one of the script: ${known.join(', ')}` : `must be ${Object.keys(BIST_SIZES).join(', ')}, or its own like fold=344x882`}`);
    if (seen.has(name)) e.push(`${where}: size "${name}" is given twice`);
    seen.add(name);
  }
}

/** Fields every node has (the root script too) */
function validateCommon(c: Json, where: string, e: string[]): void {
  if (c.export != null && typeof c.export !== 'boolean') e.push(`${where}: export must be true | false`);
  if (c.manual != null && typeof c.manual !== 'string') e.push(`${where}: manual must be a string (the reason)`);
  if (c.writes != null && typeof c.writes !== 'boolean') e.push(`${where}: writes must be true | false`);
  if (c.locale != null && (typeof c.locale !== 'string' || !LOCALE.test(c.locale))) e.push(`${where}: locale must be a language code like vi, en or en-US`);
  if (c.tags != null && (!Array.isArray(c.tags) || c.tags.some((t: unknown) => typeof t !== 'string' || !/^[^\s,]+$/.test(t)))) {
    e.push(`${where}: tags must be a list of words without spaces or commas`);
  }
  if (c.needs != null && c.type !== 'script' && (!Array.isArray(c.needs) || c.needs.some((n: unknown) => typeof n !== 'string' || !n))) e.push(`${where}: needs must be a list of ids`);
  validateData(c.data, where, e);
}

/** `needs` of the units of a script: each id is a unit that ends before this one starts (so there is no loop) */
function validateNeeds(script: Json, ids: Set<string>, e: string[]): void {
  const ended = new Set<string>(), offs = new Set<string>();
  const visit = (raw: unknown, p: string, above: unknown[], setup: boolean, off: boolean) => {
    if (!raw || typeof raw !== 'object') return;
    const u = raw as Json, where = typeof u.name === 'string' ? `${p} "${u.name}"` : p;
    off ||= isOff(u);
    if (off && typeof u.id === 'string') offs.add(u.id);
    if (setup && u.needs != null && !off) e.push(`${where}: needs only works in units, not in the pre / after of the script`);
    if (!setup && !off && Array.isArray(u.needs)) for (const n of u.needs) {
      if (typeof n !== 'string' || ended.has(n)) continue;
      e.push(`${where}: needs "${n}": ${n === u.id ? 'a unit can not need itself' : above.includes(n) ? 'the group it is in'
        : offs.has(n) ? 'is left out of the app\'s JSON (export: false)' : ids.has(n) ? 'must be a unit placed before this one in units' : 'no unit with this id in the script'}`);
    }
    if (Array.isArray(u.units)) u.units.forEach((x, i) => visit(x, `${p}.${i + 1}`, [...above, u.id], setup, off));
    if (!setup && !off && typeof u.id === 'string') ended.add(u.id);
  };
  for (const k of ['units', 'pre', 'after']) if (Array.isArray(script[k])) (script[k] as unknown[]).forEach((u, i) => visit(u, k === 'units' ? `${i + 1}` : `${k}${i + 1}`, [], k !== 'units', false));
}

/** Left out of the app's .json, with everything in it (`export: false`) */
export const isOff = (u: unknown): boolean => !!u && typeof u === 'object' && (u as Json).export === false;

/**
 * The script as it goes into the app's .json: without the items that have `export: false`, the suites that hold nothing else,
 * and the field itself. null: nothing is left to export.
 */
export function bistForApp(json: Json): Json | null {
  const unit = (u: unknown): unknown => {
    if (!u || typeof u !== 'object' || Array.isArray(u)) return u;
    if (isOff(u)) return null;
    const { export: _on, ...o } = u as Json;
    const lists = o.type === 'script' ? ['pre', 'units', 'after'] : ['units'];
    for (const k of lists) {
      const l = o[k];
      if (!Array.isArray(l) || !l.length) continue;
      const kept = l.map(unit).filter((x) => x !== null);
      if (k === 'units' && !kept.length) return null;
      if (kept.length) o[k] = kept; else delete o[k];
    }
    return o;
  };
  return unit(json) as Json | null;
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
  if (!old) for (const k of ['minVersion', 'maxVersion']) if (c[k] != null) e.push(`${where}: ${k} was removed – put the app version in the script appIds, a condition in a pre unit`);
  const allowed = ['type', 'id', 'name', 'export', 'manual', 'writes', 'locale', 'sizes', 'tags', ...(root ? [] : ['needs']), 'data', 'pre', 'after', ...(root ? ['schema'] : []), c.type === 'case' ? 'steps' : 'units'];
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
    else units.forEach((x, i) => isOff(x) || validateCase(x, `${p}.${i + 1}`.replace('Root.', ''), ids, e, false, old));
  }
}

const SCRIPT_KEYS = ['bist', 'schema', 'type', 'id', 'name', 'export', 'appIds', 'publish', 'publishDate', 'createDate', 'lastModify', 'writes', 'locale', 'locales', 'sizes', 'texts', 'tags', 'data', 'settings', 'pre', 'after', 'units'];
const isDate = (v: unknown) => typeof v === 'string' && /^\d{4}-\d{2}-\d{2}([T ]\d{2}:\d{2}(:\d{2}(\.\d+)?)?(Z|[+-]\d{2}:?\d{2})?)?$/.test(v);

function validateSetting(raw: unknown, p: string, seen: Set<string>, e: string[]): void {
  if (raw === null || typeof raw !== 'object' || Array.isArray(raw)) return void e.push(`${p}: must be an object {"id", "label", "type", "default"}`);
  const s = raw as Json;
  for (const k of Object.keys(s)) if (!['id', 'label', 'type', 'default', 'options', 'hint'].includes(k)) e.push(`${p}: unknown field "${k}"`);
  if (typeof s.id !== 'string' || !DATA_KEY.test(s.id)) e.push(typeof s.id === 'string' ? `${p}: ${nameRule(s.id)}` : `${p}: id is missing`);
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
    if (k === 'minVersion' || k === 'maxVersion') e.push(`${where}: ${k} was removed – put the app version in appIds, a condition in a pre unit`);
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
      if (isOff(u)) return;
      if (u && typeof u === 'object' && (u as Json).cmd != null) return void e.push(`${where}: ${key}[${i + 1}] is an action – the pre / after of a script are units, e.g. a BistCase with steps`);
      validateCase(u, num(i), ids, e);
    });
  };
  units('pre', (i) => `pre${i + 1}`);
  units('units', (i) => `${i + 1}`, true);
  units('after', (i) => `after${i + 1}`);
  validateNeeds(c, ids, e);
  validateSizes(c, where, e);
  const known = Array.isArray(c.sizes) ? c.sizes.map((x) => String(x).split('=')[0]) : undefined;
  const look = (u: unknown, p: string) => {
    if (!u || typeof u !== 'object' || isOff(u)) return;
    validateSizes(u as Json, typeof (u as Json).name === 'string' ? `${p} "${(u as Json).name}"` : p, e, known);
    if (Array.isArray((u as Json).units)) ((u as Json).units as unknown[]).forEach((x, i) => look(x, `${p}.${i + 1}`));
  };
  for (const k of ['units', 'pre', 'after']) if (Array.isArray(c[k])) (c[k] as unknown[]).forEach((u, i) => look(u, k === 'units' ? `${i + 1}` : `${k}${i + 1}`));
  if (c.locales != null) {
    const l = c.locales;
    if (!Array.isArray(l) || !l.length || l.some((x) => typeof x !== 'string' || !LOCALE.test(x))) e.push(`${where}: locales must be a list of language codes like ['vi', 'en']`);
    else {
      l.forEach((x, i) => { if (l.findIndex((y) => sameLocale(x as string, y as string)) !== i) e.push(`${where}: locales has "${x}" twice`); });
      if (typeof c.locale !== 'string') e.push(`${where}: locales needs locale, the language it runs in first`);
      else if (!l.some((x) => sameLocale(x as string, c.locale as string))) e.push(`${where}: locale "${c.locale}" is not in locales`);
    }
  }
  if (c.texts != null) {
    const t = c.texts as Json;
    if (typeof t !== 'object' || Array.isArray(t) || Object.values(t).some((x) => !x || typeof x !== 'object' || Array.isArray(x) || Object.entries(x).some(([k, v]) => !LOCALE.test(k) || typeof v !== 'string'))) e.push(`${where}: texts must be an object {"close": {"en": "Close"}}`);
    else for (const [k, v] of Object.entries(t)) if (!Object.keys(v as Json).length) e.push(`${where}: arb.${k} has no text`);
  }
}

/** [major, minor] of a format version like `1.0`; null when it is not one */
function formatOf(v: unknown): [number, number] | null {
  const m = typeof v === 'string' ? /^(\d+)\.(\d+)$/.exec(v) : null;
  return m && [+m[1], +m[2]];
}
const OWN_FORMAT = formatOf(NEWEST_FORMAT)!;

/** The version of a script file made for a newer flutter_bist / BIST Editor (`format 2.0`, `schema 6`), else null */
export function newerFormat(json: Json): string | null {
  if (json.bist != null) { const v = formatOf(json.bist); return v && v[0] > OWN_FORMAT[0] ? `format ${json.bist}` : null; }
  return typeof json.schema === 'number' && json.schema > SCHEMA ? `schema ${json.schema}` : null;
}

/** What is wrong with the format version of a script file (root BistScript), null when it can be read */
export function formatError(json: Json): string | null {
  const newer = newerFormat(json);
  if (newer) return `needs a newer flutter_bist: BIST ${newer}, this one reads ${OWN_FORMAT[0]}.x`;
  if (json.bist == null) return json.schema === SCHEMA ? null : `"bist": "${FORMAT}" (the format version) is missing`;
  return formatOf(json.bist)?.[0] === OWN_FORMAT[0] ? null : `"bist" must be the format version, e.g. "${FORMAT}"`;
}

/** Validates a script file's JSON (new or old format), returns the list of errors. [fileName]: check the root id matches the file name. [forApp]: it is the app's .json, which has no `export` field. Items with `export: false` are not checked. Not errors: formatWarnings, localeWarnings. */
export function validate(json: Json, fileName?: string, forApp = false): string[] {
  const e: string[] = [];
  if (forApp) {
    const look = (u: unknown, p: string) => {
      if (!u || typeof u !== 'object') return;
      const c = u as Json;
      if (c.export !== undefined) e.push(`${p || 'Script'}${typeof c.name === 'string' ? ` "${c.name}"` : ''}: unknown field "export"`);
      for (const k of c.type === 'script' ? ['pre', 'units', 'after'] : ['units']) if (Array.isArray(c[k])) (c[k] as unknown[]).forEach((x, i) => look(x, k === 'units' ? (p ? `${p}.${i + 1}` : `${i + 1}`) : `${k}${i + 1}`));
    };
    look(json, '');
  }
  const old = json.type === 'suite' || json.type === 'sequence';
  if (old) { if (json.schema !== OLD_SCHEMA && json.schema !== SCHEMA) e.push(`schema must be ${OLD_SCHEMA} (the old format)`); }
  else if (json.type === 'script') { const error = formatError(json); if (error) e.push(error); }
  else e.push('the root must be a BistScript ("type": "script")');
  if (fileName) {
    const base = fileName.replace(/^.*[\\/]/, '').replace(/\.(dart|m?[jt]s|json|bist)$/, '');
    // A project is always project.bist: its .json has the name of the id
    if (base !== json.id && !isProjectFile(fileName)) e.push(`root id "${json.id}" differs from the file name "${base}"`);
  }
  if (old) validateCase(json, 'Root', new Set(), e, true, true);
  else if (json.type === 'script') validateScript(json, new Set(), e);
  else if (json.type === 'case') validateCase(json, 'Root', new Set(), e, false, true);
  return e;
}

const PASSWORD_FIELD = /pass|mat[-_ ]?khau|secret|(^|[^a-z])pin([^a-z]|$)/i;
/** A step that types a password written in the script (not one read with env / tc / data) */
function typesPassword(st: Json): boolean {
  if (st.cmd !== 'input' || typeof st.value !== 'string' || !st.value.trim() || st.value.includes('{{')) return false;
  const field = [st.id, st.label].filter((x) => typeof x === 'string').join(' ');
  return st.obscured === true || PASSWORD_FIELD.test(field.normalize('NFD').replace(/[\u0300-\u036f]/g, ''));
}
/** Warnings that do not stop a script (besides localeWarnings): old format, minVersion / maxVersion ignored, data keys that look secret, passwords typed */
export function formatWarnings(json: Json): string[] {
  const w: string[] = [];
  if (json.type !== 'script') w.push(`old format (root ${json.type === 'sequence' ? 'BistSequence' : 'BistSuite'}, schema ${json.schema}): convert it with \`dart run flutter_bist:migrate <file>\` or open it in BIST Editor and save`);
  const format = formatOf(json.bist);
  if (format && format[0] === OWN_FORMAT[0] && format[1] > OWN_FORMAT[1]) w.push(`BIST format ${json.bist} is newer than ${NEWEST_FORMAT}, the one this version knows: what it does not know is reported as an error`);
  const visit = (u: unknown, p: string) => {
    if (!u || typeof u !== 'object' || (p && isOff(u))) return;
    const c = u as Json;
    const where = [p, typeof c.name === 'string' ? `"${c.name}"` : ''].filter(Boolean).join(' ');
    for (const k of ['minVersion', 'maxVersion']) if (c[k] != null) w.push(`${where}: ${k} ignored (removed) – put the app version in appIds, a condition in a pre unit`);
    if (c.data && typeof c.data === 'object') for (const k of Object.keys(c.data)) if (SECRET_PATTERN.test(k)) w.push(`${where}: data "${k}" looks secret – data is plain text, give passwords / codes with tc()`);
    const steps = (x: unknown): number => (Array.isArray(x) ? x.reduce((a, y) => a + steps(y), 0) : x && typeof x === 'object' && !(x as Json).units ? (typesPassword(x as Json) ? 1 : 0) + Object.values(x).reduce((a: number, y) => a + (y && typeof y === 'object' ? steps(y) : 0), 0) : 0);
    const typed = c.type === 'script' || Array.isArray(c.units) ? 0 : steps([c.pre, c.steps, c.after]);
    if (typed) w.push(`${where}: ${typed} step${typed > 1 ? 's type' : ' types'} a password written in the script – read it with env.<name>`);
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
 * A script file's JSON in the new format, with `"bist": "1.0"` instead of `schema` at the root; the old format (root BistSuite / BistSequence, schema 4)
 * as a `"type": "script"` root with the same id and name, minVersion / maxVersion removed. A root with pre / after actions
 * (run around EACH child), manual, or a sequence becomes the one unit of the script (its tests are numbered 1.x – ids stay).
 * Same as `migrateScriptJson` of the Dart model.
 */
export function migrate(json: Json): Json {
  if (json.type === 'script') {
    if (formatError(json)) return { ...json };
    const { bist: _bist, schema: _schema, ...rest } = json;
    return { bist: formatFor(rest), ...rest };
  }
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
  const out: Json = { bist: formatFor(root), type: 'script' };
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
  const t = s.label;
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
      actions(st.else, where, `${n}.else`);
      if (st.condition && typeof st.condition === 'object') actions([st.condition], where, `${n}.c`);
      actions(st.conditions, where, `${n}.c`);
    });
  };
  const visit = (u: Json, p: string, hasLocale: boolean) => {
    if (p && isOff(u)) return;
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
  const more = ((json.locales as string[] | undefined) ?? []).filter((l) => typeof json.locale !== 'string' || !sameLocale(l, json.locale));
  if (more.length) {
    const fixed: string[] = [];
    const look = (u: Json) => {
      if (isOff(u) || typeof u.locale === 'string') return;
      for (const steps of stepLists({ units: [{ ...u, units: undefined }] })) for (const s of steps) if (findsByText(s)) fixed.push(s.label as string);
      if (Array.isArray(u.units)) (u.units as Json[]).forEach(look);
    };
    for (const u of (json.units as Json[] | undefined) ?? []) if (u.id === `${json.id}.screens`) look(u);
    if (fixed.length) w.push(`${fixed.length} steps of screens find by a text written in ${json.locale}, not found in ${more.join(', ')} – use arb.<key> or id: ${[...new Set(fixed)].slice(0, 3).map((x) => `"${x}"`).join(', ')}${new Set(fixed).size > 3 ? '…' : ''}`);
  }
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
      actions(a.else as unknown[]);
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
    if (v === undefined || v === null || (v === false && (k === 'shot' || k === 'keep')) || (v === true && k === 'enable') || (k === 'onError' && Array.isArray(v) && !v.length)) continue;
    json[k] = v;
  }
  const e: string[] = [];
  validateStep(json, cmd, false, e);
  if (e.length) throw new Error(e.join('\n'));
  return Object.freeze(json) as BistAction;
}

const find = (f: Find = {}) => ({ label: f.label, id: f.id, type: f.type, icon: f.icon, route: f.route, inside: f.inside, match: f.match === 'exact' ? undefined : f.match });
const opt = (o: Opt = {}) => ({ timeout: o.timeout, note: o.note, shot: o.shot, onError: o.onError });
const state = (s: FieldState = {}) => ({ enabled: s.enabled, value: s.value, focused: s.focused, obscured: s.obscured, maxLength: s.maxLength, count: s.count, checked: s.checked, selected: s.selected, ...Object.fromEntries(LOOK_KEYS.map((k) => [k, s[k as keyof FieldState]])) });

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
/** Puts a finger on the widget and keeps it there, until touchUp */
export const touchDown = (f: Find & Opt) => build('touchDown', { ...find(f), ...opt(f) });
/** Moves the finger of touchDown: off the widget found, or by dx / dy logical pixels (negative: left / up) */
export const touchMove = (f: Find & Opt & { dx?: number; dy?: number }) => build('touchMove', { dx: f.dx, dy: f.dy, ...find(f), ...opt(f) });
/** Lifts the finger of touchDown */
export const touchUp = (o: Omit<Opt, 'timeout'> = {}) => build('touchUp', opt(o));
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
/** Sends the app to the background for ms milliseconds, then brings it back (lifecycle states only: the system does not suspend it) */
export const toBackground = (ms: number, o: { note?: string; shot?: boolean } = {}) => build('toBackground', { ms, ...opt(o) });
/** Runs the item with this id (a sub-script), then continues */
export const runTest = (script: string, o: { note?: string; onError?: BistAction[] } = {}) => build('runTest', { script, ...opt(o) });

// Loops, generated data
/** Repeats steps with {{i}} = from..to (at most 200 iterations) */
export const loop = (from: number, to: number, steps: BistAction[], o: { note?: string; onError?: BistAction[] } = {}) =>
  build('loop', { from, to, steps, ...opt(o) });
/** While the condition (expect / notExpect / compare / and / or) holds, runs steps; stops when it doesn't; fails after max iterations (default 20) */
export const loopWhile = (condition: BistAction, steps: BistAction[], o: { max?: number; note?: string; onError?: BistAction[] } = {}) =>
  build('loopWhile', { condition, steps, max: o.max, ...opt(o) });
/** Compares two values, each a text (with placeholders), a number or true / false; the condition of ifThen / loopWhile, or a step that fails when it is not true */
export const compare = (left: string | number | boolean, op: '==' | '!=' | '>' | '>=' | '<' | '<=', right: string | number | boolean, o: { note?: string; onError?: BistAction[] } = {}) =>
  build('compare', { left, op, right, ...opt(o) });
/** Holds when every condition does (.bist: `a && b`); the ones after the first that does not are not checked */
export const and = (conditions: BistAction[], o: { note?: string; onError?: BistAction[] } = {}) => build('and', { conditions, ...opt(o) });
/** Holds when one of the conditions does (.bist: `a || b`); the ones after it are not checked */
export const or = (conditions: BistAction[], o: { note?: string; onError?: BistAction[] } = {}) => build('or', { conditions, ...opt(o) });
/** Holds when the condition does not (.bist: `!a`) */
export const not = (condition: BistAction, o: { note?: string; onError?: BistAction[] } = {}) => build('not', { condition, ...opt(o) });
/** Runs steps when the condition (compare / expect / notExpect / and / or / not) holds, the steps of `else` when it does not; .bist: `if (env('user.name') == '') { … } else { … }` */
export const ifThen = (condition: BistAction, steps: BistAction[], o: { else?: BistAction[]; note?: string; onError?: BistAction[] } = {}) =>
  build('if', { condition, steps, else: o.else, ...opt(o) });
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
/** user.id, user.name, user.role, user.logged, app.id, app.name, app.version, env, server.name, server.url, route, locale, size, setting:<name>, values provided by the app (`Bist.instance.values`, `BistProvider.env`) → {{name}} */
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
export const mockApi = (api: string, o: { status?: number; body?: string | object; delay?: number; times?: number; method?: HttpMethod; keep?: boolean; enable?: boolean; note?: string } = {}) =>
  build('mockApi', { api, status: o.status, body: o.body == null || typeof o.body === 'string' ? o.body : JSON.stringify(o.body), delay: o.delay, times: o.times, method: o.method, keep: o.keep, enable: o.enable, note: o.note });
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
    ...(p.export === false && { export: false }),
    ...(p.manual != null && { manual: p.manual }),
    ...(p.writes && { writes: true }),
    ...(p.locale != null && { locale: p.locale }),
    ...(p.sizes?.length && { sizes: p.sizes }),
    ...(p.tags?.length && { tags: p.tags }),
    ...(p.needs?.length && { needs: p.needs }),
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
    ...(p.export === false && { export: false }),
    ...(p.appIds && Object.keys(p.appIds).length && { appIds: p.appIds }),
    ...(p.publish != null && { publish: p.publish }),
    ...(p.publishDate != null && { publishDate: p.publishDate }),
    ...(p.createDate != null && { createDate: p.createDate }),
    ...(p.lastModify != null && { lastModify: p.lastModify }),
    ...(p.writes && { writes: true }),
    ...(p.locale != null && { locale: p.locale }),
    ...(p.sizes?.length && { sizes: p.sizes }),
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

/** Script file JSON (root with bist); an old root BistSuite is converted (`migrate`) */
export const toRootJson = (root: BistScriptNode | BistSuiteNode): Json => migrate({ ...(root.type === 'script' ? { bist: FORMAT } : { schema: OLD_SCHEMA }), ...root } as Json);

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
// numbers, true / false / null, lists [ … ], maps { key: value } or { 'key': value }, names with dots (data.user.name, setting.account, env.user.name), // and /* */ comments, one-expression helper functions
// `name(a, b) => …;`, one call that says what the file holds – `script(…);`, `suite(…);`, `sequence(…);`, `test(…);`,
// `data(…);` or `setting(…);` – and, among steps, `if` / `else`, `switch`, `while` and `for` blocks (read as the commands
// if, loopWhile and loop). No variables, arithmetic, `$x` in strings, classes. A file without such a call holds functions only.
// A project is a folder: project.bist has script(…) without units, and every file of components, screens, workflows that
// holds a test, suite or sequence is in the tree by itself; data.bist and setting.bist hold the data and the settings.
// `parseBist` reads it straight into the script JSON (no eval), every problem with its line and column; `toBist` writes a
// script JSON back as a .bist file. The app only ever receives the JSON.
//
//   login(user, pass) => [
//     input(user, label: 'Username'),
//     input(pass, label: 'Password'),
//     tap('SIGN IN', type: WidgetType.button),
//   ];
//
//   suite('Login', id: 'login', units: [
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
  /** The problem is in this imported file (missing: in the text itself) – line / col / from / to are positions in it */
  file?: string;
  /** With [file]: the import of the text itself that leads to that file */
  at?: { line: number; col: number; from: number; to: number };
}

/** Reads another .bist file: its path (`/` separators, from the same folder as [BistReadOptions.file]) → text, null = no such file */
export type BistRead = (path: string) => string | null | undefined;
/** Where a .bist text is and how to read the files it imports (without [read], `import 'x.bist';` is an error) */
export interface BistReadOptions {
  file?: string;
  read?: BistRead;
  /** Every .bist file there is, paths like [file]: the files of a project are found with it */
  list?: () => Iterable<string>;
  /**
   * The texts of the app, for `arb.<key>`: read from its .arb files. The argument is the `texts:` of project.bist, a path
   * like `../../lib/l10n/app_{locale}.arb` ('' = found by itself). null: there are none here, then the keys are not checked.
   */
  texts?: (pattern: string) => BistTexts | null;
  /** The project file [file] belongs to (missing: [file] itself, when it is one): only the files of that project can be imported */
  project?: string;
}
/** `import 'x.bist' as loi;` */
export interface BistImport {
  /** Path of the file imported, resolved */
  file: string;
  as?: string;
  from: number;
  to: number;
}
/** One .bist file read together with the others */
export interface BistSource {
  /** Path of the file */
  file: string;
  text: string;
  /** Every function this file can call: its own ([BistHelper.file] = the file itself or missing), imported ones, `loi.name` */
  helpers: BistHelper[];
  imports: BistImport[];
  /** Only functions */
  library: boolean;
}

/** Path [target] written in the file [from] (`../chung.bist` in `a/b.bist` → `chung.bist`) */
export function bistResolve(from: string, target: string): string {
  const out: string[] = [];
  for (const p of [...from.replace(/\\/g, '/').split('/').slice(0, -1), ...target.replace(/\\/g, '/').split('/')]) {
    if (p === '' || p === '.') continue;
    if (p === '..' && out.length && out[out.length - 1] !== '..') out.pop(); else out.push(p);
  }
  return out.join('/');
}
/** What to write in an import of the file [from] to reach [target] */
export function bistRelative(from: string, target: string): string {
  const a = from.split('/').slice(0, -1), b = target.split('/');
  while (a.length && b.length > 1 && a[0] === b[0]) { a.shift(); b.shift(); }
  return [...a.map(() => '..'), ...b].join('/');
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

type ArgType = 'stepsMap' | 'scalar' | 'str' | 'int' | 'num' | 'bool' | 'steps' | 'step' | 'units' | 'map' | 'strMap' | 'strList' | 'setting' | 'settings' | 'since' | 'body' | 'any' | 'enum';

/** Type of each step parameter (the keys of FIELDS, FIND_KEYS, FIELD_STATE, OPT) */
const KEY_TYPES: Record<string, ArgType> = {
  label: 'str', id: 'str', type: 'enum', icon: 'str', route: 'str', inside: 'str', match: 'enum',
  timeout: 'int', note: 'str', shot: 'bool', onError: 'steps',
  enabled: 'bool', value: 'str', focused: 'bool', obscured: 'bool', maxLength: 'int', count: 'int', checked: 'bool', selected: 'bool',
  color: 'str', background: 'str', contrast: 'num', font: 'str', fontSize: 'num', fontWeight: 'int', width: 'num', height: 'num',
  minWidth: 'num', minHeight: 'num', minGap: 'num', gapTo: 'str', dx: 'num', dy: 'num',
  clipped: 'bool', ellipsis: 'bool', keyboard: 'bool', aboveKeyboard: 'bool',
  start: 'str', end: 'str', url: 'str', name: 'str', direction: 'enum', ms: 'int', script: 'str',
  from: 'int', to: 'int', steps: 'steps', else: 'steps', condition: 'step', conditions: 'steps', left: 'scalar', op: 'str', right: 'scalar', max: 'int', min: 'int', minLength: 'int', format: 'str', chars: 'str',
  tag: 'str', path: 'str', level: 'enum', key: 'str', message: 'str', yes: 'str', no: 'str', initial: 'str', hint: 'str',
  on: 'bool', since: 'since', api: 'str', status: 'int', body: 'body', delay: 'int', times: 'int', method: 'enum', keep: 'bool', enable: 'bool',
  mode: 'enum', budgetMs: 'num', maxSlowPercent: 'num', maxP90Ms: 'num',
};

const UNIT_ARGS: Record<string, ArgType> = { id: 'str', export: 'bool', manual: 'str', writes: 'bool', locale: 'str', sizes: 'strList', tags: 'strList', needs: 'strList', data: 'map', pre: 'steps', after: 'steps', group: 'str' };
const SCRIPT_ARGS: Record<string, ArgType> = {
  id: 'str', export: 'bool', appIds: 'strMap', publish: 'str', publishDate: 'str', createDate: 'str', lastModify: 'str', writes: 'bool', locale: 'str', locales: 'strList', sizes: 'strList', texts: 'str',
  tags: 'strList', order: 'strList', data: 'map', setting: 'settings', pre: 'units', after: 'units', units: 'units',
};
/** The calls that say what a file holds: one of them by itself, at the top level */
const FILE_CALLS = ['script', 'suite', 'sequence', 'test', 'data', 'setting'];
/** What a name with a dot reads: `data.user.name`, `setting.account`, `env.user.name` */
const VALUE_ROOTS = ['data', 'setting', 'env', 'arb'];
const VALUE_HELP: Record<string, string> = { data: 'a value of data.bist, or of the data of the test', setting: 'the value chosen before the run', env: 'about the app, the user, the server', arb: 'a text of the app, in the language it runs in' };
/** No function, parameter or `import … as` can be called this */
const RESERVED_NAMES = VALUE_ROOTS;
/** `data.user.name` as it is in the JSON; a setting is read there like data */
const valueText = (root: string, path: string) => (root === 'env' ? env(path) : dataValue(path));

/** Signature of a function a .bist file can call */
export interface BistSignature {
  /** Positional parameters, in order */
  pos: [string, ArgType][];
  /** A leading `label` may be given without its name: `tap('Save')` */
  text?: boolean;
  named: Record<string, ArgType>;
  /** Any other name is one of its own, with a value of this type: `data(user: 'alice')` */
  open?: ArgType;
  /** What the call makes */
  kind: 'step' | 'unit' | 'script' | 'setting' | 'value' | 'data' | 'settings';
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
  const unitOrder = ['type', 'id', 'name', 'export', 'manual', 'writes', 'locale', 'sizes', 'tags', 'needs', 'data', 'pre', 'after'];
  s.test = { pos: [['name', 'str']], named: { ...UNIT_ARGS, steps: 'steps' }, kind: 'unit', order: [...unitOrder, 'steps'] };
  s.suite = { pos: [['name', 'str']], named: { ...UNIT_ARGS, units: 'units' }, kind: 'unit', order: [...unitOrder, 'units'] };
  s.sequence = { ...s.suite };
  s.script = { pos: [['name', 'str']], named: SCRIPT_ARGS, kind: 'script', order: SCRIPT_KEYS };
  const setting = (pos: [string, ArgType][]): BistSignature => ({ pos: [['label', 'str'], ...pos], named: { hint: 'str' }, kind: 'setting', order: ['id', 'label', 'type', 'default', 'options', 'hint'] });
  s.text = setting([['default', 'str']]);
  s.bool = setting([['default', 'bool']]);
  s.choice = setting([['options', 'strList'], ['default', 'str']]);
  s.data = { pos: [], named: {}, open: 'any', kind: 'data', order: [] };
  s.setting = { pos: [], named: {}, open: 'setting', kind: 'settings', order: [] };
  s.tc = { pos: [['group', 'str'], ['field', 'str']], named: {}, kind: 'value', order: [] };
  return s;
})();

// ---- Ready-made test cases: testcase.ITA_0301(…), components.button(…) ----
// Same functions, parameters and steps as `Bist.testcase` / `Bist.components` of the Dart library (lib/src/testcase.dart, component.dart).
// Change both: test/fixtures/testcases.json holds what they make, and the tests of both sides compare with it.
// They are worked out here, when the file is read: the app gets plain steps and needs nothing new.

type LibArgs = Record<string, any>;
const libFind = (a: LibArgs): Find => ({ label: a.label, id: a.id, type: a.type, icon: a.icon, route: a.route, inside: a.inside, match: a.match });
/** The widget of an `expect` step: how to find it, and its timeout */
function libOf(step: Json): Find & { timeout?: number } {
  if (step.cmd !== 'expect' || Object.keys(step).some((k) => k !== 'cmd' && k !== 'timeout' && !FIND_KEYS.includes(k))) {
    throw new Error('give an expect(…) that only finds the widget (label, id, type, icon, route, inside, match) and timeout');
  }
  return { ...libFind(step), ...(step.timeout === undefined ? {} : { timeout: step.timeout as number }) };
}
const libShown = (step: Json, more: FieldState & Opt = {}) => expect({ ...libOf(step), ...more });
/** Its timeout is for the wait until it shows, not for this */
const libGone = (step: Json, more: Opt = {}) => notExpect({ ...libFind(libOf(step)), ...more });
const libUndo = (a: LibArgs): BistAction[] => a.undo ?? [back()];

interface LibCase { args: Record<string, ArgType>; need: string[]; run: (a: LibArgs, f: Find) => BistAction[]; noText?: boolean }
/** [spec]: 'name:type' with `!` when it must be given; the parameters that find the widget come first */
function libCase(spec: string, run: LibCase['run'], noText = false): LibCase {
  const args: Record<string, ArgType> = {}, need: string[] = [];
  for (const k of FIND_KEYS) if (!noText || (k !== 'label' && k !== 'match')) args[k] = KEY_TYPES[k];
  for (const x of spec.split(' ').filter(Boolean)) {
    const [k, t] = x.split(':');
    args[k] = t.replace('!', '') as ArgType;
    if (t.endsWith('!')) need.push(k);
  }
  return { args, need, run, noText };
}
/** The cases BIST does and checks by itself */
const AUTO_CASES: Record<string, LibCase> = {
  // Touch
  ITA_0101: libCase('shows:step undo:steps', (a, f) => [tap(f), ...(a.shows ? [libShown(a.shows, { note: 'The action ran' }), ...libUndo(a)] : [])]),
  ITA_0201: libCase('min:num', (a, f) => [expect({ ...f, minWidth: a.min ?? 44, minHeight: a.min ?? 44 })]),
  ITA_0301: libCase('shows:step! undo:steps', (a, f) => [touchDown(f), touchMove(f), touchUp(), wait(500), libGone(a.shows, { note: 'The action did not run' }), ...autoCase('ITA_0101', a, f)]),
  ITA_0302: libCase('shows:step! undo:steps', (a, f) => [
    touchDown(f), wait(200), libGone(a.shows, { note: 'The action waits for the finger to lift' }), touchUp(), libShown(a.shows, { note: 'The action ran' }), ...libUndo(a),
  ]),
  ITA_0303: libCase('unchanged:steps! dy:num', (a, f) => [touchDown(f), touchMove({ dy: a.dy ?? -120 }), touchUp(), wait(500), ...a.unchanged]),
  ITA_0501: libCase('unchanged:steps!', (a, f) => [expect({ ...f, enabled: false }), tap(f), wait(500), ...a.unchanged]),
  IDB_0301: libCase('shows:step! undo:steps', (a, f) => [tapDouble(f), libShown(a.shows, { count: 1 }), ...libUndo(a), libGone(a.shows, { note: 'It did not open twice' })]),
  IDB_0302: libCase('checked:bool!', (a, f) => [expect({ ...f, checked: a.checked }), tapDouble(f), expect({ ...f, checked: a.checked })]),
  // Text, colours, icons
  UTX_0101: libCase('label:str!', (_, f) => [expect(f)]),
  UTX_0105: libCase('', (_, f) => [expect(f), notExpect({ ...f, label: '\\b(null|undefined|NaN|\\w*Exception)\\b', match: 'regex' })], true),
  UTX_0201: libCase('', (_, f) => [expect({ ...f, clipped: false })]),
  UTX_0203: libCase('', (_, f) => [expect({ ...f, clipped: false, ellipsis: false })]),
  UTX_0302: libCase('placeholder:str!', (a, f) => [input('', f), expect({ ...f, label: a.placeholder, match: undefined, value: '' })]),
  UTY_0101: libCase('font:str fontSize:num fontWeight:int', (a, f) => [expect({ ...f, font: a.font, fontSize: a.fontSize, fontWeight: a.fontWeight })]),
  UCO_0101: libCase('color:str background:str', (a, f) => [expect({ ...f, color: a.color, background: a.background })]),
  UAC_0401: libCase('min:num', (a, f) => [expect({ ...f, contrast: a.min ?? 4.5 })]),
  UIC_0401: libCase('size:num color:str', (a, f) => [expect({ ...f, width: a.size, height: a.size, color: a.color })]),
  UIC_0504: libCase('min:num', (a, f) => [expect({ ...f, contrast: a.min ?? 3 })]),
  // Inputs, values
  IFC_0101: libCase('', (_, f) => [tap(f), expect({ ...f, focused: true })]),
  IIP_0101: libCase('value:str!', (a, f) => [input(a.value, f), expect({ ...f, value: a.value })]),
  IIP_0103: libCase('clear:step! value:str!', (a, f) => [input(a.value, f), a.clear, expect({ ...f, value: '' })]),
  IIP_0201: libCase('maxLength:int! char:str', (a, f) => {
    const full = (a.char ?? 'a').repeat(a.maxLength), more = (a.char ?? 'a').repeat(a.maxLength + 1);
    return [input(full, f), expect({ ...f, value: full }), input(more, f), expect({ ...f, value: full })];
  }),
  IIP_0501: libCase('value:str!', (a, f) => [input(a.value, f), expect({ label: a.value, inside: f.id ?? f.inside })]),
  IIP_0601: libCase('checked:bool!', (a, f) => [expect({ ...f, checked: a.checked }), tap(f), expect({ ...f, checked: !a.checked }), tap(f), expect({ ...f, checked: a.checked })]),
  IIP_0602: libCase('other:step!', (a, f) => {
    const b = libOf(a.other), { timeout: _, ...find } = b;
    return [tap(f), expect({ ...f, checked: true }), expect({ ...b, checked: false }), tap(find), expect({ ...b, checked: true }), expect({ ...f, checked: false })];
  }),
  IIP_0802: libCase('', (_, f) => [expect({ ...f, enabled: false }), tap(f), expect({ ...f, focused: false })]),
  DNL_0101: libCase('submit:step! error:step!', (a, f) => [input('', f), a.submit, libShown(a.error)]),
  DNL_0102: libCase('submit:step! error:step!', (a, f) => [input('   ', f), a.submit, libShown(a.error)]),
  DVL_0202: libCase('invalid:str! submit:step! error:step!', (a, f) => [input(a.invalid, f), a.submit, libShown(a.error)]),
  DVL_0303: libCase('invalid:str! valid:str! submit:step! error:step!', (a, f) => [...autoCase('DVL_0202', a, f), input(a.valid, f), libGone(a.error)]),
  DVL_0305: libCase('invalid:str! submit:step! error:step!', (a, f) => [...autoCase('DVL_0202', a, f), expect({ ...f, value: a.invalid })]),
  // Sliders, images
  IIP_0605: libCase('atMin:step! atMax:step! dx:num', (a, f) => [
    touchDown(f), touchMove({ dx: -(a.dx ?? 1000) }), touchUp(), libShown(a.atMin), touchDown(f), touchMove({ dx: a.dx ?? 1000 }), touchUp(), libShown(a.atMax),
  ]),
  UIC_0202: libCase('open:steps!', (a, f) => [...a.open, expect(f)]),
  // Lists, scrolling
  ISC_0102: libCase('', (_, f) => [swipe('up', f), expect({ ...f, count: 1 }), swipe('down', f), expect({ ...f, count: 1 })]),
  ISC_0401: libCase('shows:step! undo:steps', (a, f) => [...autoCase('ITA_0101', a, f), expect({ ...f, count: 1 })]),
  ISC_0501: libCase('refreshing:step! refreshed:step! timeout:int', (a, f) => [
    swipe('down', f), libShown(a.refreshing), libGone(a.refreshing, { timeout: a.timeout ?? 15000 }), libShown(a.refreshed),
  ]),
  DDU_0202: libCase('refreshing:step! timeout:int', (a, f) => [loop(1, 3, [swipe('down', f), libGone(a.refreshing, { timeout: a.timeout ?? 15000 })]), wait(500), expect({ ...f, count: 1 })]),
  // On-screen keyboard
  IKB_0101: libCase('', (_, f) => [expect({ ...f, keyboard: false }), tap(f), expect({ ...f, focused: true, keyboard: true })]),
  IKB_0102: libCase('', (_, f) => [expect({ ...f, focused: true, keyboard: true })]),
  IKB_0110: libCase('', (_, f) => [expect({ ...f, focused: false, keyboard: false })]),
  IKB_0303: libCase('value:str! leave:steps! undo:steps', (a, f) => [input(a.value, f), ...a.leave, ...libUndo(a), expect({ ...f, value: a.value, keyboard: false })]),
  IKB_0401: libCase('', (_, f) => [tap(f), expect({ ...f, focused: true, aboveKeyboard: true })]),
  // Dialogs, loading
  UDG_0101: libCase('open:steps!', (a, f) => [...a.open, expect(f)]),
  UDG_0201: libCase('open:steps! close:step!', (a, f) => [...a.open, expect(f), a.close, notExpect(f)]),
  UDG_0203: libCase('open:steps!', (a, f) => [...a.open, expect(f), back(), notExpect(f)]),
  UDG_0205: libCase('open:steps!', (a, f) => [...autoCase('UDG_0203', a, f), ...autoCase('UDG_0203', a, f)]),
  ULD_0101: libCase('start:steps!', (a, f) => [...a.start, expect(f)]),
  ULD_0501: libCase('start:steps! timeout:int', (a, f) => [...a.start, expect(f), notExpect({ ...f, timeout: a.timeout ?? 15000 })]),
};
function autoCase(fn: string, a: LibArgs, f: Find): BistAction[] {
  return AUTO_CASES[fn].run(a, f);
}
/** A case done by a tester: what to do, time to do it, then the question */
function testerCase(fn: string, a: LibArgs, widget?: string): BistAction[] {
  if (a.steps) return a.steps;
  const [, name, given, todo, expected] = CASES[fn], title = `${fn.replace('_', '-')} · ${name}`, seconds = a.seconds ?? 30;
  return [
    confirm([title, ...(widget ? [`Widget: ${widget}`] : []), ...(given ? [`Before: ${given}`] : []), `Do: ${todo}`, `Expected: ${expected}`, `You have ${seconds} seconds after Start.`].join('\n\n'), { yes: 'Start', no: 'Cannot do it' }),
    wait(seconds * 1000),
    confirm(`${title}\n\nExpected: ${expected}\n\nIs that what happened?`),
  ];
}

type Run = (fn: string, a?: LibArgs, f?: Find) => BistAction[];
interface LibComponent { doc: string; args: Record<string, ArgType>; need: string[]; cases: (a: LibArgs, f: Find, run: Run) => Record<string, BistAction[]>; after?: (a: LibArgs, f: Find) => BistAction[] | undefined; writes: boolean }
function libComponent(doc: string, spec: string, cases: LibComponent['cases'], after?: LibComponent['after'], writes = true): LibComponent {
  const c = libCase(spec, () => []);
  return { doc, args: { ...c.args, name: 'str', skip: 'strMap', steps: 'stepsMap', tester: 'bool', ...(writes ? { writes: 'bool' as ArgType } : {}), pre: 'steps' }, need: c.need, cases, after, writes };
}
/** Goes back to the page when a failed test left [step] open */
const libClose = (step: Json, undo?: BistAction[]) => [loopWhile(expect({ ...libFind(libOf(step)), timeout: 300 }), undo ?? [back()], { max: 3 })];
const closeShows = (a: LibArgs) => (a.shows ? libClose(a.shows, a.undo) : undefined);
const COMPONENTS: Record<string, LibComponent> = {
  text: libComponent('The cases of a text. label: what it must say; the other values come from the design.', 'color:str font:str fontSize:num fontWeight:int minContrast:num', (a, f, run) => ({
    ...(a.label != null ? { 'UTX-0101': run('UTX_0101', {}, { ...f, label: a.label }) } : {}),
    ...(f.label == null ? { 'UTX-0105': run('UTX_0105') } : {}),
    'UTX-0201': run('UTX_0201'),
    ...(a.font != null || a.fontSize != null || a.fontWeight != null ? { 'UTY-0101': run('UTY_0101', a) } : {}),
    ...(a.color != null ? { 'UCO-0101': run('UCO_0101', { color: a.color }) } : {}),
    'UAC-0401': run('UAC_0401', { min: a.minContrast ?? 4.5 }),
  }), undefined, false),
  button: libComponent('The cases of a button. shows: an expect of what the user sees once its action ran; undo: the steps back to the page (default: back()).',
    'shows:step! undo:steps disabled:bool scrolls:bool minSize:num color:str background:str', (a, f, run) => ({
      ...(a.disabled ? { 'ITA-0501': run('ITA_0501', { unchanged: [libGone(a.shows)] }) } : {
        'ITA-0101': run('ITA_0101', a), 'ITA-0301': run('ITA_0301', a), 'ITA-0302': run('ITA_0302', a),
        ...(a.scrolls ? { 'ITA-0303': run('ITA_0303', { unchanged: [libGone(a.shows)] }) } : {}),
        'IDB-0301': run('IDB_0301', a),
      }),
      'ITA-0201': run('ITA_0201', { min: a.minSize }),
      'UTX-0203': run('UTX_0203'),
      ...(a.color != null || a.background != null ? { 'UCO-0101': run('UCO_0101', a) } : {}),
    }), closeShows),
  input: libComponent('The cases of an input. value: a text it accepts; submit, error: the button that checks the form and the message then shown.',
    'value:str maxLength:int maxLengthChar:str placeholder:str clear:step required:bool invalid:str submit:step error:step disabled:bool', (a, f, run) => {
      if ((a.required || a.invalid != null) && (!a.submit || !a.error)) throw new Error('required and invalid need submit and error');
      const value = a.value ?? 'Test 123', off: Record<string, BistAction[]> = { 'IIP-0802': run('IIP_0802') };
      if (a.disabled) return off;
      return {
        'IFC-0101': run('IFC_0101'),
        'IIP-0101': run('IIP_0101', { value }),
        ...(a.clear ? { 'IIP-0103': run('IIP_0103', { clear: a.clear, value }) } : {}),
        ...(a.maxLength != null ? { 'IIP-0201': run('IIP_0201', { maxLength: a.maxLength, char: a.maxLengthChar }) } : {}),
        ...(a.placeholder != null ? { 'UTX-0302': run('UTX_0302', a) } : {}),
        ...(a.required ? { 'DNL-0101': run('DNL_0101', a), 'DNL-0102': run('DNL_0102', a) } : {}),
        ...(a.invalid != null ? { 'DVL-0202': run('DVL_0202', a), 'DVL-0303': run('DVL_0303', { ...a, valid: value }), 'DVL-0305': run('DVL_0305', a) } : {}),
      };
    }),
  checkbox: libComponent('The cases of a checkbox. checked: its state now.', 'checked:bool! disabled:bool scrolls:bool', (a, f, run) => checkCases(a, f, run)),
  radio: libComponent('The cases of a radio button. other: another one of the group, expect(id: …).', 'other:step!', (a, _, run) => ({ 'IIP-0602': run('IIP_0602', a) })),
  toggle: libComponent('The cases of a switch. checked: its state now.', 'checked:bool! disabled:bool scrolls:bool minSize:num', (a, f, run) => ({ ...checkCases(a, f, run), 'ITA-0201': run('ITA_0201', { min: a.minSize }) })),
  slider: libComponent("The cases of a slider. atMin, atMax: an expect of what shows the value at each end, such as expect('0 %').", 'atMin:step atMax:step minSize:num', (a, _, run) => ({
    ...(a.atMin && a.atMax ? { 'IIP-0605': run('IIP_0605', { atMin: a.atMin, atMax: a.atMax }) } : {}),
    'ITA-0201': run('ITA_0201', { min: a.minSize }),
  })),
  image: libComponent('The cases of an image. broken: the steps that open the page with a broken address; fallback: an expect of what is shown then.', 'broken:steps fallback:step', (a, _, run) => {
    if (!a.broken !== !a.fallback) throw new Error('broken and fallback go together');
    const own: Record<string, BistAction[]> = {};
    if (a.broken) own['UIC-0202'] = [...a.broken, libShown(a.fallback)];
    return own;
  }),
  scrollView: libComponent('The cases of a page or area that scrolls; the widget is an element in it. short: the content is shorter than the screen.', 'short:bool shows:step undo:steps', (a, _, run) => ({
    ...(a.short ? { 'ISC-0102': run('ISC_0102') } : {}),
    ...(a.shows && !a.short ? { 'ITA-0303': run('ITA_0303', { unchanged: [libGone(a.shows)] }), 'ISC-0401': run('ISC_0401', a) } : {}),
  }), closeShows),
  list: libComponent('The cases of a list; the widget is one of its items, at the top. refreshing, refreshed: the sign shown while the list refreshes, and the new data.',
    'shows:step undo:steps refreshing:step refreshed:step timeout:int', (a, _, run) => ({
      ...(a.shows ? { 'ITA-0101': run('ITA_0101', a), 'ITA-0303': run('ITA_0303', { unchanged: [libGone(a.shows)] }), 'ISC-0401': run('ISC_0401', a) } : {}),
      ...(a.refreshing && a.refreshed ? { 'ISC-0501': run('ISC_0501', a) } : {}),
      ...(a.refreshing ? { 'DDU-0202': run('DDU_0202', a) } : {}),
    }), closeShows),
  keyboard: libComponent('The cases of the on-screen keyboard; the widget is the input. autofocus: the page opens with the keyboard on this input. leave: the steps that open another page.',
    'autofocus:bool value:str leave:steps undo:steps', (a, _, run) => ({
      ...(a.autofocus ? { 'IKB-0102': run('IKB_0102') } : { 'IKB-0110': run('IKB_0110'), 'IKB-0101': run('IKB_0101') }),
      'IKB-0401': run('IKB_0401'),
      ...(a.leave ? { 'IKB-0303': run('IKB_0303', { ...a, value: a.value ?? 'Test 123' }) } : {}),
    })),
  select: libComponent('The cases of a dropdown. value: the text of one of its items.', 'value:str!', (a, _, run) => ({ 'IIP-0501': run('IIP_0501', a) })),
  icon: libComponent('The cases of an icon. size and color come from the design.', 'size:num color:str minContrast:num', (a, _, run) => ({
    ...(a.size != null || a.color != null ? { 'UIC-0401': run('UIC_0401', a) } : {}),
    'UIC-0504': run('UIC_0504', { min: a.minContrast ?? 3 }),
  }), undefined, false),
  dialog: libComponent('The cases of a dialog that Back may close. open: the steps that open it; close: its close / cancel button.', 'open:steps! close:step', (a, _, run) => ({
    'UDG-0101': run('UDG_0101', a),
    ...(a.close ? { 'UDG-0201': run('UDG_0201', a) } : {}),
    'UDG-0203': run('UDG_0203', a), 'UDG-0205': run('UDG_0205', a),
  }), (_, f) => libClose(expect(f))),
  progress: libComponent('The cases of a loading sign. start: the steps that make the app load; timeout: how long that may take, in ms.', 'start:steps! timeout:int', (a, _, run) => ({
    'ULD-0101': run('ULD_0101', a), 'ULD-0501': run('ULD_0501', a),
  })),
};
function checkCases(a: LibArgs, f: Find, run: Run): Record<string, BistAction[]> {
  const unchanged = [expect({ ...f, checked: a.checked })];
  if (a.disabled) return { 'ITA-0501': run('ITA_0501', { unchanged }) };
  return { 'IIP-0601': run('IIP_0601', a), 'IDB-0302': run('IDB_0302', a), ...(a.scrolls ? { 'ITA-0303': run('ITA_0303', { unchanged }) } : {}) };
}
/** The suite of `components.<kind>(…)`: a test for each case of its checklist that BIST does with the values given */
function componentSuite(kind: string, a: LibArgs): Json {
  const c = COMPONENTS[kind], f = libFind(a);
  if (kind === 'text' && f.id != null) f.label = undefined;
  const typeName = Object.keys(WidgetType).find((k) => (WidgetType as Record<string, string>)[k] === f.type);
  const shown = a.name ?? `${kind[0].toUpperCase()}${kind.slice(1)} ${f.id ?? f.label ?? f.icon ?? typeName ?? ''}`.trim();
  const own = c.cases(a, f, (fn, x = {}, g = f) => autoCase(fn, x, g)), all = CHECKLISTS[kind].slice(1);
  const skip = (a.skip ?? {}) as Record<string, string>, steps = (a.steps ?? {}) as Record<string, BistAction[]>;
  for (const code of [...Object.keys(skip), ...Object.keys(steps)]) if (!all.includes(code) && !(code in own)) throw new Error(`${code} is not a case of ${kind}`);
  for (const [code, why] of Object.entries(skip)) if (!why.trim()) throw new Error(`skip: ${code} needs a reason`);
  const units: Json[] = [];
  const add = (code: string, list: BistAction[], manual?: string) => units.push({ type: 'case', name: `${code} · ${shown}`, ...(manual ? { manual } : {}), tags: [code], steps: list });
  for (const [code, list] of Object.entries(own)) if (!(code in skip)) add(code, steps[code] ?? list);
  for (const code of all) {
    if (code in skip || code in own) continue;
    const fn = code.replace('-', '_');
    if (steps[code]) add(code, steps[code]);
    else if (!a.tester || a.disabled) continue;
    else if (fn in AUTO_CASES) add(code, [], `BIST can do this case: give the value it needs, or its steps (Bist.testcase.${fn})`);
    else add(code, testerCase(fn, {}, shown));
  }
  if (!units.length) throw new Error('no case to run; give more values, steps, or tester: true');
  const after = c.after?.(a, f);
  return { type: 'suite', name: shown, ...(a.writes ? { writes: true } : {}), ...(a.pre?.length ? { pre: a.pre } : {}), ...(after?.length ? { after } : {}), units };
}

/** Signatures of `testcase.<code>` and `components.<kind>`, made when asked for (there are more than 1,500) */
const libSigs = new Map<string, BistSignature & { need: string[] }>();
function libSig(name: string): (BistSignature & { need: string[] }) | undefined {
  const old = libSigs.get(name);
  if (old) return old;
  const [, group, fn] = /^(testcase|components)\.(\w+)$/.exec(name) ?? [];
  let sig: (BistSignature & { need: string[] }) | undefined;
  if (group === 'testcase' && Object.hasOwn(CASES, fn)) {
    const c = Object.hasOwn(AUTO_CASES, fn) ? AUTO_CASES[fn] : null;
    sig = c ? { pos: [], text: !c.noText, named: c.args, kind: 'step', order: Object.keys(c.args), need: c.need } : { pos: [], named: { steps: 'steps', seconds: 'int' }, kind: 'step', order: ['steps', 'seconds'], need: [] };
  } else if (group === 'components' && Object.hasOwn(COMPONENTS, fn)) {
    const c = COMPONENTS[fn];
    sig = { pos: [], text: true, named: c.args, kind: 'unit', order: Object.keys(c.args), need: c.need };
  }
  if (sig) libSigs.set(name, sig);
  return sig;
}
/** The signature of anything a .bist file can call */
const sigOf = (name: string): BistSignature | undefined => (Object.hasOwn(BIST_SIGNATURES, name) ? BIST_SIGNATURES[name] : libSig(name));
/** Names of the ready-made test cases: `testcase.ITA_0301`, `components.button` */
export const bistLibNames = (): { testcase: string[]; components: string[] } => ({ testcase: Object.keys(CASES), components: Object.keys(COMPONENTS) });
/** What a ready-made test case does ('' for other names) */
export function bistLibDoc(name: string): string {
  if (!libSig(name)) return '';
  const fn = name.split('.')[1];
  if (name.startsWith('components.')) return COMPONENTS[fn].doc;
  const [, title, given, todo, expected] = CASES[fn];
  return `${fn.replace('_', '-')}: ${title}.\n${given ? `Before: ${given}. ` : ''}Do: ${todo}. Expected: ${expected}.${fn in AUTO_CASES ? '' : '\nA tester does it, unless you give the steps.'}`;
}

const DART_WORDS = new Set(('abstract as assert async await base break case catch class const continue covariant default deferred do dynamic else enum export extends ' +
  'extension external factory false final finally for Function get hide if implements import in interface is late library mixin new null of on operator part ' +
  'required rethrow return sealed set show static super switch sync this throw true try type typedef var void when while with yield main').split(' '));

// ---- Lexer ----

function lexBist(src: string): Tok[] {
  const toks: Tok[] = [];
  // Inside the ( ) of a for: how many brackets deep
  let forDepth = 0;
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
    const two = src.slice(i, i + 2);
    if (two === '=>' || two === '&&' || two === '||' || (two.length === 2 && COMPARE_OPS.includes(two)) || (forDepth && (two === '++' || two === '--'))) { toks.push({ t: two, pos, end: i + 2 }); adv(2); continue; }
    if (c === '(') forDepth = forDepth || toks[toks.length - 1]?.v === 'for' ? forDepth + 1 : 0;
    if (c === ')' && forDepth) forDepth--;
    if ('()[]{},:;.-<>?!'.includes(c) || (c === '=' && forDepth)) { toks.push({ t: c, pos, end: i + 1 }); adv(1); continue; }
    if (c === '$') fail('`$` is not supported (no variables)', pos, i + 1);
    if (c === '=' || c === '+' || c === '*' || c === '&' || c === '|') fail(c === '&' || c === '|' ? `"${c}" is not supported – write ${c}${c} between two conditions` : `"${c}" is not supported – a .bist file has no variables or arithmetic; to compare: if (a == b) { … }, with ${COMPARE_OPS.join(' ')}`, pos, i + 1);
    fail(`Unexpected character "${c}"`, pos, i + 1);
  }
  toks.push({ t: 'eof', pos: here(), end: i });
  return toks;
}

// ---- Parser ----

interface Ast {
  k: 'lit' | 'list' | 'map' | 'ref' | 'member' | 'call';
  /** Written as a block: if, switch, while, for */
  block?: boolean;
  /** A for that counts up (1) or down (-1) */
  dir?: number;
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
  /** The imported file it is declared in (missing: the text itself) */
  file?: string;
  /** Its name there (`loi.dangNhap` → `dangNhap`) */
  decl?: string;
  /** The functions its body can call (those of its own file) */
  scope?: Map<string, BistHelper>;
}
interface ImportAst { target: string; as?: string; pos: SrcPos; end: number; asTok?: Tok }

/** Blocks among steps, with how they are written */
export const BIST_BLOCKS: Record<string, string> = {
  if: 'if (left == right) { steps } else { steps }',
  switch: "switch (value) { case 'a': steps; default: steps; }",
  while: 'while (left == right, {max}) { steps }',
  for: 'for (var i = 1; i <= 3; i++) { steps }',
};

/** Commands a .bist file only writes as a block */
const SETTINGS = ['text', 'bool', 'choice'];
const OLD_LOOPS: Record<string, string> = { loop: BIST_BLOCKS.for, loopWhile: BIST_BLOCKS.while };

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
  /** What separates the items of a list / block; after the `}` of a block nothing is needed */
  sep(items: Ast[], close: string) {
    const last = items[items.length - 1], t = this.peek();
    if (t.t === close) return;
    if (t.v === 'else' && t.t === 'id') this.fail('else goes right after the } of an if');
    if (close === '}' && t.t === ';') { this.next(); return; }
    if (t.t !== ',' && last.block) return;
    this.want(',', `"," or "${close}"`);
  }
  /** Steps up to the `}` (left there) or, in a switch, the next case */
  blockItems(open: Tok, inSwitch = false): Ast {
    const items: Ast[] = [];
    const over = () => this.peek().t === '}' || (inSwitch && this.peek().t === 'id' && (this.peek().v === 'case' || this.peek().v === 'default'));
    while (!over()) {
      if (this.peek().t === '.' && this.peek(1).t === '.') this.fail('Spread (...) is not needed: a list inside a list of steps is flattened');
      if (inSwitch && this.peek().v === 'break') { this.next(); if (!over()) this.want(';'); continue; }
      items.push(this.expr());
      if (!(inSwitch && over())) this.sep(items, '}');
    }
    return { k: 'list', items, pos: open.pos, end: this.peek().end };
  }
  /** `{ steps }` */
  block(what: string): Ast {
    const list = this.blockItems(this.want('{', `"{" with the steps to run: ${what} { tap(…), }`));
    this.next();
    return list;
  }
  /** Conditions joined by && and || (&& binds tighter), with ( ) → and([…]), or([…]) */
  condition(word: string, op: '||' | '&&' = '||'): Ast {
    const part = (): Ast => {
      if (op === '||') return this.condition(word, '&&');
      if (this.peek().t === '!') {
        const not = this.next(), c = this.peek().t === '(' || this.peek().t === '!' ? part() : this.check(word, true);
        return { k: 'call', name: 'not', args: [c], named: [], pos: not.pos, end: c.end };
      }
      if (this.peek().t !== '(') return this.check(word);
      this.next();
      const inner = this.condition(word);
      if (this.peek().t === ',' && this.peek(1).t === ')') this.next();
      this.want(')', '")"');
      if (COMPARE_OPS.includes(this.peek().t)) this.fail('( ) goes around whole conditions, not around a value');
      return inner;
    };
    const items = [part()];
    while (this.peek().t === op) { this.next(); items.push(part()); }
    if (items.length === 1) return items[0];
    const pos = items[0].pos, end = items[items.length - 1].end;
    return { k: 'call', name: op === '||' ? 'or' : 'and', args: [{ k: 'list', items, pos, end }], named: [], pos, end };
  }
  /** `a == b`, `expect(…)`, `notExpect(…)`, or a function of the file that returns one */
  check(word: string, negated = false): Ast {
    const left = this.expr(), op = this.peek();
    if (!COMPARE_OPS.includes(op.t)) {
      if (left.k === 'call' && left.name !== 'tc') return left;
      // `env.isLogged`: a value that is true or false
      if (left.k === 'call' || left.k === 'ref' || (left.k === 'member' && VALUE_ROOTS.includes(left.name!.split('.')[0])) || (left.k === 'lit' && (typeof left.v === 'boolean' || (typeof left.v === 'string' && left.v.includes('{{'))))) {
        const at = { pos: left.pos, end: left.end };
        return { k: 'call', name: 'compare', args: [left, { k: 'lit', v: '==', ...at }, { k: 'lit', v: true, ...at }], named: [], ...at };
      }
      this.fail(`${word} compares two values: ${word} (a == b) { … } with one of ${COMPARE_OPS.join(' ')}, or takes a value that is true or false, expect(…) or notExpect(…)`, op);
    }
    if (negated) this.fail('Put the comparison in ( ): !(a == b)', op);
    this.next();
    const right = this.expr();
    if (COMPARE_OPS.includes(this.peek().t)) this.fail(`A comparison has two sides – join comparisons with && or ||`);
    return { k: 'call', name: 'compare', args: [left, { k: 'lit', v: op.t, pos: op.pos, end: op.end }, right], named: [], pos: left.pos, end: right.end };
  }
  /** The named parameters after a condition, up to its `)`: `if (a == b, note: '…')` */
  condArgs(): NonNullable<Ast['named']> {
    const named: NonNullable<Ast['named']> = [];
    while (this.peek().t !== ')') {
      this.want(',', '")" after the condition');
      if (this.peek().t === ')') break;
      const n = this.want('id', 'a parameter like note: …');
      this.want(':', '":"');
      if (named.some((x) => x.name === n.v)) this.fail(`Parameter "${n.v}" is given twice`, n);
      named.push({ name: n.v as string, pos: n.pos, end: n.end, value: this.expr() });
    }
    this.next();
    return named;
  }
  /** `if (…) { … } else { … }` → if(condition, [steps], else: […]); `while (…) { … }` → loopWhile(condition, [steps]) */
  condExpr(k: Tok): Ast {
    const word = k.v as string;
    this.want('(', `"(" after ${word}`);
    const cond = this.condition(word), named = this.condArgs(), steps = this.block(`${word} (…)`);
    let end = steps.end;
    if (word === 'if' && this.peek().t === 'id' && this.peek().v === 'else') {
      const e = this.next();
      let value: Ast;
      if (this.peek().v === 'if') { const inner = this.condExpr(this.next()); value = { k: 'list', items: [inner], pos: inner.pos, end: inner.end }; } else value = this.block('else');
      if (!value.items!.length) this.fail('else needs at least one step', e);
      named.push({ name: 'else', pos: e.pos, end: e.end, value });
      end = value.end;
    }
    return { k: 'call', name: word === 'if' ? 'if' : 'loopWhile', block: true, args: [cond, steps], named, pos: k.pos, end };
  }
  /** `switch (v) { case 'a': …; default: …; }` → if (v == 'a') { … } else … */
  switchExpr(k: Tok): Ast {
    this.want('(', '"(" after switch');
    const value = this.expr();
    this.want(')', '")" after the value of the switch');
    this.want('{', '"{" with the cases: switch (…) { case \'a\': …; default: … }');
    const cases: { at: Tok; value?: Ast; steps: Ast }[] = [];
    while (this.peek().t !== '}') {
      const at = this.want('id', 'case … : or default:');
      if (at.v !== 'case' && at.v !== 'default') this.fail('Expected case … : or default:', at);
      if (cases.some((c) => !c.value)) this.fail('default is the last one of a switch', at);
      const v = at.v === 'case' ? this.expr() : undefined;
      if (v?.k === 'lit' && cases.some((c) => c.value?.k === 'lit' && c.value.v === v.v)) this.fail(`case ${JSON.stringify(v.v)} is there twice`, at);
      const steps = this.blockItems(this.want(':', `":" after ${at.v}`), true);
      if (!steps.items!.length) this.fail(`${at.v} needs at least one step`, at);
      cases.push({ at, value: v, steps });
    }
    const end = this.next().end;
    if (!cases[0]?.value) this.fail('A switch needs at least one case', k);
    let made: Ast | undefined, other: Ast | undefined;
    for (const c of cases.reverse()) {
      if (!c.value) { other = c.steps; continue; }
      const cond: Ast = { k: 'call', name: 'compare', args: [value, { k: 'lit', v: '==', pos: c.at.pos, end: c.at.end }, c.value], named: [], pos: c.at.pos, end: c.value.end };
      made = { k: 'call', name: 'if', block: true, args: [cond, c.steps], named: other ? [{ name: 'else', pos: c.at.pos, end: c.at.end, value: other }] : [], pos: c.at.pos, end };
      other = { k: 'list', items: [made], pos: made.pos, end };
    }
    return { ...made!, pos: k.pos };
  }
  /** `for (var i = 1; i <= 3; i++) { … }` → loop(1, 3, [ … ]); the counter is always i ({{i}}) */
  forExpr(k: Tok): Ast {
    const form = 'for (var i = 1; i <= 3; i++) { … }';
    const name = () => { const t = this.want('id', `i – ${form}`); if (t.v !== 'i') this.fail(`The counter of a for is always i, read as '{{i}}' – ${form}`, t); };
    this.want('(', '"(" after for');
    if (this.peek().t === 'id' && ['var', 'int'].includes(this.peek().v as string)) this.next();
    name();
    this.want('=', `"=" – ${form}`);
    const from = this.expr();
    this.want(';');
    name();
    const op = this.next();
    if (!['<', '<=', '>', '>='].includes(op.t)) this.fail(`Expected one of < <= > >= – ${form}`, op);
    let to = this.expr();
    this.want(';');
    name();
    const step = this.next(), dir = op.t[0] === '<' ? 1 : -1;
    if (step.t !== (dir > 0 ? '++' : '--')) this.fail(`Expected ${dir > 0 ? 'i++ (counts up to' : 'i-- (counts down to'} the last value) – ${form}`, step);
    if (op.t.length === 1) {
      if (to.k !== 'lit' || typeof to.v !== 'number') this.fail(`Use ${op.t}= with a value that is not written as a number`, op);
      to = { ...to, v: (to.v as number) - dir };
    }
    const named = this.condArgs(), steps = this.block('for (…)');
    return { k: 'call', name: 'loop', block: true, dir, args: [from, to, steps], named, pos: k.pos, end: steps.end };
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
        this.sep(items, ']');
      }
      return { k: 'list', items, pos: k.pos, end: this.next().end };
    }
    if (k.t === '{') {
      const entries: { key: Ast; value: Ast }[] = [];
      while (this.peek().t !== '}') {
        // `{name: 'x'}` is `{'name': 'x'}`
        const bare = this.peek().t === 'id' && this.peek(1).t === ':' ? this.next() : null;
        const key: Ast = bare ? { k: 'lit', v: bare.v, pos: bare.pos, end: bare.end } : this.expr();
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
      if (this.peek().t === '(') {
        if (name === 'if' || name === 'while') return this.condExpr(k);
        if (name === 'switch') return this.switchExpr(k);
        if (name === 'for') return this.forExpr(k);
        if (OLD_LOOPS[name]) this.fail(`${name}(…) is not used in a .bist file any more – write ${OLD_LOOPS[name]}`, k);
      }
      if (VALUE_ROOTS.includes(name) && this.peek().t === '.') {
        let path = name, end = k.end;
        while (this.peek().t === '.') { this.next(); const part = this.want('id', `a name after "${path}." (letters without accents, digits, _)`); path += `.${part.v}`; end = part.end; }
        if (name === 'setting' && path.split('.').length > 2) throw new BistSyntaxError(`A setting is one value: ${path.split('.').slice(0, 2).join('.')}`, k.pos, end);
        if (name === 'arb') {
          if (path.split('.').length > 2) throw new BistSyntaxError(`A text of the app has one name: ${path.split('.').slice(0, 2).join('.')}`, k.pos, end);
          if (this.peek().t !== '(') return { k: 'member', name: path, pos: k.pos, end };
          this.next();
          const named: NonNullable<Ast['named']> = [];
          while (this.peek().t !== ')') {
            const n = this.want('id', `the name of a value: ${path}(name: …)`);
            this.want(':', '":"');
            const value = this.expr();
            named.push({ name: n.v as string, pos: n.pos, end: value.end, value });
            if (this.peek().t !== ')') this.want(',', '"," or ")"');
          }
          return { k: 'member', name: path, named, pos: k.pos, end: this.next().end };
        }
        if (this.peek().t === '(') throw new BistSyntaxError(`${path} is a value, not a function`, k.pos, end);
        return { k: 'member', name: path, pos: k.pos, end };
      }
      let full = name, end = k.end;
      if (this.peek().t === '.' && this.peek(1).t === 'id') {
        this.next();
        let m = this.next();
        // `Bist.testcase.ITA_0301(…)`, as in Dart
        if (name === 'Bist' && (m.v === 'testcase' || m.v === 'components') && this.peek().t === '.' && this.peek(1).t === 'id') {
          this.next();
          const fn = this.next();
          m = { ...fn, v: `${m.v}.${fn.v}` };
          full = '';
        }
        full = full ? `${name}.${m.v}` : (m.v as string);
        end = m.end;
        if (this.peek().t !== '(') return { k: 'member', name: full, pos: k.pos, end };
      }
      if (this.peek().t !== '(') {
        if (name === 'else') this.fail('else goes right after the } of an if, with no comma', k);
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
  /** The file: helper functions and one call such as `suite(…);` (root; null = functions only) */
  program(): { helpers: Map<string, BistHelper>; root: Ast | null; imports: ImportAst[]; end: number } {
    const helpers = new Map<string, BistHelper>();
    const imports: ImportAst[] = [];
    let root: Ast | null = null, end = 0;
    while (this.peek().t !== 'eof') {
      const t = this.peek();
      if (t.t === 'id' && t.v === 'import' && this.peek(1).t === 'str' && /\.bist$/i.test(this.peek(1).v as string)) {
        if (root || helpers.size) this.fail('Imports go at the top of the file, before the functions', t);
        this.next();
        const im: ImportAst = { target: this.next().v as string, pos: t.pos, end: 0 };
        if (this.peek().t === 'id' && this.peek().v === 'as') {
          this.next();
          im.asTok = this.want('id', 'a name after "as"');
          im.as = im.asTok.v as string;
          if (BIST_SIGNATURES[im.as] || RESERVED_NAMES.includes(im.as) || BIST_ENUMS[im.as] || im.as === 'BistSetting' || DART_WORDS.has(im.as)) this.fail(`"${im.as}" already means something – give the import another name`, im.asTok);
        }
        im.end = this.want(';', '";" at the end of the import (import \'x.bist\'; or import \'x.bist\' as x;)').end;
        imports.push(im);
        continue;
      }
      if (t.t === 'id' && (t.v === 'import' || t.v === 'library' || t.v === 'part')) {
        while (this.peek().t !== ';' && this.peek().t !== 'eof') this.next();
        this.want(';');
        continue;
      }
      if (t.t === 'id' && FILE_CALLS.includes(t.v as string) && this.peek(1).t === '(') {
        if (root) this.fail(`A file holds one item, this one has ${root.name}(…) already – put tests in a suite(…), or in a file of their own`, t);
        root = this.expr();
        end = this.want(';', `";" at the end of ${t.v}(…)`).end;
        continue;
      }
      // Optional return type: `List<Object> login(…)`
      if (t.t === 'id' && (this.peek(1).t === 'id' || this.peek(1).t === '<' || this.peek(1).t === '?')) this.skipType();
      const name = this.want('id', 'suite(…); or a function like login(user) => [ … ];');
      if (name.v === 'main') this.fail('Write the item by itself: script(…); suite(…); sequence(…); or test(…);', name);
      if (BIST_BLOCKS[name.v as string]) this.fail(`"${name.v}" is a word of the language – give the helper another name`, name);
      if (RESERVED_NAMES.includes(name.v as string)) this.fail(`"${name.v}" already means something – give the helper another name`, name);
      if (BIST_SIGNATURES[name.v as string]) this.fail(`"${name.v}" is a BIST command – give the helper another name`, name);
      this.want('(', '"(" – the top level only has functions, name(a, b) => …; and one item, such as suite(…);');
      const params: string[] = [];
      while (this.peek().t !== ')') {
        if (this.peek().t === 'id' && (this.peek(1).t === 'id' || this.peek(1).t === '<' || this.peek(1).t === '?')) this.skipType();
        const pn = this.want('id', 'a parameter name');
        if (RESERVED_NAMES.includes(pn.v as string)) this.fail(`"${pn.v}" already means something – give the parameter another name`, pn);
        if (params.includes(pn.v as string)) this.fail(`Parameter "${pn.v}" is declared twice`, pn);
        params.push(pn.v as string);
        if (this.peek().t !== ')') this.want(',', '"," or ")"');
      }
      this.next();
      if (this.peek().t === '{') this.fail('Use `=> …;` – function bodies { } are not supported');
      this.want('=>', '"=>"');
      const body = this.expr();
      end = this.want(';', '";" at the end of the function').end;
      const h: BistHelper = { name: name.v as string, params, body, pos: name.pos, end };
      if (helpers.has(h.name)) this.fail(`Function ${h.name} is declared twice`, name);
      helpers.set(h.name, h);
    }
    for (const im of imports) if (im.as && helpers.has(im.as)) this.fail(`"${im.as}" is also a function of this file – give the import another name`, im.asTok);
    return { helpers, root, imports, end };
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
const posOf = new WeakMap<object, { pos: SrcPos; end: number; file?: string }>();
/** The call that made a unit / script (its named arguments: the source of pre, units… for writing a node again) */
const astOf = new WeakMap<object, Ast>();
/** Units / steps made inside a helper: the helper call in the script that made them */
const viaOf = new WeakMap<object, { name: string; pos: SrcPos; end: number; file?: string }>();
/** The test, suite or sequence that is a whole file of a project, and the group it is in */
const fileOf = new WeakMap<object, { file: string; group?: string }>();
/** A suite of a project that stands for a folder, or for the files with the same `group:` */
const groupOf = new WeakMap<object, { folder: string; name?: string }>();
/** `group:` of a unit, `order:`, `texts:` of a script: not in the JSON */
const givenOf = new WeakMap<object, { group?: string; order?: string[]; texts?: string }>();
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

/** `{account: choice(…)}` → the settings of the JSON, each with its name as id */
const settingList = (named: Json): Json[] => Object.entries(named).filter(([, s]) => s).map(([id, s]) => ({ id, ...(s as Json) }));

class BistEval {
  issues: BistIssue[] = [];
  via: { name: string; pos: SrcPos; end: number; file?: string } | null = null;
  /** Units with a group: only the one that is the whole file can have it */
  grouped: { unit: Json; at: Ast; file?: string }[] = [];
  /** Every data.x and setting.x read, to check the names when all of them are known */
  reads: { root: string; name: string; at: { pos: SrcPos; end: number; file?: string } }[] = [];
  constructor(public helpers: Map<string, BistHelper>, public lenient = false, public file?: string, public texts: BistTexts | null = null) {}
  bad(message: string, n: { pos: SrcPos; end: number; file?: string }) {
    if (this.lenient) return;
    const file = 'file' in n ? n.file : this.file;
    this.issues.push({ ...issueAt(message, n.pos, n.end), ...(file ? { file } : {}) });
  }
  read(root: string, name: string, n: Ast) { this.reads.push({ root, name, at: { pos: n.pos, end: n.end, file: this.file } }); }
  /** Says which data.x and setting.x are not there. [data], [setting]: the names there are, `user.name` for those in a map */
  checkReads(data: Set<string>, setting: Set<string>) {
    for (const { root, name, at } of this.reads) {
      const [own, other, where] = root === 'data' ? [data, setting, 'setting'] : [setting, data, 'data'];
      const [first] = name.split('.');
      // Inside a value whose names are not written as a map (what a function gives): not known here
      if (own.has(name) || (own.has(first) && ![...own].some((x) => x.startsWith(`${first}.`)))) continue;
      const near = closest(name, [...own]);
      this.bad(other.has(first) ? `"${first}" is in ${where}: write ${where}.${name}` : `Nothing is called ${root}.${name}${near ? ` – did you mean ${root}.${near}?` : ''}`, at);
    }
  }
  /** The names in the maps of [n], a value of data */
  checkNames(n: Ast) {
    for (const x of n.items ?? []) this.checkNames(x);
    for (const { key, value } of n.entries ?? []) {
      if (key.k === 'lit' && typeof key.v === 'string' && !DATA_KEY.test(key.v)) this.bad(`The ${nameRule(key.v)}`, key);
      this.checkNames(value);
    }
  }
  /** Runs [f] as code of the file where [h] is declared */
  inside<T>(h: BistHelper, f: () => T): T {
    const { helpers, file } = this;
    if (h.scope) { this.helpers = h.scope; this.file = h.file; }
    try { return f(); } finally { this.helpers = helpers; this.file = file; }
  }
  /** The groups given to units that are not [whole] (the units that are a whole file) */
  checkGroups(whole: object[] = []) {
    for (const g of this.grouped) if (!whole.includes(g.unit)) this.bad('group is only for the test, suite or sequence that is a whole file of components, screens or workflows', { ...(g.at.named!.find((x) => x.name === 'group') ?? g.at), ...(g.file ? { file: g.file } : {}) });
  }
  /** `arb.added(name: 'Tea')` → `{{arb.added(name: 'Tea')}}`: the text is put in when the .json is made ([withTexts]) */
  arb(n: Ast, env: Record<string, unknown>, depth: number): string | undefined {
    const key = n.name!.slice(4), before = this.issues.length, args: Record<string, string | number> = {};
    for (const x of n.named ?? []) {
      const v = this.ev(x.value, env, depth);
      if (this.lenient && typeof v === 'string' && v.includes(MARK)) throw new Error('a text with a parameter in it');
      if (x.name in args) this.bad(`${x.name} is already given`, x);
      else if (typeof v === 'string' || typeof v === 'number') args[x.name] = v;
      else if (v !== undefined) this.bad(`arb.${key}: ${x.name} must be a text or a number`, x);
    }
    const t = this.texts;
    if (t && this.issues.length === before) {
      if (!Object.hasOwn(t.of[t.base], key)) { const near = closest(key, Object.keys(t.of[t.base])); this.bad(`The app has no text called ${key}${near ? ` – did you mean arb.${near}?` : ''}`, n); }
      else {
        const params = arbParams(t, key), named = Object.keys(args), form = `arb.${key}(${params.map((p) => `${p}: …`).join(', ')})`;
        const more = named.find((x) => !params.includes(x)), less = params.filter((p) => !(p in args));
        if (more) this.bad(params.length ? `arb.${key} has no "${more}" – ${form}` : `arb.${key} takes no values`, n.named!.find((x) => x.name === more)!);
        else if (less.length) this.bad(`arb.${key} needs ${less.join(', ')} – ${form}`, n);
        else for (const l of Object.keys(t.of)) {
          const r = arbText(t, key, l, args);
          if ('error' in r) { this.bad(`arb.${key}: ${r.error}`, n); break; }
        }
      }
    }
    return this.issues.length === before ? `{{arb.${arbCode(key, args)}}}` : undefined;
  }
  /** [operand]: a side of the comparison of an `if` */
  ev(n: Ast, env: Record<string, unknown>, depth: number, operand = false): unknown {
    if (n.k === 'lit') {
      // In a text: '{{setting.account}}'
      return typeof n.v !== 'string' ? n.v : n.v.replace(/\{\{arb\.([^{}]+)\}\}/g, (_, x: string) => {
        const a = arbAst(x);
        return a ? String(this.arb({ ...a, pos: n.pos, end: n.end }, env, depth) ?? '') : (this.bad(`{{arb.${x}}} can't be read – write {{arb.key}}`, n), '');
      }).replace(/\{\{(setting|data)\.([A-Za-z0-9_.]+)\}\}/g, (_, g: string, x: string) => { this.read(g, x, n); return valueText(g, x); });
    }
    if (n.k === 'list') return n.items!.map((x) => this.ev(x, env, depth));
    if (n.k === 'map') {
      const o: Json = {};
      for (const { key, value } of n.entries!) {
        const k = this.ev(key, env, depth);
        if (typeof k !== 'string') { this.bad('Map keys must be strings', key); continue; }
        if (Object.hasOwn(o, k)) this.bad(`The key '${k}' is given twice`, key);
        o[k] = this.ev(value, env, depth);
      }
      kindOf.set(o, 'map');
      return o;
    }
    if (n.k === 'ref') {
      if (n.name! in env) return env[n.name!];
      if (BIST_ENUMS[n.name!]) return void this.bad(`Write a value: ${enumHint(n.name!)}`, n);
      const enumOwner = Object.keys(BIST_ENUMS).find((g) => n.name! in BIST_ENUMS[g]);
      this.bad(`Unknown name "${n.name}"${operand ? ` – a value stored during the run is written '{{${n.name}}}'` : enumOwner ? ` – did you mean ${enumOwner}.${n.name}?` : Object.keys(env).length ? ` (parameters: ${Object.keys(env).join(', ')})` : ''}`, n);
      return undefined;
    }
    if (n.k === 'member') {
      const [g, v] = n.name!.split('.');
      if (g === 'arb') return this.arb(n, env, depth);
      if (VALUE_ROOTS.includes(g)) {
        if (g !== 'env') this.read(g, n.name!.slice(g.length + 1), n);
        return valueText(g, n.name!.slice(g.length + 1));
      }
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
      if (outer) this.via = { name, pos: n.pos, end: n.end, file: this.file };
      try { return this.inside(user, () => this.ev(user.body, e, depth + 1)); }
      finally { if (outer) this.via = null; }
    }
    const sig = sigOf(name);
    if (!sig) {
      const group = /^(testcase|components)\./.exec(name)?.[1] as 'testcase' | 'components' | undefined;
      const near = closest(name, [...(group ? bistLibNames()[group].map((x) => `${group}.${x}`) : Object.keys(BIST_SIGNATURES)), ...this.helpers.keys()]);
      this.bad(`Unknown command "${name}"${near ? ` – did you mean ${near}?` : ''}`, { pos: n.pos, end: n.pos.off + name.length });
      for (const a of n.args!) this.ev(a, env, depth);
      for (const a of n.named!) this.ev(a.value, env, depth);
      return undefined;
    }
    const before = this.issues.length;
    const slots = [...sig.pos, ...(sig.text ? [['label', 'str'] as [string, ArgType]] : [])];
    const vals: Record<string, unknown> = {};
    n.args!.forEach((a, i) => {
      const v = this.ev(a, env, depth, name === 'compare');
      if (i >= slots.length) return this.bad(`${name} takes ${slots.length} positional argument(s)${slots.length ? ` (${slots.map((s) => s[0]).join(', ')})` : ''} – give the others by name, e.g. ${Object.keys(sig.named)[0] ?? 'id'}: …`, a);
      vals[slots[i][0]] = this.conv(slots[i][1], v, a, name, slots[i][0]);
    });
    for (const x of n.named!) {
      const ty = sig.named[x.name] ?? sig.open;
      const v = this.ev(x.value, env, depth);
      if (sig.kind === 'data' || (x.name === 'data' && ty === 'map')) this.checkNames(x.value);
      if (!ty) {
        const near = closest(x.name, Object.keys(sig.named));
        this.bad(`${name} has no parameter "${x.name}"${near ? ` – did you mean ${near}?` : ''} (has: ${Object.keys(sig.named).join(', ') || 'none'})`, x);
        continue;
      }
      if (x.name in vals) { this.bad(`${x.name} is already given`, x); continue; }
      vals[x.name] = this.conv(ty, v, x.value, name, x.name);
    }
    for (const [k] of sig.pos) if (!(k in vals)) this.bad(`${name} needs ${k} – ${name}(${sig.pos.map((s) => s[0]).join(', ')}${Object.keys(sig.named).length ? ', …' : ''})`, n);
    // A template (toBist) can't tell the direction of a loop between two parameters
    if (n.dir === -1 && [vals.from, vals.to].some((x) => typeof x === 'string' && x.startsWith(MARK))) throw new Error('counts down between parameters');
    if (n.dir && typeof vals.from === 'number' && typeof vals.to === 'number' && (vals.to - vals.from) * n.dir < 0) this.bad(`This for never runs: from ${vals.from} to ${vals.to}`, n);
    const lib = Object.hasOwn(BIST_SIGNATURES, name) ? undefined : libSig(name);
    return lib ? this.ready(name, lib.need, vals, n, before) : this.make(name, sig, vals, n, before);
  }
  /** `testcase.…`: its steps, `components.…`: its suite; made here, so like those of a helper they are changed at the call */
  ready(name: string, need: string[], vals: Record<string, unknown>, n: Ast, before: number): unknown {
    for (const k of need) if (vals[k] === undefined) this.bad(`${name} needs ${k}`, n);
    if (this.issues.length !== before) return undefined;
    // While looking for its calls in steps: only values that go into the steps as they are
    if (this.lenient && Object.entries(vals).some(([k, v]) => isMarker(v) && KEY_TYPES[k] !== 'str')) return undefined;
    const [group, fn] = name.split('.');
    let made: Json | Json[];
    try {
      made = JSON.parse(JSON.stringify(group === 'components' ? componentSuite(fn, vals) : fn in AUTO_CASES ? autoCase(fn, vals, libFind(vals)) : testerCase(fn, vals)));
    } catch (e) {
      if (this.lenient) throw e;
      return void this.bad(`${name}: ${(e as Error).message}`, n);
    }
    const at = { pos: n.pos, end: n.end, file: this.file }, via = this.via ?? { name, ...at };
    const tag = (o: Json) => {
      kindOf.set(o, o.cmd ? 'step' : 'unit');
      posOf.set(o, at);
      viaOf.set(o, via);
      if (o.condition) tag(o.condition as Json);
      for (const k of ['pre', 'after', 'steps', 'else', 'conditions', 'onError', 'units']) if (Array.isArray(o[k])) (o[k] as Json[]).forEach(tag);
    };
    [made].flat().forEach(tag);
    return made;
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
      // `enable: true` is the default: not written, so that apps with an older BIST still read the file
      case 'bool': return typeof v !== 'boolean' ? wrong('true or false') : key === 'enable' && v ? undefined : v;
      case 'scalar': return ['string', 'number', 'boolean'].includes(typeof v) ? v : wrong('a text, a number or true / false');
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
      case 'stepsMap': {
        if (!v || typeof v !== 'object' || kindOf.get(v as object) !== 'map') return wrong("a map of steps like {'ITA-0102': [tap('Save')]}");
        return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, this.conv('steps', x, at, fn, `${key} '${k}'`)]));
      }
      case 'step': return v && typeof v === 'object' && kindOf.get(v as object) === 'step' ? v : wrong('a command like expect(…)');
      case 'setting': return v && typeof v === 'object' && kindOf.get(v as object) === 'setting' ? v : wrong('text(…), bool(…) or choice(…)');
      case 'settings': {
        if (!v || typeof v !== 'object' || kindOf.get(v as object) !== 'map') return wrong("a map like {account: choice('Account', ['a', 'b'], 'a')}");
        if (at.k === 'map') this.checkNames(at);
        return Object.fromEntries(Object.entries(v).map(([k, x]) => [k, this.conv('setting', x, at.entries?.find((e) => e.key.v === k)?.value ?? at, fn, k)]));
      }
      case 'steps':
      case 'units': {
        if (!Array.isArray(v)) return wrong(`a list [ … ] of ${ty === 'steps' ? 'commands' : 'test(…) / suite(…) / sequence(…)'}`);
        const want = ty === 'steps' ? 'step' : 'unit';
        const out: unknown[] = [];
        for (const x of flatDeep(v)) {
          if (x === undefined) continue;
          if (this.lenient && isMarker(x)) { out.push(x); continue; }
          if (!x || typeof x !== 'object' || kindOf.get(x as object) !== want) {
            this.bad(`${fn}: ${key} must only contain ${want === 'step' ? 'commands' : 'test(…), suite(…), sequence(…)'}${kindOf.get(x as object) === 'unit' ? ' – a test is not a step' : kindOf.get(x as object) === 'step' ? ` – ${(x as Json).cmd}(…) is a step, put it in steps: […]` : ''}`, posOf.get(x as object) ?? at);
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
      return tc(s('group'), s('field'));
    }
    if (sig.kind === 'data' || sig.kind === 'settings') {
      const o = { [sig.kind]: sig.kind === 'data' ? vals : settingList(vals) };
      kindOf.set(o, sig.kind);
      return o;
    }
    if (vals.setting) vals.settings = settingList(vals.setting as Json);
    const o: Json = {};
    if (sig.kind === 'step') o.cmd = name;
    else if (sig.kind === 'unit') o.type = name === 'test' ? 'case' : name;
    else if (sig.kind === 'script') { o.bist = FORMAT; o.type = 'script'; }
    else if (sig.kind === 'setting') vals.type = name;
    for (const k of sig.order) if (vals[k] !== undefined && vals[k] !== null && !(k in o)) o[k] = vals[k];
    if (sig.kind === 'script') { delete o.texts; o.bist = formatFor(o); }
    if (name === 'test' && o.steps === undefined) o.steps = [];
    if ((name === 'suite' || name === 'sequence') && o.units === undefined) this.bad(`${name} needs units: [ … ]`, n);
    if (o.locales && o.locale === undefined) this.bad('locales needs locale: the language it runs in first', n.named!.find((x) => x.name === 'locales')!);
    if (vals.group !== undefined || vals.order !== undefined || vals.texts !== undefined) givenOf.set(o, { ...(vals.texts === undefined ? {} : { texts: vals.texts as string }), ...(vals.group === undefined ? {} : { group: vals.group as string }), ...(vals.order === undefined ? {} : { order: vals.order as string[] }) });
    if (vals.group !== undefined) this.grouped.push({ unit: o, at: n, file: this.file });
    kindOf.set(o, sig.kind);
    posOf.set(o, { pos: n.pos, end: n.end, file: this.file });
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
    if (Array.isArray(o.else) && o.else.length) shallow.else = [{ cmd: 'back' }];
    const stub = (c: Json): Json => {
      const cmp = { cmd: 'compare', left: 1, op: '==', right: 1 };
      return c?.cmd === 'expect' || c?.cmd === 'notExpect' ? { cmd: c.cmd, label: 'x' } : c?.cmd === 'compare' ? cmp : c?.cmd === 'and' || c?.cmd === 'or' ? { cmd: c.cmd, conditions: [cmp, cmp] } : c?.cmd === 'not' ? { cmd: 'not', condition: cmp } : { cmd: c?.cmd };
    };
    if (Array.isArray(o.conditions)) shallow.conditions = (o.conditions as Json[]).map(stub);
    if (o.condition && typeof o.condition === 'object') {
      const c = o.condition as Json;
      shallow.condition = stub(c);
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
  /** Only functions, the data or the settings of a project: read and checked, but there is no script JSON to export */
  library?: boolean;
  /** What the file holds: script, suite, sequence, test, data, setting; missing: only functions */
  holds?: string;
  /** The text is a project.bist: [json] is made of every file of the project */
  project?: boolean;
  /** The file holds one test, suite or sequence: [json] is a script around it, which is written nowhere */
  unit?: boolean;
  /** The imported files (also those they import), by path */
  files?: Map<string, BistSource>;
  /** The texts of the app `arb.<key>` was checked with: give them to [withTexts] to make the .json */
  texts?: BistTexts | null;
}

// ==== Folders of a project ====

/** Folders every project has, beside project.bist; the scripts of each are a group of the tree: `<id>.screens` */
export const PROJECT_FOLDERS = ['api', 'components', 'screens', 'workflows'];
/** Files every project has, beside project.bist: `data(…);` and `setting(…);` */
export const PROJECT_FILES = ['data.bist', 'setting.bist'];
/** The folder of a project for the .arb files of its texts. Not needed: without them the app's own are read */
export const TEXTS_FOLDER = 'localizations';
export const PROJECT_FILE = 'project.bist';
const baseName = (p: string) => p.slice(p.lastIndexOf('/') + 1);
const baseId = (p: string) => baseName(p).replace(/\.bist$/i, '');
const folderOf = (p: string) => (p.includes('/') ? p.slice(0, p.indexOf('/')) : '');

/** [file] (path from the folder of the project) is one of its .arb files */
export const isProjectText = (file: string): boolean => /\.arb$/i.test(file) && file === `${TEXTS_FOLDER}/${baseName(file)}`;
/** [file] (path from the folder of the project file [main]) is a part of the project: everything else there is ignored */
export function inProject(file: string, main = PROJECT_FILE): boolean {
  return file === main || PROJECT_FILES.includes(file) || PROJECT_FOLDERS.includes(folderOf(file)) || isProjectText(file);
}
/** Why [file] can't be in the project of [main] */
export const outsideProject = (file: string, main = PROJECT_FILE) =>
  `${file} is not part of the project: beside ${main} only the folders ${PROJECT_FOLDERS.join(', ')} and the files ${PROJECT_FILES.join(', ')} are read, and the .arb files of ${TEXTS_FOLDER}`;

/** [file] is the file of a project */
export const isProjectFile = (file: string): boolean => baseName(file) === PROJECT_FILE;

/** What is missing in the layout of a project; what is wrong in its files is told by [parseBist]. [file]: its project file; [files]: every .bist beside it; [dirs]: the folders there (missing: not checked) */
export function projectIssues(file: string, files: Iterable<string>, dirs?: Iterable<string>): BistIssue[] {
  const out: BistIssue[] = [], top = (message: string) => out.push({ line: 1, col: 1, from: 0, to: 0, message });
  if (dirs) {
    const have = new Set(dirs), missing = PROJECT_FOLDERS.filter((d) => !have.has(d));
    if (missing.length) top(`Missing folder${missing.length > 1 ? 's' : ''} ${missing.join(', ')}: every project has ${PROJECT_FOLDERS.join(', ')} beside ${file} (an empty one: put a .gitkeep in it)`);
  }
  const have = new Set(files), none = PROJECT_FILES.filter((f) => !have.has(f));
  if (none.length) top(`Missing file${none.length > 1 ? 's' : ''} ${none.join(', ')}: every project has ${PROJECT_FILES.join(', ')} beside ${file}`);
  return out;
}

/** The files of a new project: one small item in every folder, to start from */
export function newProjectFiles(name: string): Map<string, string> {
  const q = dartString;
  const item = (group: string, one: string, label: string, steps = "expect('Hello')") =>
    `suite(${q(`${label} 1`)}, id: ${q(one)}, units: [\n  test('Test 1', id: ${q(`${one}.1`)}, ${group === 'workflows' ? "tags: ['main'], " : ''}steps: [\n    ${steps},\n  ]),\n]);\n`;
  const files: [string, string][] = [
    [PROJECT_FILE, `// Every test, suite or sequence in components, screens, workflows is a part of the project by itself\nscript(${q(name)}, id: 'project');\n`],
    ['api/sample_api.bist', "// Fake answers of the API. true: fake, false: the real API\nmockSample() => true;\n\nsampleList() => [\n  mockApi('/sample', enable: mockSample(), body: {'data': []}),\n];\n"],
    ['components/component_1.bist', `// Called by other tests with runTest, not run with the project\n${item('components', 'component_1', 'Component')}`],
    ['data.bist', "// Values the steps read, here with data.customer\ndata(customer: 'BIST');\n"],
    ['screens/screen_1.bist', item('screens', 'screen_1', 'Screen')],
    ['setting.bist', "// Asked before a run; the steps read it with setting.language\nsetting(\n  language: choice('Language', ['en', 'vi'], 'en'),\n);\n"],
    ['workflows/workflow_1.bist', item('workflows', 'workflow_1', 'Workflow', "runTest('component_1.1')")],
  ];
  return new Map(files.map(([p, t]) => [p, formatBist(t)]));
}

export const BIST_LIBRARY_NOTE = 'Only functions for other files: nothing to export';
/** What to say about a file that has no script of its own */
export const bistNote = (r: { holds?: string; unit?: boolean }): string =>
  r.unit ? `A ${r.holds}(…) on its own gives no .json: put it in the folder components, screens or workflows of a project, or in the units of a script(…)`
    : r.holds === 'data' || r.holds === 'setting' ? `The ${r.holds === 'data' ? 'data' : 'settings'} of a project` : BIST_LIBRARY_NOTE;

function syntaxIssue(e: unknown): BistIssue {
  if (e instanceof BistSyntaxError) return issueAt(e.message, e.pos, e.end);
  throw e;
}

interface Loaded { text: string; helpers: Map<string, BistHelper>; scope: Map<string, BistHelper>; imports: BistImport[]; root: Ast | null; file?: string; end: number }
interface Loader { main: Loaded | null; files: Map<string, Loaded>; issues: BistIssue[]; at: Map<string, BistIssue['at']>; top: string; more: (file: string, entry: BistIssue['at']) => Loaded | null }

/** Reads [src] and every file it imports; each file only sees its own functions and those it imports itself */
function loadBist(src: string, o: BistReadOptions): Loader {
  const issues: BistIssue[] = [], files = new Map<string, Loaded>(), at = new Map<string, BistIssue['at']>();
  const top = bistResolve('', o.file ?? '');
  const project = o.project ?? (isProjectFile(top) ? top : undefined);
  const broken = new Set<string>();
  const load = (text: string, path: string, file: string | undefined, chain: string[], entry: BistIssue['at']): Loaded | null => {
    const report = (i: BistIssue) => issues.push(file ? { ...i, file } : i);
    let prog: ReturnType<BistParser['program']>;
    try { prog = new BistParser(lexBist(text)).program(); }
    catch (e) { report(syntaxIssue(e)); return null; }
    const me: Loaded = { text, helpers: prog.helpers, scope: new Map(), imports: [], root: prog.root, file, end: prog.end };
    const plain = new Map<string, BistHelper>();
    const prefixes = new Map<string, string>();
    for (const im of prog.imports) {
      const bad = (m: string) => report(issueAt(m, im.pos, im.end));
      const target = bistResolve(path, im.target);
      const here = entry ?? { line: im.pos.line, col: im.pos.col, from: im.pos.off, to: im.end };
      if (im.as && prefixes.has(im.as) && prefixes.get(im.as) !== target) { bad(`"as ${im.as}" is used for two files: ${prefixes.get(im.as)} and ${target}`); continue; }
      if (im.as) prefixes.set(im.as, target);
      me.imports.push({ file: target, ...(im.as ? { as: im.as } : {}), from: im.pos.off, to: im.end });
      if (project != null) {
        const dir = project.slice(0, project.lastIndexOf('/') + 1);
        if (!target.startsWith(dir) || !inProject(target.slice(dir.length), project.slice(dir.length))) { bad(`Can't import it: ${outsideProject(target, project.slice(dir.length))}`); continue; }
      }
      if (chain.includes(target)) { bad(`Files import each other in a circle: ${[...chain.slice(chain.indexOf(target)), target].join(' → ')} – move what they share to a third file`); continue; }
      let other = files.get(target);
      if (!other && !broken.has(target)) {
        const t = o.read?.(target);
        if (t == null) { bad(o.read ? `File not found: ${target}` : `${im.target} can't be read here – open the folder that holds the files`); continue; }
        at.set(target, here);
        const l = load(t, target, target, [...chain, target], here);
        if (l) files.set(target, (other = l)); else broken.add(target);
      }
      if (!other) continue;
      for (const h of other.helpers.values()) {
        if (im.as) { me.scope.set(`${im.as}.${h.name}`, { ...h, name: `${im.as}.${h.name}`, decl: h.name }); continue; }
        const was = plain.get(h.name);
        if (was && was.file !== h.file) { bad(`${h.name} is declared in both ${was.file} and ${h.file} – import one of them with a name: import '${im.target}' as x;`); continue; }
        plain.set(h.name, h);
      }
    }
    // The file's own functions win over imported ones (as in Dart)
    for (const [k, h] of plain) if (!prog.helpers.has(k)) me.scope.set(k, h);
    for (const h of prog.helpers.values()) { if (file) h.file = file; h.scope = me.scope; me.scope.set(h.name, h); }
    return me;
  };
  const main = load(src, top, undefined, [top], undefined);
  /** A file nothing imports */
  const more = (file: string, entry: BistIssue['at']): Loaded | null => {
    const had = files.get(file);
    if (had || broken.has(file)) return had ?? null;
    const t = o.read?.(file);
    if (t == null) return null;
    at.set(file, entry);
    const l = load(t, file, file, [file], entry);
    if (l) files.set(file, l); else broken.add(file);
    return l;
  };
  return { main, files, issues, at, top, more };
}

const sourceOf = (l: Loaded, file: string): BistSource => ({ file, text: l.text, helpers: [...l.scope.values()], imports: l.imports, library: !l.root });
/** The files of a folder of a project in the order they run: those in [order] first, the others by name */
function inOrder(files: string[], order: string[]): string[] {
  const at = (p: string) => { const i = order.indexOf(p.replace(/\.bist$/i, '')); return i < 0 ? order.length : i; };
  return [...files].sort((a, b) => at(a) - at(b) || (a < b ? -1 : a > b ? 1 : 0));
}
const TITLES: Record<string, string> = { components: 'Components', screens: 'Screens', workflows: 'Workflows' };
/** Folders whose files are in the tree */
const TREE_FOLDERS = Object.keys(TITLES);
/** Id of the suite of the files with `group: '[name]'` */
const groupId = (root: string, name: string) => `${root}.${ascii(name).toLowerCase().split(/[^a-z0-9]+/).filter(Boolean).join('_') || 'group'}`;
interface ProjectItem { folder: string; group?: string; unit: Json }
/** The groups of a project: one suite for each folder that has items, in it one for each `group:` (at the place of its first file) */
function projectUnits(id: string, items: ProjectItem[]): Json[] {
  const out: Json[] = [];
  for (const folder of TREE_FOLDERS) {
    const units: Json[] = [], groups = new Map<string, Json[]>();
    for (const x of items) {
      if (x.folder !== folder) continue;
      if (!x.group) { units.push(x.unit); continue; }
      let g = groups.get(x.group);
      if (!g) {
        groups.set(x.group, (g = []));
        const s = { type: 'suite', id: groupId(id, x.group), name: x.group, units: g };
        kindOf.set(s, 'unit'); groupOf.set(s, { folder, name: x.group });
        units.push(s);
      }
      g.push(x.unit);
    }
    if (!units.length) continue;
    const s = { type: 'suite', id: `${id}.${folder}`, name: TITLES[folder], units };
    kindOf.set(s, 'unit'); groupOf.set(s, { folder });
    out.push(s);
  }
  return out;
}
/** Puts the parts of a script in the usual order */
const sorted = (o: Json): Json => Object.fromEntries(SCRIPT_KEYS.filter((k) => o[k] !== undefined).map((k) => [k, o[k]])) as Json;
/** [now] keeps what is known about [old] (where it is written…) */
function sameAs(old: object, now: Json): Json {
  for (const m of [kindOf, posOf, astOf, viaOf, givenOf] as WeakMap<object, unknown>[]) if (m.has(old)) m.set(now, m.get(old));
  return now;
}

/** What the call of a file of the project gives the JSON: `setting(…)` → `settings` */
const PART: Record<string, 'data' | 'settings'> = { data: 'data', setting: 'settings' };

/** The project of [root], the script(…) of project.bist: its files are read and put in the tree */
function projectScript(root: Json, load: Loader, ev: BistEval, o: BistReadOptions): Json {
  const ast = astOf.get(root)!, dir = load.top.slice(0, load.top.lastIndexOf('/') + 1);
  const entry = { line: ast.pos.line, col: ast.pos.col, from: ast.pos.off, to: ast.end };
  const where = (k: string) => ast.named!.find((x) => x.name === k) ?? ast;
  if (root.units !== undefined) ev.bad(`A project has no units here: the files of ${TREE_FOLDERS.join(', ')} are in it by themselves`, where('units'));
  for (const k of ['data', 'setting']) if (root[PART[k]] !== undefined) ev.bad(`Write it in ${k}.bist, ${k}(name: ${k === 'data' ? "'value'" : "choice('Label', ['a', 'b'], 'a')"});`, where(k));
  if (!o.list) { ev.bad('The files of the project can\'t be read here – open the folder that holds them', ast); return root; }
  const all = [...new Set([...o.list()].filter((p) => p.startsWith(dir)).map((p) => p.slice(dir.length)))].filter((p) => /\.bist$/i.test(p) && p !== PROJECT_FILE && inProject(p));
  const order = givenOf.get(root)?.order ?? [];
  const list = where('order');
  order.forEach((x, i) => {
    if (order.indexOf(x) !== i) ev.bad(`order has '${x}' twice`, list);
    else if (!all.some((p) => p.replace(/\.bist$/i, '') === x && TREE_FOLDERS.includes(folderOf(p)))) ev.bad(`order: no file ${x}.bist${x.endsWith('.bist') ? ' (write it without .bist)' : ''}`, list);
  });
  const inside = <R>(l: Loaded, f: () => R): R => { const { helpers, file } = ev; ev.helpers = l.scope; ev.file = l.file; try { return f(); } finally { ev.helpers = helpers; ev.file = file; } };
  const items: ProjectItem[] = [], out: Json = { ...root };
  delete out.units; delete out.data; delete out.settings;
  for (const p of inOrder(all, order)) {
    const l = load.more(dir + p, entry), folder = folderOf(p), one = PROJECT_FILES.includes(p) ? p.replace('.bist', '') : null;
    if (!l?.root) continue;
    const a = l.root, holds = a.name!, unit = ['test', 'suite', 'sequence'].includes(holds);
    inside(l, () => {
      if (one ? holds !== one : !unit || !TREE_FOLDERS.includes(folder)) {
        ev.bad(one ? `${p} holds ${one}(…), not ${holds}(…)` : !TREE_FOLDERS.includes(folder) ? `${folder}/ only has functions: put ${holds}(…) in ${TREE_FOLDERS.join(', ')}` : holds === 'script' ? `script(…) is only in ${PROJECT_FILE}: write suite(…), sequence(…) or test(…) here` : `${holds}(…) goes in ${holds}.bist`, { pos: a.pos, end: a.pos.off + holds.length });
        return;
      }
      const made = ev.ev(a, {}, 0) as Json | undefined;
      if (!made) return;
      if (one) { const v = made[PART[one]] as Json; if (Object.keys(v).length) out[PART[one]] = v; return; }
      const data = a.named!.find((x) => x.name === 'data');
      if (data) ev.bad('The data of a whole file goes in data.bist (a test inside it can have its own)', data);
      const u = made.id === undefined ? sameAs(made, { type: made.type, id: baseId(p), ...made }) : made;
      const group = givenOf.get(u)?.group;
      if (group !== undefined && !group.trim()) ev.bad('group is empty', a.named!.find((x) => x.name === 'group')!);
      if (u !== made) for (const g of ev.grouped) if (g.unit === made) g.unit = u;
      fileOf.set(u, { file: dir + p, ...(group ? { group } : {}) });
      items.push({ folder, ...(group ? { group } : {}), unit: u });
    });
  }
  const id = out.id as string, names = new Map<string, string>();
  for (const x of items) {
    if (!x.group) continue;
    const gid = groupId(id, x.group), was = names.get(gid), l = load.files.get(fileOf.get(x.unit)!.file)!;
    const bad = (m: string) => inside(l, () => ev.bad(m, l.root!.named!.find((n) => n.name === 'group')!));
    if (was && was !== `${x.folder}\n${x.group}`) bad(`This group and "${was.split('\n')[1]}" of ${was.split('\n')[0]} would have the same id ${gid} – give one another name`);
    if (TREE_FOLDERS.includes(gid.slice(id.length + 1))) bad(`"${x.group}" is the name of a folder – give the group another name`);
    names.set(gid, was ?? `${x.folder}\n${x.group}`);
  }
  out.units = projectUnits(id, items);
  return sameAs(root, sorted(out));
}

/** The names in the `data` of [u] and of what is in it */
function dataNames(u: Json, to = new Set<string>()): Set<string> {
  const add = (map: Json, at: string) => { for (const [k, v] of Object.entries(map)) { to.add(at + k); if (v && typeof v === 'object' && !Array.isArray(v)) add(v as Json, `${at}${k}.`); } };
  add((u.data as Json | undefined) ?? {}, '');
  for (const c of [u.pre, u.units, u.after].flatMap((x) => (Array.isArray(x) ? x : []))) if ((c as Json).type) dataNames(c as Json, to);
  return to;
}
/** A name is in data or in setting, not in both: which one would the steps read? */
function checkTwice(root: Json, settings: Set<string>, ev: BistEval) {
  const look = (u: Json) => {
    const p = posOf.get(u);
    if (p) for (const k of Object.keys((u.data as Json | undefined) ?? {})) if (settings.has(k)) ev.bad(`"${k}" is in data and in setting – give one of them another name`, p);
    for (const c of [u.pre, u.units, u.after].flatMap((x) => (Array.isArray(x) ? x : []))) if ((c as Json).type) look(c as Json);
  };
  if (settings.size) look(root);
}
/** The names in data.bist, setting.bist of the project [file] is in; null: they can't be read here */
export function projectNames(o: BistReadOptions): { data: Set<string>; setting: Set<string> } | null {
  if (!o.project || !o.read) return null;
  const dir = o.project.slice(0, o.project.lastIndexOf('/') + 1);
  const names = (k: string) => {
    const to = new Set<string>();
    const add = (name: string, v: Ast) => { to.add(name); if (k === 'data' && v.k === 'map') for (const { key, value } of v.entries ?? []) if (key.k === 'lit') add(`${name}.${key.v}`, value); };
    try { for (const x of parseProgram(o.read!(`${dir}${k}.bist`) ?? '').root?.named ?? []) add(x.name, x.value); return to; } catch { return null; }
  };
  const data = names('data'), setting = names('setting');
  return data && setting && { data, setting };
}

/** The texts of the app as the project says, read with [o]; [root]: the script(…) of project.bist, when it is the text itself */
export function appTexts(o: BistReadOptions, root?: Ast): BistTexts | null {
  if (!o.texts) return null;
  if (!root && o.project && o.read) try { root = parseProgram(o.read(o.project) ?? '').root ?? undefined; } catch { /* its own problem */ }
  const v = root?.named?.find((x) => x.name === 'texts')?.value;
  return o.texts(v?.k === 'lit' && typeof v.v === 'string' ? v.v : '');
}

/** The script around the one unit of a file */
const aroundUnit = (u: Json, file?: string): Json => { const rest = { type: 'script', id: u.id ?? (file ? baseId(file) : 'script'), name: u.name, units: [u] }; return { bist: formatFor(rest), ...rest }; };

/** Reads a .bist file (Dart subset), the files it imports – for project.bist: every file of the project – into the script JSON. No code is run. */
export function parseBist(src: string, options: BistReadOptions = {}): BistParsed {
  const load = loadBist(src, options), { main, issues, at } = load;
  // A problem in a helper is found by each call of it: said once
  const once = (list: BistIssue[]) => { const seen = new Set<string>(); return list.filter((i) => { const k = `${i.file ?? ''}:${i.from}:${i.message}`; return !seen.has(k) && !!seen.add(k); }); };
  const entry = (list: BistIssue[]) => once(list).map((i) => (i.file && at.get(i.file) ? { ...i, at: at.get(i.file) } : i));
  const end = (json: Json | null, list: BistIssue[], more: Partial<BistParsed> = {}): BistParsed => ({
    json, issues: entry(list), helpers: main ? [...main.scope.values()] : [], files: new Map([...load.files].map(([k, l]) => [k, sourceOf(l, k)])), ...(main?.root ? { holds: main.root.name } : {}), ...more,
  });
  if (!main) return end(null, issues);
  const root = main.root, project = isProjectFile(load.top);
  if (project && root?.name !== 'script') return end(null, issues.length ? issues : [issueAt(`${PROJECT_FILE} holds script('Name', id: 'project');`, root?.pos ?? { line: 1, col: 1, off: 0 }, root ? root.pos.off + root.name!.length : 0)]);
  // Only functions: checked, nothing to export
  if (!root) return end(null, issues, { library: true });
  // A missing import makes every call of it unknown: only say what is wrong with the import
  if (issues.length && !project) return end(null, issues);
  const texts = appTexts(options, root.name === 'script' ? root : undefined);
  const ev = new BistEval(main.scope, false, undefined, texts);
  let out = ev.ev(root, {}, 0) as Json | undefined;
  const done = (json: Json | null, list: BistIssue[], more: Partial<BistParsed> = {}) => end(json, list, { texts, ...more });
  if (!out) return done(null, [...issues, ...ev.issues]);
  if (root.name === 'data' || root.name === 'setting') return done(null, ev.issues, { library: true });
  if (root.name !== 'script') {
    ev.checkGroups([out]);
    const names = projectNames(options);
    if (names) { checkTwice(out, names.setting, ev); ev.checkReads(dataNames(out, names.data), names.setting); }
    fileOf.set(out, { file: load.top, ...(givenOf.get(out)?.group ? { group: givenOf.get(out)!.group } : {}) });
    return done(aroundUnit(out, options.file), ev.issues, { unit: true });
  }
  if (project) {
    out = projectScript(out, load, ev, options);
    // Files that can't be read: what they would hold is missing, so nothing else is said
    if (issues.length) return done(null, issues, { project });
  } else if (out.units === undefined) ev.bad('script needs units: [ … ]', root);
  else if (givenOf.get(out)?.order) ev.bad(`order is only for ${PROJECT_FILE}`, root.named!.find((x) => x.name === 'order')!);
  const whole: object[] = [], look = (u: Json) => { if (fileOf.has(u)) whole.push(u); else if (Array.isArray(u.units)) (u.units as Json[]).forEach(look); };
  if (project) look(out);
  ev.checkGroups(whole);
  const settings = new Set(((out.settings as Json[] | undefined) ?? []).map((s) => s.id as string));
  checkTwice(out, settings, ev);
  ev.checkReads(dataNames(out), settings);
  return done(out, ev.issues, project ? { project } : {});
}

/** Reads the code of one test(…) / suite(…) / sequence(…) (BIST Editor: the code of the selected item) with the file's [helpers] */
export function parseBistUnit(src: string, helpers: BistHelper[] = [], texts: BistTexts | null = null): { json: Json | null; issues: BistIssue[] } {
  let a: Ast;
  try {
    a = new BistParser(lexBist(src)).single();
  } catch (e) {
    return { json: null, issues: [syntaxIssue(e)] };
  }
  const ev = new BistEval(new Map(helpers.map((h) => [h.name, h])), false, undefined, texts);
  const out = ev.ev(a, {}, 0);
  if (!out || typeof out !== 'object' || Array.isArray(out) || kindOf.get(out as object) !== 'unit') {
    if (out !== undefined || !ev.issues.length) ev.bad('Here the code must be one test(…), suite(…) or sequence(…)', a);
    return { json: null, issues: ev.issues };
  }
  ev.checkGroups();
  return { json: ev.issues.length ? null : (out as Json), issues: ev.issues };
}

const lineIndent = (src: string, off: number) => { const s = src.lastIndexOf('\n', off - 1) + 1; return /^[ \t]*/.exec(src.slice(s, off))![0]; };

/** Where a unit of a .bist text is: [path] = [list key, index] pairs from the script (e.g. [['units', 0], ['units', 1]]) */
export interface BistUnitPlace {
  /** The imported file it is written in (missing: the text itself); the offsets are in that file */
  file?: string;
  /** Offsets of its call test(…) / suite(…) / sequence(…) in the text */
  from: number;
  to: number;
  /** Indentation of the line the call starts on */
  ind: string;
  /** Made by a helper: the helper call in the script (edit the helper, not this item) */
  via: { name: string; from: number; to: number; ind: string; file?: string } | null;
  /** It is a whole file of the project: [from]…[to] is all of that file */
  whole?: boolean;
}
let placeCache: { src: string; file?: string; list?: string; texts?: BistTexts | null; r: BistParsed | null } = { src: '', r: null };
/** [parseBist], read once while the text and the files it uses stay the same (do not change the result) */
export function bistParsed(src: string, options: BistReadOptions = {}): BistParsed {
  const c = placeCache, list = isProjectFile(options.file ?? '') && options.list ? [...options.list()].sort().join('\n') : undefined, texts = options.texts?.('') ?? null;
  const fresh = c.r && c.src === src && c.file === options.file && c.list === list && c.texts === texts && !c.r.issues.length && [...(c.r.files ?? [])].every(([k, f]) => options.read?.(k) === f.text);
  if (!fresh) placeCache = { src, file: options.file, list, texts, r: parseBist(src, options) };
  return placeCache.r!;
}
/** The file a parsed unit is the whole of, else undefined */
export const bistUnitFile = (o: object): string | undefined => fileOf.get(o)?.file;
/** The folder a suite of a project stands for; [name]: only its files with `group: '[name]'`. undefined: a unit someone wrote */
export const bistGroup = (o: object): { folder: string; name?: string } | undefined => groupOf.get(o);
/** The file a parsed unit is written in; undefined = the text itself */
export const bistFileOf = (o: object): string | undefined => fileOf.get(o)?.file ?? posOf.get(o)?.file;
export function bistUnitAt(src: string, path: [string, number][], options: BistReadOptions = {}): BistUnitPlace | null {
  const r = bistParsed(src, options);
  let o: unknown = r.issues.length ? null : r.json;
  for (const [k, i] of path) o = o && Array.isArray((o as Json)[k]) ? ((o as Json)[k] as unknown[])[i] : undefined;
  if (!o || typeof o !== 'object') return null;
  const textOf = (f?: string) => (f ? r.files?.get(f)?.text ?? '' : src);
  const p = posOf.get(o as object), v = viaOf.get(o as object);
  if (!p) return null;
  const via = v ? { name: v.name, from: v.pos.off, to: v.end, ind: lineIndent(textOf(v.file), v.pos.off), ...(v.file ? { file: v.file } : {}) } : null;
  if (fileOf.has(o as object)) return { ...(p.file ? { file: p.file } : {}), from: 0, to: textOf(p.file).length, ind: '', via: null, whole: true };
  return { ...(p.file ? { file: p.file } : {}), from: p.pos.off, to: p.end, ind: lineIndent(textOf(p.file), p.pos.off), via };
}

/** [src0]: the list in the text, [olds]: the units it makes – the item of the list that makes olds[j] and nothing else */
function itemOf(src0: Ast, olds: Json[], j: number): Ast | undefined {
  const v = viaOf.get(olds[j]), p = v ?? posOf.get(olds[j]);
  if (!p || (v && olds.filter((x) => viaOf.get(x)?.pos.off === v.pos.off && viaOf.get(x)?.file === v.file).length > 1)) return undefined;
  return src0.items!.find((it) => it.k === 'call' && it.pos.off === p.pos.off);
}

type TextEdit = { from: number; to: number; text: string };
/** [text] from [from] to [to] with the [edits] (places of the whole text) made */
function editText(text: string, edits: TextEdit[], from = 0, to = text.length): string {
  let out = text.slice(from, to);
  for (const e of [...edits].sort((a, b) => b.from - a.from)) out = out.slice(0, e.from - from) + e.text + out.slice(e.to - from);
  return out;
}
/** What to change in the text of [old] so that it is [now]: only other ids and names, written as plain text. null: more than that */
function nameEdits(old: Json, now: Json): TextEdit[] | null {
  const ast = astOf.get(old), out: TextEdit[] = [];
  if (!ast || viaOf.has(old)) return null;
  for (const [k, a] of [['name', ast.args?.[0]], ['id', ast.named?.find((x) => x.name === 'id')?.value]] as [string, Ast | undefined][]) {
    if (old[k] === now[k]) continue;
    if (k === 'id' && !a && typeof now.id === 'string' && ast.args?.[0]) { out.push({ from: ast.args[0].end, to: ast.args[0].end, text: `, id: ${dartString(now.id)}` }); continue; }
    if (typeof now[k] !== 'string' || (a?.k !== 'lit' || typeof a.v !== 'string')) return null;
    out.push({ from: a.pos.off, to: a.end, text: dartString(now[k] as string) });
  }
  for (const k of new Set([...Object.keys(old), ...Object.keys(now)])) {
    if (k === 'name' || k === 'id' || jsonEquals(old[k], now[k])) continue;
    const a = old[k] as Json[], b = now[k] as Json[];
    if (!['pre', 'units', 'after'].includes(k) || !Array.isArray(a) || !Array.isArray(b) || a.length !== b.length) return null;
    for (let i = 0; i < a.length; i++) {
      if (jsonEquals(a[i], b[i])) continue;
      const e = nameEdits(a[i], b[i]);
      if (!e) return null;
      out.push(...e);
    }
  }
  return out;
}

/** Text of a file put into a written Doc as it is: [ind] = indentation of the line it starts on (its next lines are indented from there) */
class RawTexts {
  raws: { text: string; ind: string; trail?: string; tail?: string[]; blank?: boolean }[] = [];
  add(src: string, from: number, to: number): Doc {
    this.raws.push({ text: src.slice(from, to), ind: lineIndent(src, from) });
    return { t: 'atom', s: `\u0003${this.raws.length - 1}\u0003` };
  }
  /** An item of a list with its comments: those above it, the one after its comma; [tail]: those after the last item */
  addItem(src: string, list: Ast, i: number, edits: TextEdit[] = []): Doc {
    const items = list.items!, it = items[i], gap = (k: number) => src.slice(k ? items[k - 1].end : list.pos.off + 1, k < items.length ? items[k].pos.off : list.end - 1);
    const split = (k: number) => {
      const m = k ? /^\s*,(?:[ \t]*(\/\/[^\n]*|\/\*[^\n]*?\*\/)(?=[ \t]*(?:\n|$)))?/.exec(gap(k)) : /^/.exec(gap(k));
      return { trail: m?.[1], own: m ? gap(k).slice(m[0].length) : k < items.length ? '' : gap(k) };
    };
    const lead = split(i).own, at = it.pos.off - (/\S/.test(lead) ? lead.trimStart().length : 0), next = split(i + 1);
    this.raws.push({ text: editText(src, edits, at, it.end), ind: lineIndent(src, it.pos.off), trail: next.trail?.trimEnd(), blank: i > 0 && /^[ \t]*\n[ \t]*\n/.test(lead) });
    return { t: 'atom', s: `\u0003${this.raws.length - 1}\u0003` };
  }
  /** The comments between the last item of [list] and its end stay after [doc] */
  addTail(src: string, list: Ast, doc: Doc) {
    const last = list.items![list.items!.length - 1], own = last && src.slice(last.end, list.end - 1).replace(/^\s*,?[^\n]*/, '');
    if (own && /\S/.test(own) && doc.t === 'atom') this.raws[Number(doc.s.slice(1, -1))].tail = own.trim().split('\n').map((l) => l.trim());
  }
  /** Writes [doc] after [prefix] (the text before it on its line) */
  render(doc: Doc, prefix: string, ind: string): string {
    let text = renderDoc(doc, prefix.length, ind);
    for (let i = 0; i < this.raws.length; i++) {
      const m = `\u0003${i}\u0003`, at = text.indexOf(m);
      if (at < 0) continue;
      const full = prefix + text.slice(0, at), newInd = /^[ \t]*/.exec(full.slice(full.lastIndexOf('\n') + 1))![0];
      const { text: t, ind: oldInd, trail, tail, blank } = this.raws[i];
      const moved = t.split('\n').map((l, k) => (k && l ? newInd + (l.startsWith(oldInd) ? l.slice(oldInd.length) : l.replace(/^[ \t]*/, '')) : l)).join('\n');
      const line = text.lastIndexOf('\n', at - 1) + 1, sep = text[at + m.length] === ',' ? ',' : '';
      const after = (trail ? ' ' + trail : '') + (tail ?? []).map((l) => '\n' + (l ? newInd + l : '')).join('');
      text = text.slice(0, line) + (blank && line && !/\S/.test(text.slice(line, at)) && text[line - 2] !== '[' ? '\n' : '') + text.slice(line, at) + moved + (sep ? sep + after : '') + text.slice(at + m.length + sep.length);
    }
    return text;
  }
}

/** `name: 'x'` of the call [root] in [text] set to [value] (Dart code; null: taken away). A new one goes after the id */
function setArg(text: string, key: string, value: string | null): string {
  const root = parseProgram(text).root!, had = root.named!.find((x) => x.name === key);
  if (had && value != null) return text.slice(0, had.value.pos.off) + value + text.slice(had.value.end);
  if (had) {
    const before = Math.max(...[...root.args!, ...root.named!.map((x) => x.value)].map((a) => a.end).filter((e) => e <= had.pos.off));
    return text.slice(0, before) + text.slice(had.value.end);
  }
  if (value == null) return text;
  const id = root.named!.find((x) => x.name === 'id'), end = id ? id.value.end : root.args![0].end, start = id ? id.pos.off : root.args![0].pos.off;
  // One argument a line: this one too
  const own = !/\S/.test(text.slice(text.lastIndexOf('\n', start - 1) + 1, start));
  return `${text.slice(0, end)},${own ? `\n${lineIndent(text, start)}` : ' '}${key}: ${value}${text.slice(end)}`;
}
const orderText = (order: string[]) => (order.length < 2 ? `[${order.map(dartString).join('')}]` : `[\n${order.map((x) => `  ${dartString(x)},\n`).join('')}]`);

/** What a project (script JSON, with the changes of an editor) holds: null when it has something a project can't have there */
function projectItems(was: Json, now: Json): ProjectItem[] | null {
  const named = new Set<string>(), out: ProjectItem[] = [];
  for (const f of was.units as Json[]) for (const u of f.units as Json[]) if (groupOf.has(u)) named.add(u.id as string);
  const plain = (u: Json) => u.type === 'suite' && Array.isArray(u.units) && Object.keys(u).every((k) => ['type', 'id', 'name', 'units'].includes(k));
  for (const f of (now.units as Json[] | undefined) ?? []) {
    const folder = TREE_FOLDERS.find((d) => f.id === `${was.id}.${d}` || f.id === `${now.id}.${d}`);
    if (!folder || !plain(f) || f.name !== TITLES[folder]) return null;
    for (const u of f.units as Json[]) {
      if (!named.has(u.id as string) && !(u.type === 'suite' && u.id === groupId(now.id as string, String(u.name)))) { out.push({ folder, unit: u }); continue; }
      if (!plain(u) || !String(u.name ?? '').trim()) return null;
      for (const x of u.units as Json[]) out.push({ folder, group: u.name as string, unit: x });
    }
  }
  return out;
}
/** A path in [folder] for the new file of [unit] that no file of [taken] (lower case) has */
function newFile(folder: string, unit: Json, taken: Set<string>): string {
  const slug = (x: unknown) => ascii(String(x ?? '')).split(/[^A-Za-z0-9_-]+/).filter(Boolean).join('_').toLowerCase();
  const base = `${folder}/${slug(unit.id) || slug(unit.name).slice(0, 40) || 'test'}`;
  let p = `${base}.bist`;
  for (let i = 2; taken.has(p.toLowerCase()); i++) p = `${base}_${i}.bist`;
  return p;
}
/** [json] as reading the files again would give it (groups named after what they stand for, an id for every file); null: not possible */
function asRead(r: BistParsed, json: Json): Json | null {
  const old = r.json!;
  if (r.unit) {
    const u = (json.units as Json[] | undefined)?.[0];
    return u && (json.units as Json[]).length === 1 ? { ...aroundUnit(u), ...(u.id === undefined ? { id: old.id } : {}) } : null;
  }
  if (!r.project) return json;
  const items = projectItems(old, json);
  if (!items) return null;
  const taken = new Set([...r.files!.keys()].map((p) => p.toLowerCase()));
  for (const x of items) if (x.unit.id === undefined) { const p = newFile(x.folder, x.unit, taken); taken.add(p); x.unit = { type: x.unit.type, id: baseId(p), ...x.unit }; }
  const { units: _units, ...head } = json;
  for (const k of ['data', 'settings']) if (head[k] && !Object.keys(head[k] as Json).length) delete head[k];
  const now = sorted({ ...head, units: projectUnits(json.id as string, items) });
  return { ...now, bist: formatFor(now) };
}

/** What [patchBistFiles] changed. [files]: path → text of the other files (new ones too); [moved]: old path → new path; [removed]: files to delete */
export interface BistPatch { text: string; files: Map<string, string>; moved: Map<string, string>; removed: string[] }
type PatchOptions = { helpers?: BistHelper[]; /** The code of a new unit: [text] = a file that holds it */ made?: { unit: Json; text: string } } & BistReadOptions;

/**
 * The .bist text [src] changed to hold [json]: only the items whose own fields changed are written again (their lists of
 * steps / units that did not change keep their text, comments and helper calls); the rest of the file stays as it is.
 * null when that is not possible (the file has errors, an item made by a helper changed…) – then write the file with toBist.
 * With several files use [patchBistFiles]: here a change in another one gives null.
 */
export function patchBist(src: string, json: Json, options: PatchOptions = {}): string | null {
  const r = patchBistFiles(src, json, options);
  return r && !r.files.size && !r.moved.size && !r.removed.length ? r.text : null;
}

/** Like [patchBist], each item written in the file it is in. In a project a unit added to a folder gets a file, one taken away loses it */
export function patchBistFiles(src: string, json: Json, options: PatchOptions = {}): BistPatch | null {
  const r = parseBist(src, options);
  if (!r.json || r.issues.length) return null;
  const { texts: _texts, ...plain } = migrate(json);
  const neu = asRead(r, plain);
  if (!neu) return null;
  if (jsonEquals(r.json, neu)) return { text: src, files: new Map(), moved: new Map(), removed: [] };
  // With the text of the items moved, copied or changed deeper inside; when that does not give [json]: only of those that stay in their list
  return patchParsed(src, r, neu, options, true) ?? patchParsed(src, r, neu, options, false);
}
function patchParsed(src: string, r: BistParsed, neu: Json, options: PatchOptions, deep: boolean): BistPatch | null {
  const textOf = (f?: string) => (f ? r.files!.get(f)!.text : src);
  // Every item that has its own text in a list: where a moved or copied one is written from
  const all: { u: Json; list: Ast; i: number; file?: string }[] = [];
  const collect = (o: Json) => {
    for (const k of ['pre', 'units', 'after']) {
      const l = o[k] as Json[] | undefined, list = astOf.get(o)?.named?.find((x) => x.name === k)?.value;
      if (!Array.isArray(l)) continue;
      l.forEach((u, j) => {
        const it = !viaOf.has(o) && list?.k === 'list' ? itemOf(list, l, j) : undefined;
        if (it && !viaOf.has(u)) all.push({ u, list: list!, i: list!.items!.indexOf(it), file: posOf.get(u)?.file });
        if (u?.type && u.type !== 'case') collect(u);
      });
    }
  };
  if (deep) collect(r.json!);
  const writers = new Map<string, BistWriter>();
  const writer = (f?: string) => {
    let w = writers.get(f ?? '');
    if (!w) writers.set(f ?? '', (w = new BistWriter(helperTemplates(f ? r.files!.get(f)!.helpers : options.helpers ?? r.helpers), neu.settings)));
    return w;
  };
  const edits: { file?: string; from: number; to: number; text: string }[] = [];
  const kids = (o: Json, script: boolean) => (script ? ['pre', 'units', 'after'] : o.type === 'case' ? [] : ['units']);
  const head = (o: Json, keys: string[]) => { const h: Json = {}; for (const [k, v] of Object.entries(o)) if (!keys.includes(k)) h[k] = v; return h; };
  const listOf = (o: Json, k: string) => (o[k] as Json[] | undefined) ?? [];
  const diff = (old: Json, now: Json, script: boolean): boolean => {
    if (jsonEquals(old, now)) return true;
    const keys = kids(old, script);
    const same = old.type === now.type && jsonEquals(head(old, keys), head(now, keys)) && keys.every((k) => listOf(old, k).length === listOf(now, k).length);
    if (same && keys.every((k) => jsonEquals(old[k], now[k]) || !swapped(listOf(old, k), listOf(now, k)))) {
      return keys.every((k) => listOf(old, k).every((x, i) => diff(x, listOf(now, k)[i], false)));
    }
    const e = rewrite(old, now, script);
    if (!e) return false;
    edits.push(e);
    return true;
  };
  // The order changed: the list is written again, each unit with its own text and comments
  const swapped = (a: Json[], b: Json[]) => a.some((x, i) => !jsonEquals(x, b[i]) && b.some((y) => jsonEquals(x, y)));
  const rewrite = (old: Json, now: Json, script: boolean): { file?: string; from: number; to: number; text: string } | null => {
    const ast = astOf.get(old), file = posOf.get(old)?.file, text = textOf(file), w = writer(file);
    if (!ast || (!script && viaOf.has(old))) return null;
    const doc = script ? w.script(now) : w.unit(now, '');
    if (doc.t !== 'call') return null;
    const raws = new RawTexts(), raw = (a: Ast) => raws.add(text, a.pos.off, a.end);
    // As it is written: one per line when there is a comma after the last one, else by the width
    const comma = (a: Ast) => /,\s*$/.test(text.slice(a.pos.off, a.end - 1));
    doc.force = comma(ast);
    const unitKeys = script ? ['pre', 'units', 'after'] : ['units'];
    for (const arg of doc.args) {
      if (!arg.name) continue;
      const k = arg.name, src0 = ast.named!.find((x) => x.name === k)?.value;
      if (!src0 || old[k] === undefined) continue;
      if (jsonEquals(old[k], now[k])) { arg.v = raw(src0); continue; }
      if (src0.k === 'list' && arg.v.t === 'list' && comma(src0)) arg.v.force = true;
      // A list of units that changed: units that are the same keep their text (moved, added, deleted units)
      if (unitKeys.includes(k) && src0.k === 'list' && arg.v.t === 'list') {
        const olds = old[k] as Json[], nows = now[k] as Json[], used = new Set<number>(), made = arg.v.items;
        let end: { n: number; doc: Doc | null } = { n: -1, doc: null };
        const take = (same: (x: Json) => boolean, change?: Json) => {
          const j = olds.findIndex((x, jj) => !used.has(jj) && same(x) && itemOf(src0, olds, jj));
          if (j < 0) return null;
          const n = src0.items!.indexOf(itemOf(src0, olds, j)!), it = src0.items![n];
          let inside: TextEdit[] = [];
          if (change) {
            // Its own changes are made in its text; those in other files stay in the list of edits
            const at = edits.length;
            if (!diff(olds[j], change, false)) { edits.length = at; return null; }
            inside = edits.slice(at).filter((e) => e.file === file && e.from >= it.pos.off && e.to <= it.end);
            edits.push(...edits.splice(at).filter((e) => !inside.includes(e)));
          }
          used.add(j);
          const doc = raws.addItem(text, src0, n, inside);
          if (n >= end.n) end = { n, doc };
          return { old: olds[j], doc };
        };
        const items: (Doc | null)[] = nows.map((u, i) => take((x) => jsonEquals(x, u))?.doc ?? null);
        for (let i = 0; i < items.length; i++) {
          if (items[i]) continue;
          const u = nows[i], named = (x: Json) => x.type === u.type && (u.id !== undefined ? x.id === u.id : x.name === u.name);
          const t = deep ? take(named, u) : null;
          items[i] = t?.doc ?? null;
          if (items[i]) continue;
          // From another list, or a copy under other ids
          const from = all.find((x) => x.file === file && jsonEquals(x.u, u)) ?? all.find((x) => x.file === file && nameEdits(x.u, u));
          items[i] = from ? raws.addItem(text, from.list, from.i, nameEdits(from.u, u)!) : made[i];
        }
        if (end.doc) raws.addTail(text, src0, end.doc);
        arg.v = { t: 'list', force: true, items: items as Doc[] };
      }
    }
    const start = ast.pos.off, prefix = text.slice(text.lastIndexOf('\n', start - 1) + 1, start);
    return { ...(file ? { file } : {}), from: start, to: ast.end, text: raws.render(doc, prefix, lineIndent(text, start)) };
  };
  // ---- What to write again ----
  const old = r.json!, out = new Map<string, string>(), moved = new Map<string, string>(), removed: string[] = [];
  const applyEdits = () => { for (const e of edits.splice(0).sort((a, b) => b.from - a.from)) { const t = out.get(e.file ?? '') ?? textOf(e.file); out.set(e.file ?? '', t.slice(0, e.from) + e.text + t.slice(e.to)); } };
  /** Writing a call again leaves out what is not in the JSON: put back */
  const keepArg = (file: string, key: 'group' | 'order' | 'texts', value: string | null) => {
    const t = out.get(file) ?? textOf(file || undefined), has = parseProgram(t).root!.named!.find((x) => x.name === key);
    if (!has !== (value == null) || (has && value != null && t.slice(has.value.pos.off, has.value.end) !== value && !(has.value.k === 'lit' && dartString(has.value.v as string) === value))) out.set(file, setArg(t, key, value));
  };
  if (r.project) {
    const top = bistResolve('', options.file ?? ''), dir = top.slice(0, top.lastIndexOf('/') + 1);
    const known = [...new Set([...(options.list?.() ?? []), ...r.files!.keys()])], taken = new Set(known.map((p) => p.toLowerCase()));
    type Old = ProjectItem & { file: string };
    const olds = projectItems(old, old)!.map((x) => ({ ...x, file: fileOf.get(x.unit)!.file })) as Old[], nows = projectItems(old, neu)!;
    const pairs = new Map<ProjectItem, Old>(), free = new Set(olds);
    const match = (same: (n: ProjectItem, o: Old) => boolean) => { for (const n of nows) if (!pairs.has(n)) for (const o of free) if (same(n, o)) { pairs.set(n, o); free.delete(o); break; } };
    const inside = (u: Json) => u.units ?? u.steps;
    match((n, o) => n.folder === o.folder && jsonEquals(n.unit, o.unit));
    match((n, o) => jsonEquals(n.unit, o.unit));
    match((n, o) => n.unit.id === o.unit.id);
    match((n, o) => n.folder === o.folder && (n.unit.name === o.unit.name || jsonEquals(inside(n.unit), inside(o.unit))) && !nows.some((x) => x.unit.id === o.unit.id));
    // The script, its data and settings
    const head = (j: Json) => { const { units: _u, data: _d, settings: _s, bist: _b, ...x } = j; return x as Json; };
    if (!diff(sameAs(old, { ...head(old), bist: FORMAT }), { ...head(neu), bist: FORMAT }, true)) return null;
    for (const k of ['data', 'settings'] as const) {
      if (jsonEquals(old[k], neu[k])) continue;
      const call = k === 'data' ? 'data' : 'setting', file = `${dir}${call}.bist`, l = r.files!.get(file), text = l?.text ?? '', root = l ? parseProgram(text).root : null;
      const w = writer(l ? file : undefined), raws = new RawTexts(), byName = (j: Json) => new Map<string, unknown>(k === 'data' ? Object.entries(j.data ?? {}) : ((j.settings as Json[] | undefined) ?? []).map((s) => [s.id as string, s]));
      // Values that stay the same keep their text
      const parts = root?.named ?? [], from = root ? text.indexOf('(', root.pos.off) : 0, olds0 = byName(old);
      const seq = { ...root, pos: { ...root?.pos, off: from }, items: parts.map((x) => ({ pos: x.pos, end: x.value.end })) } as Ast, items: Doc[] = [];
      let last: Doc | null = null, lastAt = -1;
      for (const [key, v] of byName(neu)) {
        const code = (at: number) => renderDoc(k === 'data' ? w.val(v, 'data') : w.setting(v as Json, 'settings'), at, '  '), i = parts.findIndex((x) => x.name === key);
        if (i < 0) { items.push({ t: 'atom', s: `${key}: ${code(key.length + 4)}` }); continue; }
        const at = parts[i].value, d = raws.addItem(text, seq, i, jsonEquals(olds0.get(key), v) ? [] : [{ from: at.pos.off, to: at.end, text: code(key.length + 4) }]);
        if (i > lastAt) { last = d; lastAt = i; }
        items.push(d);
      }
      if (last) raws.addTail(text, seq, last);
      const force = items.length > 1 || (!!root && /,\s*$/.test(text.slice(from, root.end - 1)));
      const body = raws.render({ t: 'list', items, force: force && items.length > 0 }, call, '').slice(1, -1);
      out.set(file, root ? `${text.slice(0, from)}(${body})${text.slice(root.end)}` : `${text.trimEnd()}${text.trim() ? '\n' : ''}${call}(${body});\n`);
    }
    // The files that stay
    for (const [n, o] of pairs) if (!diff(o.unit, n.unit, false)) return null;
    // New ones
    const made = new Map<ProjectItem, string>();
    for (const n of nows) {
      if (pairs.has(n)) continue;
      const file = dir + newFile(n.folder, n.unit, new Set([...taken].map((p) => p.slice(dir.length))));
      taken.add(file.toLowerCase());
      const copy = olds.find((o) => jsonEquals(o.unit, n.unit)) ?? olds.find((o) => nameEdits(o.unit, n.unit));
      const part = all.find((x) => jsonEquals(x.u, n.unit)) ?? all.find((x) => nameEdits(x.u, n.unit));
      let text: string;
      if (options.made && jsonEquals(options.made.unit, n.unit)) text = options.made.text;
      else if (copy) text = moveText(editText(textOf(copy.file), nameEdits(copy.unit, n.unit)!), copy.file, file);
      else if (part) text = unitFile(textOf(part.file), part.file ?? top, part.list.items![part.i], new Map((part.file ? r.files!.get(part.file)!.helpers : r.helpers).map((h) => [h.name, h])), file, nameEdits(part.u, n.unit)!);
      else text = renderDoc(new BistWriter([], neu.settings).unit(n.unit, ''), 0, '') + ';\n';
      out.set(file, text);
      made.set(n, file);
    }
    applyEdits();
    for (const o of free) { removed.push(o.file); out.delete(o.file); }
    for (const [n, o] of pairs) if (n.folder !== o.folder) {
      const file = dir + newFile(n.folder, { id: baseId(o.file) }, new Set([...taken].map((p) => p.slice(dir.length))));
      taken.add(file.toLowerCase());
      moved.set(o.file, file);
    }
    for (const n of nows) keepArg(made.get(n) ?? pairs.get(n)!.file, 'group', n.group ? dartString(n.group) : null);
    if (moved.size) {
      const texts = new Map(known.filter((p) => !removed.includes(p)).map((p) => [p, out.get(p === top ? '' : p) ?? (p === top ? src : options.read?.(p) ?? '')] as [string, string]));
      for (const f of made.values()) texts.set(f, out.get(f)!);
      const m = moveBist(texts, moved);
      if ('error' in m) return null;
      for (const [a, b] of moved) { out.set(b, m.files.get(b) ?? texts.get(a)!); out.delete(a); }
      for (const [p, t] of m.files) out.set(p === top ? '' : p, t);
    }
    // The order: written down only when it is not the one of the names
    const place = (n: ProjectItem) => (made.get(n) ?? moved.get(pairs.get(n)!.file) ?? pairs.get(n)!.file).slice(dir.length);
    const flat = (order: string[], folder: string) => {
      const mine = new Map(nows.filter((n) => n.folder === folder).map((n) => [place(n), n]));
      const list = inOrder([...mine.keys()], order).map((p) => ({ folder, group: mine.get(p)!.group, unit: { p } as Json }));
      const go = (u: Json): string[] => (u.p ? [u.p as string] : (u.units as Json[]).flatMap(go));
      return projectUnits('x', list).flatMap(go);
    };
    const want = (folder: string) => nows.filter((n) => n.folder === folder).map(place), right = (order: string[]) => TREE_FOLDERS.every((d) => jsonEquals(flat(order, d), want(d)));
    const was = givenOf.get(old)?.order ?? [], left = new Set(nows.map(place).map((p) => p.replace(/\.bist$/i, '')));
    let order = was.map((x) => (moved.get(`${dir}${x}.bist`)?.slice(dir.length) ?? `${x}.bist`).replace(/\.bist$/i, '')).filter((x) => left.has(x));
    if (!right(order)) order = TREE_FOLDERS.flatMap((d) => (jsonEquals(flat([], d), want(d)) ? [] : want(d).map((p) => p.replace(/\.bist$/i, ''))));
    if (!jsonEquals(order, was)) out.set('', setArg(out.get('') ?? src, 'order', order.length ? orderText(order) : null));
    else if (was.length && !parseProgram(out.get('') ?? src).root!.named!.some((x) => x.name === 'order')) out.set('', setArg(out.get('') ?? src, 'order', orderText(was)));
  } else if (r.unit) {
    const u = (old.units as Json[])[0];
    if (!diff(u, (neu.units as Json[])[0], false)) return null;
    applyEdits();
    const group = givenOf.get(u)?.group;
    keepArg('', 'group', group === undefined ? null : dartString(group));
  } else {
    if (!diff(old, neu, true)) return null;
    applyEdits();
  }
  const was = givenOf.get(old)?.texts;
  if (was !== undefined) keepArg('', 'texts', dartString(was));
  const text = out.get('') ?? src;
  out.delete('');
  for (const [p, t] of out) if (r.files!.get(p)?.text === t) out.delete(p);
  const check = parseBist(text, over(options, out, [...removed, ...moved.keys()]));
  return check.json && !check.issues.length && jsonEquals(check.json, neu) ? { text, files: out, moved, removed } : null;
}
/** [options] with the texts of [files] on top, without the files [gone] */
function over(options: BistReadOptions, files: Map<string, string>, gone: string[] = []): BistReadOptions {
  const { file, project, read, list, texts } = options, off = new Set(gone.filter((p) => !files.has(p)));
  return { file, project, ...(texts ? { texts } : {}), read: (f) => (off.has(f) ? null : files.get(f) ?? read?.(f)), ...(list ? { list: () => new Set([...[...list()].filter((p) => !off.has(p)), ...[...files.keys()].filter(Boolean)]) } : {}) };
}

// ---- Moving an item to a file of its own ----

/** Names called in [a] */
function callsIn(a: Ast, out = new Set<string>()): Set<string> {
  if (a.k === 'call') out.add(a.name!);
  for (const x of [...(a.items ?? []), ...(a.args ?? []), ...(a.entries ?? []).map((e) => e.value), ...(a.named ?? []).map((e) => e.value)]) callsIn(x, out);
  return out;
}
const parseProgram = (text: string) => new BistParser(lexBist(text)).program();
/** Functions of [own] that [names] need, also through each other; the other names stay in [rest] */
function needed(own: Map<string, BistHelper>, names: Iterable<string>): { own: Set<string>; rest: Set<string> } {
  const res = { own: new Set<string>(), rest: new Set<string>() };
  const go = (n: string) => {
    const h = own.get(n);
    if (!h) { if (!sigOf(n)) res.rest.add(n); return; }
    if (res.own.has(n)) return;
    res.own.add(n);
    callsIn(h.body).forEach(go);
  };
  for (const n of names) go(n);
  return res;
}
/** Everything used by the item of a file and the functions it needs */
const usedNames = (p: ReturnType<typeof parseProgram>) => needed(p.helpers, p.root ? callsIn(p.root) : p.helpers.keys());
/** Start of the line of [h] (a function, an item) with the comments right above it */
function declStart(text: string, h: { pos: SrcPos }): number {
  let from = text.lastIndexOf('\n', h.pos.off - 1) + 1;
  for (;;) {
    const prev = text.lastIndexOf('\n', from - 2) + 1;
    if (from === 0 || !/^\s*\/\//.test(text.slice(prev, from))) return from;
    from = prev;
  }
}
function removeDecls(text: string, list: BistHelper[]): string {
  for (const h of [...list].sort((a, b) => b.pos.off - a.pos.off)) text = text.slice(0, declStart(text, h)) + text.slice(h.end).replace(/^[ \t]*\n(\s*\n)?/, '');
  return text;
}
const importLine = (from: string, target: string, as?: string) => `import ${dartString(bistRelative(from, target))}${as ? ` as ${as}` : ''};`;
/** End of the line [off] is on when only a comment follows (it belongs to what is before it) */
const afterComment = (text: string, off: number) => off + (/^[ \t]*\/\/[^\n]*/.exec(text.slice(off))?.[0].length ?? 0);
function addImports(text: string, lines: string[]): string {
  if (!lines.length) return text;
  const old = parseProgram(text).imports, at = old.length ? afterComment(text, old[old.length - 1].end) : 0;
  // Keep a comment at the top of the file above the imports
  const top = at || (/^(?:[ \t]*\/\/[^\n]*\n)+(?=\s*\n)/.exec(text)?.[0].length ?? 0);
  return at ? `${text.slice(0, at)}\n${lines.join('\n')}${text.slice(at)}` : `${text.slice(0, top)}${top ? '\n' : ''}${lines.join('\n')}\n\n${text.slice(top).replace(/^\s*\n/, '')}`;
}
/** The text of the file [from] at the path [to]: its imports lead to the same files */
function moveText(text: string, from: string, to: string): string {
  return editText(text, refsIn(text).imports.filter((i) => bistResolve(to, i.target) !== bistResolve(from, i.target)).map((i) => ({ from: i.from, to: i.to, text: dartString(bistRelative(to, bistResolve(from, i.target))) })));
}

/** New texts of the files changed by [splitBist]; '' = the text given. [notes]: what to look at afterwards */
export type BistRefactor = { files: Map<string, string>; notes: string[] } | { error: string };

/** The call [ast] of the file [me] as the file [target]: with the functions of [me] it needs ([scope]: all it can call) and its imports */
function unitFile(text: string, me: string, ast: Ast, scope: Map<string, BistHelper>, target: string, edits: TextEdit[] = []): string {
  const own = parseProgram(text).helpers, raws = new RawTexts(), ind = lineIndent(text, ast.pos.off);
  const first = !/\S/.test(text.slice(text.lastIndexOf('\n', ast.pos.off - 1) + 1, ast.pos.off));
  raws.raws.push({ text: editText(text, edits, first ? declStart(text, ast) + ind.length : ast.pos.off, ast.end), ind });
  const code = raws.render({ t: 'atom', s: '\u00030\u0003' }, '', '') + ';\n';
  const need = needed(own, callsIn(ast));
  const decls = [...own.values()].filter((h) => need.own.has(h.name)).map((h) => text.slice(declStart(text, h), h.end).trimEnd());
  const lines = new Set<string>();
  for (const n of need.rest) { const h = scope.get(n); if (h?.file && h.file !== me) lines.add(importLine(target, h.file, n.includes('.') ? n.split('.')[0] : undefined)); }
  return [lines.size ? [...lines].join('\n') : '', ...decls, code].filter(Boolean).join('\n\n');
}

/**
 * Moves the unit at [path] to the new file [target] of the project (in components, screens or workflows), with the functions
 * and imports it needs.
 */
export function splitBist(src: string, path: [string, number][], target: string, options: BistReadOptions = {}): BistRefactor {
  target = bistResolve('', target);
  if (!/\.bist$/i.test(target)) target += '.bist';
  const r = parseBist(src, options);
  if (!r.json || r.issues.length) return { error: 'Fix the problems of the file first' };
  const top = bistResolve('', options.file ?? ''), dir = top.slice(0, top.lastIndexOf('/') + 1);
  if (!r.project) return { error: `Only a project has several files of tests: a folder with ${PROJECT_FILE}` };
  if (options.read?.(target) != null || target === top) return { error: `${target} already exists` };
  if (!target.startsWith(dir) || !TREE_FOLDERS.includes(folderOf(target.slice(dir.length)))) return { error: `Put it in ${TREE_FOLDERS.join(', ')}` };
  const at = (j: Json, p: [string, number][]) => p.reduce<Json | undefined>((o, [k, i]) => (o?.[k] as Json[] | undefined)?.[i], j);
  const u = at(r.json, path), ast = u && astOf.get(u);
  if (u && fileOf.has(u)) return { error: `It is already in its own file: ${fileOf.get(u)!.file}` };
  if (!u || !path.length || !ast) return { error: 'Choose a test, suite or sequence' };
  if (viaOf.has(u)) return { error: `It is made by ${viaOf.get(u)!.name}(…) – write it out first` };
  if (u.data !== undefined) return { error: 'It has data of its own, and the data of a whole file goes in data.bist: move that first' };
  const file = posOf.get(u)!.file, text = file ? r.files!.get(file)!.text : src, me = file ?? top;
  const left = JSON.parse(JSON.stringify(r.json)) as Json, from = at(left, path.slice(0, -1))!, [k, i] = path[path.length - 1];
  (from[k] as Json[]).splice(i, 1);
  if (k === 'units' && !(from.units as Json[]).length) return { error: `It is all that "${from.name}" has: move or rename that file instead` };
  if (k !== 'units' && !(from[k] as Json[]).length) delete from[k];
  const p = patchBistFiles(src, left, options);
  if (!p) return { error: "Can't take it out of its file" };
  const made = unitFile(text, me, ast, new Map((file ? r.files!.get(file)!.helpers : r.helpers).map((h) => [h.name, h])), target);

  // Functions nobody needs any more go (not when another file uses them)
  const notes: string[] = [], files = new Map([...(p.text === src ? [] : [['', p.text] as [string, string]]), ...p.files, [target, made]]);
  const need = needed(parseProgram(text).helpers, callsIn(ast)), mine = files.get(file ?? '')!, after = parseProgram(mine), still = usedNames(after).own;
  const id = u.id ?? baseId(target);
  const fine = (f: Map<string, string>) => {
    const back = parseBist(f.get('') ?? src, over(options, f)), find = (x: Json): Json | undefined => (fileOf.get(x)?.file === target ? x : ((x.units as Json[] | undefined) ?? []).map(find).find(Boolean));
    const got = back.issues.length ? undefined : find(back.json!);
    return got && jsonEquals(got, { ...u, id }) ? null : back.issues[0] ? `${back.issues[0].file ? `${back.issues[0].file}: ` : ''}${back.issues[0].message}` : 'the item would not stay the same';
  };
  const clean = dropImports(removeDecls(mine, [...after.helpers.values()].filter((h) => need.own.has(h.name) && !still.has(h.name))), me, [...need.rest].map((n) => r.files!.get(me)?.helpers.find((h) => h.name === n)?.file).filter((f): f is string => !!f));
  const tidy = new Map([...files, [file ?? '', clean] as [string, string]]), all = fine(tidy) == null, bad = all ? null : fine(files);
  if (bad) return { error: `Can't do it: ${bad}` };
  const both = [...need.own].filter((n) => !all || still.has(n));
  if (both.length) notes.push(`${both.join(', ')}: used in both files, so ${target} got a copy – move it to components/common.bist, that both import, if it should stay the same`);
  if (u.id === undefined) notes.push(`The item had no id: it is "${id}" now (the file name)`);
  return { files: all ? tidy : files, notes };
}

/** Removes the imports of [targets] that the text does not use any more */
function dropImports(text: string, me: string, targets: string[]): string {
  const p = parseProgram(text), used = usedNames(p).rest;
  for (const im of [...p.imports].reverse()) {
    const f = bistResolve(me, im.target);
    if (!targets.includes(f)) continue;
    const on = im.as ? [...used].some((n) => n.startsWith(`${im.as}.`)) : used.size && [...used].some((n) => !n.includes('.'));
    if (!on) text = text.slice(0, im.pos.off) + text.slice(afterComment(text, im.end)).replace(/^[ \t]*\n/, '');
  }
  return text.replace(/^\s*\n/, '');
}

/** The imports and runTest('…') of a text, as written; also when the file has errors */
function refsIn(text: string): { imports: { target: string; from: number; to: number }[]; runs: { id: string; from: number; to: number }[] } {
  const imports: { target: string; from: number; to: number }[] = [], runs: { id: string; from: number; to: number }[] = [];
  let toks: Tok[];
  try { toks = lexBist(text); } catch {
    for (const m of text.matchAll(/^([ \t]*import\s+)(['"])([^'"\n]+\.bist)\2/gim)) { const from = m.index! + m[1].length; imports.push({ target: m[3], from, to: from + m[3].length + 2 }); }
    return { imports, runs };
  }
  toks.forEach((t, i) => {
    if (t.t !== 'id') return;
    const a = toks[i + 1], b = toks[i + 2];
    if (t.v === 'import' && a?.t === 'str' && typeof a.v === 'string' && /\.bist$/i.test(a.v)) imports.push({ target: a.v, from: a.pos.off, to: a.end });
    if (t.v === 'runTest' && a?.t === '(' && b?.t === 'str' && typeof b.v === 'string') runs.push({ id: b.v, from: b.pos.off, to: b.end });
  });
  return { imports, runs };
}
/** The files that import [target] ([files]: path → text) */
export function bistImporters(files: Map<string, string>, target: string): string[] {
  return [...files].filter(([p, t]) => p !== target && refsIn(t).imports.some((i) => bistResolve(p, i.target) === target)).map(([p]) => p);
}
/**
 * Renames / moves files ([moves]: old path → new path): the imports that lead to them and their own imports are corrected.
 * An item whose id is its file name gets the new name as id, also in runTest('…').
 * [files]: path → text of every file of the folder. Returns the texts that change, by new path.
 */
export function moveBist(files: Map<string, string>, moves: Map<string, string>): { files: Map<string, string>; notes: string[] } | { error: string } {
  const to = (p: string) => moves.get(p) ?? p, seen = new Map<string, string>();
  for (const p of files.keys()) {
    const q = to(p), was = seen.get(q.toLowerCase());
    if (was) return { error: `${q} already exists` };
    seen.set(q.toLowerCase(), p);
  }
  const notes: string[] = [], ids = new Map<string, string>(), own = new Map<string, { from: number; to: number; id: string }>();
  for (const [p, q] of moves) {
    const text = files.get(p), was = baseId(p), now = baseId(q);
    if (text == null || was === now) continue;
    let root: Ast | null = null;
    try { root = parseProgram(text).root; } catch { /* has errors: only its imports are corrected */ }
    const id = root?.k === 'call' ? root.named?.find((x) => x.name === 'id')?.value : undefined;
    if (id?.k !== 'lit' || id.v !== was) continue;
    if (!/^[A-Za-z0-9_.-]+$/.test(now)) { notes.push(`The id of ${q} is still "${was}": "${now}" can't be an id (letters, digits, _ . - only)`); continue; }
    own.set(p, { from: id.pos.off, to: id.end, id: now });
    ids.set(was, now);
    notes.push(`The id "${was}" is now "${now}" (the same as its file name)`);
  }
  const out = new Map<string, string>();
  for (const [p, text] of files) {
    const refs = refsIn(text), edits: { from: number; to: number; text: string }[] = [];
    for (const i of refs.imports) {
      const want = to(bistResolve(p, i.target));
      if (bistResolve(to(p), i.target) !== want) edits.push({ from: i.from, to: i.to, text: dartString(bistRelative(to(p), want)) });
    }
    for (const r of refs.runs) if (ids.has(r.id)) edits.push({ from: r.from, to: r.to, text: dartString(ids.get(r.id)!) });
    if (isProjectFile(p)) {
      // The files named in its order
      let list: Ast | undefined;
      try { list = parseProgram(text).root?.named?.find((x) => x.name === 'order')?.value; } catch { /* has errors */ }
      for (const x of list?.items ?? []) { const was = x.k === 'lit' ? bistResolve(p, `${x.v}.bist`) : '', want = to(was); if (x.k === 'lit' && want !== was) edits.push({ from: x.pos.off, to: x.end, text: dartString(bistRelative(to(p), want).replace(/\.bist$/i, '')) }); }
    }
    const me = own.get(p);
    if (me) edits.push({ from: me.from, to: me.to, text: dartString(me.id) });
    if (!edits.length) continue;
    let t = text;
    for (const e of edits.sort((a, b) => b.from - a.from)) t = t.slice(0, e.from) + e.text + t.slice(e.to);
    out.set(to(p), t);
  }
  return { files: out, notes };
}

/** How to search: [case] = match case, [word] = whole words (of any language), [regex] = the query is a regular expression */
export interface BistFindOptions { case?: boolean; word?: boolean; regex?: boolean; limit?: number; /** The texts of the app: words it shows are found at the `arb.<key>` that says them */ texts?: BistTexts | null }
/** A place found: [file], [line] and [col] (from 1), [from] / [to] in the text of the file, [text] = the whole line; [with]: what replaces it; [says]: the words are in the text of the app this `arb.<key>` stands for (not replaced here) */
export interface BistHit { file: string; line: number; col: number; from: number; to: number; text: string; with?: string; says?: string }
function findRegex(query: string, o: BistFindOptions): RegExp {
  const src = o.regex ? query : query.replace(/[.*+?^${}()|[\]\\]/g, '\\$&'), flags = 'g' + (o.case ? '' : 'i');
  if (!o.word) return new RegExp(src, flags);
  // \b only knows a-z: "Đăng" has none before it
  try { return new RegExp(`(?<![\\p{L}\\p{M}\\p{N}_])(?:${src})(?![\\p{L}\\p{M}\\p{N}_])`, flags + 'u'); } catch { return new RegExp(`\\b(?:${src})\\b`, flags); }
}
/**
 * Finds [query] in the files ([files]: path → text), line by line. [replace]: every hit also says what would replace it
 * (with [regex]: `$1`, `$&`, `$<name>` are the parts found). [more]: there are more than [limit] hits.
 */
export function findBist(files: Map<string, string>, query: string, options: BistFindOptions = {}, replace?: string): { hits: BistHit[]; more: boolean } | { error: string } {
  const hits: BistHit[] = [], limit = options.limit ?? 2000;
  if (!query) return { hits, more: false };
  let re: RegExp;
  try { re = findRegex(query, options); } catch (e) { return { error: (e as Error).message }; }
  const one = new RegExp(re.source, re.flags.replace('g', 'y'));
  // The words as the app shows them: every arb.<key> that says them in one of the languages
  const says = new Map<string, string>(), t = options.regex ? null : options.texts;
  for (const of of Object.values(t?.of ?? {})) for (const [k, v] of Object.entries(of)) { re.lastIndex = 0; if (!says.has(k) && re.test(v)) says.set(k, v); }
  for (const [file, src] of files) {
    let off = 0, line = 0;
    for (const text of src.split('\n')) {
      line++; re.lastIndex = 0;
      for (let m = re.exec(text); m; m = re.exec(text)) {
        if (!m[0]) { re.lastIndex++; continue; }
        if (hits.length >= limit) return { hits, more: true };
        const hit: BistHit = { file, line, col: m.index + 1, from: off + m.index, to: off + m.index + m[0].length, text };
        if (replace != null) {
          one.lastIndex = m.index;
          const now = options.regex ? text.replace(one, replace) : '';
          hit.with = options.regex ? now.slice(m.index, now.length - (text.length - m.index - m[0].length)) : replace;
        }
        hits.push(hit);
      }
      if (says.size) for (const m of text.matchAll(/(?<![\w.$])arb\.([A-Za-z_]\w*)/g)) {
        const from = off + m.index!, to = from + m[0].length;
        if (!says.has(m[1]) || hits.some((h) => h.file === file && h.from < to && h.to > from)) continue;
        if (hits.length >= limit) return { hits, more: true };
        hits.push({ file, line, col: m.index! + 1, from, to, text, says: says.get(m[1])! });
      }
      off += text.length + 1;
    }
  }
  return { hits, more: false };
}
/**
 * Puts `with` of every hit in its place. [files]: the texts that change. [broken]: files that could be read before and can't
 * be read after it, with their first problem (a quote in a text, a function that another file still calls by its old name…).
 */
export function replaceBist(files: Map<string, string>, hits: BistHit[]): { files: Map<string, string>; broken: { file: string; issue: BistIssue }[] } {
  const out = new Map<string, string>();
  for (const [p, text] of files) {
    let t = text;
    for (const h of hits.filter((x) => x.file === p && x.with != null).sort((a, b) => b.from - a.from)) t = t.slice(0, h.from) + h.with + t.slice(h.to);
    if (t !== text) out.set(p, t);
  }
  const broken: { file: string; issue: BistIssue }[] = [];
  const issue = (p: string, at: (f: string) => string | undefined) => parseBist(at(p)!, { file: p, read: at }).issues[0];
  if (out.size) for (const p of files.keys()) {
    const now = issue(p, (f) => out.get(f) ?? files.get(f));
    if (now && !issue(p, (f) => files.get(f))) broken.push({ file: p, issue: now });
  }
  return { files: out, broken };
}

/** Settings [u] reads, of those of the script */
const settingsOf = (u: Json, root: Json) => { const body = JSON.stringify(u); return ((root.settings as Json[] | undefined) ?? []).filter((s) => body.includes(`{{data.${s.id}}}`) || body.includes(`{{data.${s.id}.`)); };
/**
 * The unit at [path] as a .bist file of its own that needs no other file (a backup, or to use in another script): `suite(…);`,
 * or a script(…) with the settings it reads. Functions of the same file go with it; what comes from other files is written
 * out ([expanded]).
 */
export function exportBist(src: string, path: [string, number][], options: BistReadOptions = {}): { text: string; expanded: boolean } | { error: string } {
  const r = parseBist(src, options);
  if (!r.json || r.issues.length) return { error: 'Fix the problems of the file first' };
  const alone = (t: string) => !refsIn(t).imports.length;
  if (r.unit && !path.length) path = [['units', 0]];
  if (!path.length) return !r.project && alone(src) ? { text: src, expanded: false } : { text: toBist(r.json), expanded: true };
  const u = path.reduce<Json | undefined>((o, [k, i]) => (o?.[k] as Json[] | undefined)?.[i], r.json);
  if (!u) return { error: 'Choose a test, suite or sequence' };
  const uses = settingsOf(u, r.json), id = (u.id as string | undefined) ?? identFrom(String(u.name ?? ''), 'test'), ast = astOf.get(u);
  const around = (code: Json): Json => ({ bist: FORMAT, type: 'script', id, name: u.name, ...(r.json!.appIds ? { appIds: r.json!.appIds } : {}), settings: uses, units: [code] });
  if (ast && !viaOf.has(u)) {
    const file = posOf.get(u)!.file, text = file ? r.files!.get(file)!.text : src;
    let t = unitFile(text, file ?? bistResolve('', options.file ?? ''), ast, new Map((file ? r.files!.get(file)!.helpers : r.helpers).map((h) => [h.name, h])), `export~/${id}.bist`);
    if (alone(t)) {
      if (parseProgram(t).root!.named!.some((x) => x.name === 'group')) t = setArg(t, 'group', null);
      if (!uses.length) return { text: t, expanded: false };
      const a = parseProgram(t).root!, raws = new RawTexts(), doc = new BistWriter([]).script(around({ type: 'case', name: '', steps: [] })) as Extract<Doc, { t: 'call' }>;
      (doc.args.find((x) => x.name === 'units')!.v as ListDoc).items = [raws.add(t, a.pos.off, a.end)];
      return { text: t.slice(0, a.pos.off) + raws.render(doc, '', '') + t.slice(a.end), expanded: false };
    }
  }
  return { text: uses.length ? toBist(around(u)) : `${renderDoc(new BistWriter([]).unit(u, ''), 0, '')};\n`, expanded: true };
}

/**
 * A file that holds a script(…) as a file with the unit it is in another script: a suite; with pre / after units a sequence,
 * so that they still run once; a script around one test, the test. [src] reads without problems and imports no units.
 */
export function scriptToUnit(src: string, options: BistReadOptions = {}): { text: string; unit: Json; settings: Json[]; data?: Json; appIds?: Json } | { error: string } {
  const r = parseBist(src, options);
  if (!r.json || r.issues.length) return { error: r.issues.length ? `The file can't be read: line ${r.issues[0].line}: ${r.issues[0].message}` : r.library ? 'This file has no item, only functions: put it in the folder and import it instead' : 'Not a BIST script' };
  if (r.unit) return { text: src, unit: (r.json.units as Json[])[0], settings: [] };
  const s = r.json, call = astOf.get(s)!, list = (k: string) => (s[k] as Json[] | undefined) ?? [];
  const pre = list('pre'), units = list('units'), after = list('after').filter((u) => !isOff(u));
  const rest = { settings: list('settings'), ...(s.data ? { data: s.data as Json } : {}), ...(s.appIds ? { appIds: s.appIds as Json } : {}) };
  const own = ['writes', 'locale', 'tags'], named = (a: Ast, k: string) => a.named!.find((x) => x.name === k)?.value;
  const raws = new RawTexts(), w = new BistWriter(helperTemplates(r.helpers), s.settings);
  const keep = (d: Doc, a: Ast, keys: string[]) => { if (d.t === 'call') for (const x of d.args) { const v = x.name && keys.includes(x.name) && named(a, x.name); if (v) x.v = raws.add(src, v.pos.off, v.end); } };
  let unit: Json, doc: Doc;
  const u = units[0];
  if (units.length === 1 && !pre.length && !list('after').length && u.name === s.name && (u.id === undefined || u.id === s.id) && !own.some((k) => s[k] !== undefined)) {
    unit = { type: u.type, ...(s.id === undefined ? {} : { id: s.id }), ...u, ...(s.export === undefined ? {} : { export: s.export }) };
    doc = w.unit(unit, '');
    const a = named(call, 'units')?.items?.[0];
    if (a?.k === 'call' && !viaOf.has(u)) keep(doc, a, ['units', 'steps', 'pre', 'after', 'data', 'tags']);
  } else {
    unit = { type: pre.length || after.length ? 'sequence' : 'suite' };
    for (const k of ['id', 'name', 'export', ...own]) if (s[k] !== undefined) unit[k] = s[k];
    if (unit.type === 'suite') unit.units = units;
    else {
      const odd = after.find((x) => x.type !== 'case' || x.manual || x.locale || x.data);
      if (odd) return { error: `"${odd.name}", an after unit of the script, must be a plain test – no suite, manual, locale or data` };
      const steps = after.flatMap((x) => [x.pre, x.steps, x.after].flatMap((y) => (y as Json[] | undefined) ?? []));
      if (steps.length) unit.after = steps;
      unit.units = [...pre, { type: 'suite', name: 'Tests', units }];
    }
    doc = w.unit(unit, '');
    if (doc.t !== 'call') return { error: 'Not a BIST script' };
    if (unit.type === 'suite') keep(doc, call, ['units', 'tags']);
    else {
      const items = (doc.args.find((x) => x.name === 'units')!.v as ListDoc).items, pre0 = named(call, 'pre'), at = pre0?.k === 'list' ? pre0 : null;
      if (at) pre.forEach((_x, i) => { const a = itemOf(at, pre, i); if (a) items[i] = raws.addItem(src, at, at.items!.indexOf(a)); });
      keep(items[items.length - 1], call, ['units']);
      // The steps of the after tests, as they are written
      const after0 = named(call, 'after'), d = doc.args.find((x) => x.name === 'after');
      if (d && after0?.k === 'list' && after.every((x) => !viaOf.has(x) && itemOf(after0, list('after'), list('after').indexOf(x)))) {
        const docs: Doc[] = [];
        for (const x of after) for (const k of ['pre', 'steps', 'after']) { const l = named(astOf.get(x)!, k); if (l?.k === 'list') { l.items!.forEach((_, i) => docs.push(raws.addItem(src, l, i))); if (l.items!.length) raws.addTail(src, l, docs[docs.length - 1]); } else if (l) docs.push(raws.add(src, l.pos.off, l.end)); }
        d.v = { t: 'list', items: docs, force: docs.length > 1 };
      }
    }
  }
  const text = src.slice(0, call.pos.off) + raws.render(doc, '', '') + src.slice(call.end);
  const back = parseBist(text, options), clean = JSON.parse(JSON.stringify(unit)) as Json;
  if (!back.json || back.issues.length || !jsonEquals((back.json.units as Json[])[0], clean)) return { error: back.issues[0]?.message ?? 'The script would not stay the same' };
  return { text, unit: clean, ...rest };
}

/** The item of the file [theirs] (path [from]) in the place [place] of [text] (path [me]), with the functions and imports it needs */
function embed(text: string, me: string, place: { from: number; to: number }, theirs: string, from: string): string | { error: string } {
  const mine = parseProgram(text), other = parseProgram(theirs), root = other.root!, raws = new RawTexts();
  const before = text.slice(text.lastIndexOf('\n', place.from - 1) + 1, place.from);
  const code = raws.render(raws.add(theirs, root.pos.off, root.end), before, lineIndent(text, place.from));
  const need = usedNames(other), add: string[] = [], lines: string[] = [];
  for (const h of other.helpers.values()) {
    if (!need.own.has(h.name)) continue;
    const was = mine.helpers.get(h.name);
    if (!was) add.push(theirs.slice(declStart(theirs, h), h.end).trimEnd());
    else if (text.slice(was.pos.off, was.end) !== theirs.slice(h.pos.off, h.end)) return { error: `Both files have a function ${h.name} and they differ – rename one of them first` };
  }
  for (const im of other.imports) {
    const t = bistResolve(from, im.target);
    if (mine.imports.some((x) => x.as === im.as && bistResolve(me, x.target) === t)) continue;
    if (im.as && (mine.imports.some((x) => x.as === im.as) || mine.helpers.has(im.as))) return { error: `"${im.as}" means something else in ${me || 'this file'} – rename one of them first` };
    lines.push(importLine(me, t, im.as));
  }
  let out = text.slice(0, place.from) + code + text.slice(place.to);
  if (add.length) {
    const p = parseProgram(out), at = [...p.helpers.values()].filter((h) => !p.root || h.pos.off < p.root.pos.off)[0] ?? p.root, off = declStart(out, at!);
    out = `${out.slice(0, off)}${add.join('\n\n')}\n\n${out.slice(off)}`;
  }
  return addImports(out, lines);
}

/**
 * Puts the item of the file [text] (.bist, or the JSON of the app) into the list `units` of the item at [parent], at [index]
 * (in a folder of a project: as a file of its own). Its functions and settings come along. Ids that are already used get a
 * number. [path]: where the new item is.
 */
export function importBist(src: string, parent: [string, number][], index: number, text: string, options: BistReadOptions = {}): { files: Map<string, string>; notes: string[]; path: [string, number][] } | { error: string } {
  const r = parseBist(src, options);
  if (!r.json || r.issues.length) return { error: 'Fix the problems of the open file first' };
  text = text.replace(/\r\n/g, '\n');
  if (/^\s*\{/.test(text)) {
    try { text = toBist(migrate(JSON.parse(text) as Json)); } catch (e) { return { error: `Not a BIST script: ${(e as Error).message}` }; }
  }
  const tmp = 'import~.bist', one = scriptToUnit(text, { file: tmp });
  if ('error' in one) return one;
  const at: [string, number][] = [...parent, ['units', index]], unit = JSON.parse(JSON.stringify(one.unit)) as Json, notes: string[] = [];
  text = one.text;
  if (parseProgram(text).root!.named!.some((x) => x.name === 'group')) text = setArg(text, 'group', null);

  // Written for other apps: taken, but said
  const mine = Object.keys((r.json.appIds as Json | undefined) ?? {}), its = Object.keys(one.appIds ?? {});
  if (its.length && !(mine.length && mine.every((k) => its.includes(k)))) notes.push(`It was written for ${its.join(', ')}: check that it fits this app`);
  // Its settings, data
  const settings = [...((r.json.settings as Json[] | undefined) ?? [])], data: Json = { ...((r.json.data as Json | undefined) ?? {}) };
  for (const s of one.settings) {
    const was = settings.find((x) => x.id === s.id);
    if (!was) settings.push(s);
    else if (!jsonEquals(was, s)) return { error: `The setting "${s.id}" differs from the one of this script – same id, so it must be the same setting` };
  }
  for (const [k, v] of Object.entries(one.data ?? {})) {
    if (!(k in data)) data[k] = v;
    else if (!jsonEquals(data[k], v)) return { error: `The data "${k}" differs from the one of this script – give one of them another name` };
  }

  const taken = new Set<string>(), each = (u: Json, fn: (x: Json) => void) => { fn(u); for (const k of ['pre', 'units', 'after']) for (const c of (u[k] as Json[] | undefined) ?? []) if (c.type) each(c, fn); };
  each(r.json, (x) => { if (x.id) taken.add(x.id as string); });
  const renamed = new Map<string, string>();
  each(unit, (x) => {
    const id = x.id as string | undefined;
    if (!id) return;
    let n = id;
    for (let i = 2; taken.has(n); i++) n = `${id}_${i}`;
    if (n !== id) { renamed.set(id, n); x.id = n; }
    taken.add(n);
  });
  // Items that need a renamed one: the copy it came with
  each(unit, (x) => { if (Array.isArray(x.needs)) x.needs = x.needs.map((n) => renamed.get(n as string) ?? n); });
  if (renamed.size) notes.push(`These ids were already used, so the copies got a number: ${[...renamed].map(([a, b]) => `${a} → ${b}`).join(', ')}`);

  const put = (u: Json): Json | null => {
    const j = JSON.parse(JSON.stringify(r.json)) as Json;
    const o = parent.reduce<Json | undefined>((x, [k, i]) => (x?.[k] as Json[] | undefined)?.[i], j);
    if (!o || o.type === 'case' || !Array.isArray(o.units)) return null;
    o.units.splice(index, 0, u);
    if (settings.length) j.settings = settings;
    if (Object.keys(data).length) j.data = data;
    return j;
  };
  // The new ids in its text; not possible when a function makes the item
  let asWritten = true;
  if (renamed.size) {
    const edits: TextEdit[] = [];
    each((parseBist(text, { file: tmp }).json!.units as Json[])[0], (x) => {
      if (Array.isArray(x.needs) && x.needs.some((n) => renamed.has(n as string))) {
        const list = astOf.get(x)?.named?.find((n) => n.name === 'needs')?.value;
        for (const it of (list?.k === 'list' && !viaOf.has(x) ? list.items ?? [] : [])) {
          const to = it.k === 'lit' ? renamed.get(it.v as string) : undefined;
          if (to) edits.push({ from: it.pos.off, to: it.end, text: dartString(to) });
        }
        if (list?.k !== 'list' || viaOf.has(x) || list.items?.some((it) => it.k !== 'lit')) asWritten = false;
      }
      const id = renamed.get(x.id as string), a = astOf.get(x)?.named?.find((n) => n.name === 'id')?.value;
      if (!id) return;
      if (a?.k === 'lit' && typeof a.v === 'string' && !viaOf.has(x)) edits.push({ from: a.pos.off, to: a.end, text: dartString(id) }); else asWritten = false;
    });
    if (asWritten) text = editText(text, edits);
  }
  if (r.project && !parent.length) return { error: 'Choose a folder of the project, or a suite in it, to put it in' };
  const home = parent.reduce<Json | undefined>((x, [k, i]) => (x?.[k] as Json[] | undefined)?.[i], r.json);
  const done = (p: BistPatch) => ({ files: new Map([['', p.text], ...p.files]), notes, path: at });
  if (home && groupOf.has(home)) {
    const j = put(unit)!, p = (asWritten ? patchBistFiles(src, j, { ...options, made: { unit, text } }) : null) ?? patchBistFiles(src, j, options);
    return p ? done(p) : { error: "It can't be put here" };
  }
  // As it is written: a place is made for it, then its text goes there
  const hole = put({ type: 'case', name: 'import', steps: [] });
  if (!hole) return { error: 'Choose a suite, a sequence or the script to put it in' };
  const made = asWritten ? patchBistFiles(src, hole, options) : null;
  if (made) {
    const o1 = over(options, made.files), place = bistUnitAt(made.text, at, o1);
    if (place && !place.via && !place.whole) {
      const t = embed(place.file ? made.files.get(place.file)! : made.text, place.file ?? bistResolve('', options.file ?? ''), place, text, tmp);
      if (typeof t === 'string') {
        const files = new Map([['', made.text], ...made.files, [place.file ?? '', t]]);
        const back = parseBist(files.get('')!, over(options, new Map([...files].filter(([f]) => f))));
        const o = back.issues.length ? undefined : at.reduce<Json | undefined>((x, [k, i]) => (x?.[k] as Json[] | undefined)?.[i], back.json!);
        if (o && jsonEquals(o, unit)) return { files, notes, path: at };
      }
    }
  }
  // Else written out: without its functions
  const p = patchBistFiles(src, put(unit)!, options);
  if (!p) return { error: "It can't be put here: this place is made by a function. Choose another suite" };
  if (parseProgram(text).helpers.size) notes.push('Its functions were written out as plain steps');
  return done(p);
}

/** Position (line, column, offsets) in the .bist text of each unit / step of the last parse – for jumping from the tree to the code */
export function bistPosition(o: object): { line: number; col: number; from: number; to: number; file?: string } | null {
  const p = posOf.get(o);
  return p ? { line: p.pos.line, col: p.pos.col, from: p.pos.off, to: p.end, ...(p.file ? { file: p.file } : {}) } : null;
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

// ---- Formatting the text as it is written (like `dart format`) ----

type Piece = { s: string; k: string; end: number } | Group;
type BlockKind = 'cond' | 'paren' | 'for' | 'block' | 'switch';
interface Item { label?: boolean; pieces: Piece[]; lead: string[]; trail: string[]; blank: boolean }
interface Group { open: string; items: Item[]; comma: boolean; tail: string[]; end: number; kind?: BlockKind }
const isGroup = (p: Piece): p is Group => 'open' in p;
const isBlock = (p: Piece) => isGroup(p) && (p.kind === 'block' || p.kind === 'switch');
const wordOf = (p?: Piece) => (p && !isGroup(p) && p.k === 'id' ? p.s : '');
const CLOSE: Record<string, string> = { '(': ')', '[': ']', '{': '}' };

/**
 * Formats .bist code (a whole file or one item) and keeps its comments, imports and calls. As in Dart: a comma after the last
 * parameter / item puts each one on its own line; without it they stay on one line while it fits in 110 columns.
 * Text that can't be read (a string or bracket not closed) is returned as it is.
 */
export function formatBist(src: string): string {
  src = src.replace(/\r\n/g, '\n');
  let toks: Tok[];
  try { toks = lexBist(src); } catch { return src; }
  let i = 0, pos = 0;
  // Comments and blank lines in front of the next token
  const gap = () => {
    const text = src.slice(pos, toks[i].pos.off), same: string[] = [], own: string[] = [];
    let rest = text, nl = pos === 0, blank = false;
    for (let m; (m = /^(\s*)(\/\/[^\n]*|\/\*[\s\S]*?\*\/)/.exec(rest)); rest = rest.slice(m[0].length)) {
      if (m[1].includes('\n')) { nl = true; if (!own.length && /\n\s*\n/.test(m[1])) blank = true; else if (/\n\s*\n/.test(m[1])) own.push(''); }
      (nl ? own : same).push(m[2].trimEnd());
    }
    if (/\n\s*\n/.test(rest)) { if (own.length) own.push(''); else blank = true; }
    pos = toks[i].end;
    return { same, own, blank };
  };
  // [kind] cond / for: the ( ) of a block, block / switch: its { }
  const list = (close: string, sep: string, kind?: BlockKind): { items: Item[]; comma: boolean; tail: string[] } => {
    const items: Item[] = [];
    let cur: Item | null = null, comma = false, tail: string[] = [];
    for (;;) {
      const g = gap(), t = toks[i];
      // The } of a block ends the item, with or without a comma
      if (cur && isBlock(cur.pieces[cur.pieces.length - 1]) && ![',', ';', close, 'eof'].includes(t.t) && t.v !== 'else') { items.push(cur); cur = null; comma = true; }
      // A comment on the line of the item before it belongs to that item
      const prev = cur ?? items[items.length - 1];
      if (g.same.length) { if (prev) prev.trail.push(...g.same); else g.own.unshift(...g.same); }
      if (t.t === close || t.t === 'eof') {
        if (t.t !== close) throw new Error('not closed');
        if (cur) items.push(cur);
        tail = g.own.filter((c, k) => c || (k && k < g.own.length - 1));
        return { items, comma, tail };
      }
      if (t.t === sep || ((kind === 'block' || kind === 'switch') && t.t === ';')) { if (!cur) throw new Error('empty item'); cur.lead.push(...g.own.filter(Boolean)); items.push(cur); cur = null; comma = true; i++; continue; }
      if (!cur) { cur = { pieces: [], lead: g.own, trail: [], blank: g.blank && items.length > 0 }; comma = false; } else cur.lead.push(...g.own.filter(Boolean));
      if (CLOSE[t.t]) {
        const before: Piece | undefined = cur.pieces[cur.pieces.length - 1];
        const w = wordOf(before), head = before && isGroup(before) && (before.kind === 'cond' || before.kind === 'for');
        const inner: BlockKind | undefined = t.t === '(' && (kind === 'cond' || kind === 'paren') && (!before || (!isGroup(before) && (before.k === 'op' || before.k === '!'))) ? 'paren' : t.t === '(' && BIST_BLOCKS[w] ? (w === 'for' ? 'for' : 'cond')
          : t.t === '{' && (head || w === 'else') ? (head && wordOf(cur.pieces[cur.pieces.length - 2]) === 'switch' ? 'switch' : 'block') : undefined;
        i++;
        const l = list(CLOSE[t.t], ',', inner);
        cur.pieces.push({ open: t.t, ...l, end: toks[i].end, kind: inner });
        i++;
        continue;
      }
      if (')]}'.includes(t.t)) throw new Error('not open');
      cur.pieces.push({ s: src.slice(t.pos.off, t.end), k: (kind === 'cond' || kind === 'paren' || kind === 'for') && (t.t === '=' || t.t === '&&' || t.t === '||' || COMPARE_OPS.includes(t.t)) ? 'op' : kind === 'for' && t.t === ';' ? ':' : t.t, end: t.end });
      i++;
      // case 'a':
      if (kind === 'switch' && t.t === ':' && ['case', 'default'].includes(wordOf(cur.pieces[0]))) { cur.label = true; items.push(cur); cur = null; }
    }
  };
  const word = (p: Piece) => !isGroup(p) && ['id', 'str', 'num'].includes(p.k);
  const space = (a: Piece | undefined, b: Piece): boolean => {
    if (!a) return false;
    const ka = isGroup(a) ? ')' : a.k, kb = isGroup(b) ? b.open : b.k;
    if (ka === '=>' || kb === '=>' || ka === ':' || ka === 'op' || kb === 'op' || (kb === '(' && !!BIST_BLOCKS[wordOf(a)]) || isBlock(a) || isBlock(b)) return true;
    return (word(a) || ka === '>' || ka === '?' || ka === ')') && (word(b) || (kb === '[' && ka === '>'));
  };
  const flat = (it: Item): string | null => {
    if (it.lead.length || it.trail.length) return null;
    let out = '';
    for (let k = 0; k < it.pieces.length; k++) {
      const p = it.pieces[k], t = isGroup(p) ? flatGroup(p) : p.s;
      if (t == null || t.includes('\n')) return null;
      out += (space(it.pieces[k - 1], p) ? ' ' : '') + t;
    }
    return out;
  };
  const flatGroup = (g: Group): string | null => {
    if (((g.comma || (g.kind && isBlock(g))) && g.items.length) || g.tail.length) return null;
    const parts = g.items.map(flat);
    return parts.some((x) => x == null) ? null : g.open + parts.join(', ') + CLOSE[g.open];
  };
  const lines = (items: Item[], ind: string, end: string): string => items.map((it) => (it.blank ? '\n' : '') + it.lead.map((c) => (c ? ind + c : '') + '\n').join('') + ind + item(it, ind.length, ind, end.length) + end + it.trail.map((c) => ' ' + c).join('')).join('\n');
  const switchLines = (items: Item[], ind: string): string => items.map((it, k) => {
    if (k === 0) it.blank = false;
    return lines([it], it.label ? ind : ind + '  ', it.label ? '' : ',');
  }).join('\n');
  const group = (g: Group, col: number, ind: string, after: number): string => {
    const f = flatGroup(g);
    if (f != null && (g.kind === 'paren' || col + f.length + after <= WIDTH)) return f;
    const close = CLOSE[g.open], last = g.items[g.items.length - 1];
    if (!g.items.length && !g.tail.length) return g.open + close;
    // Hug the last list / map: test('Name', id: 'x', steps: [ … ])
    const lp = last?.pieces[last.pieces.length - 1];
    if (g.open === '(' && !g.comma && !g.tail.length && lp && isGroup(lp) && lp.open !== '(' && !last.lead.length && !last.trail.length && last.pieces.slice(0, -1).every((p) => !isGroup(p))) {
      const before = g.items.slice(0, -1).map(flat);
      if (before.every((x) => x != null)) {
        let head = '(' + before.map((x) => x + ', ').join('');
        last.pieces.slice(0, -1).forEach((p, k) => { head += (space(last.pieces[k - 1], p) ? ' ' : '') + (p as { s: string }).s; });
        if (last.pieces.length > 1 && space(last.pieces[last.pieces.length - 2], lp)) head += ' ';
        if (col + head.length + 1 <= WIDTH) return head + group(lp, col + head.length, ind, after + 1) + ')';
      }
    }
    const ind2 = ind + '  ';
    return g.open + '\n' + [g.items.length ? (g.kind === 'switch' ? switchLines(g.items, ind2) : lines(g.items, ind2, ',')) : '', ...g.tail.map((c) => (c ? ind2 + c : ''))].filter((x, k) => k || x).join('\n') + '\n' + ind + close;
  };
  const item = (it: Item, col: number, ind: string, after: number): string => {
    let out = '';
    it.pieces.forEach((p, k) => {
      if (space(it.pieces[k - 1], p)) out += ' ';
      const nl = out.lastIndexOf('\n');
      // Room the rest of the item needs on the same line
      const rest = k < it.pieces.length - 1 && !it.pieces.slice(k + 1).some(isGroup) ? it.pieces.slice(k + 1).reduce((a, x) => a + (x as { s: string }).s.length + 1, 0) : 0;
      out += isGroup(p) ? group(p, nl < 0 ? col + out.length : out.length - nl - 1, ind, after + rest) : p.s;
    });
    return out;
  };
  try {
    const { items, comma, tail } = list('eof', ';');
    const end = (k: number) => (k < items.length - 1 || comma ? ';' : '');
    const out = items.map((it, k) => lines([it], '', end(k)));
    const text = [...out, ...(tail.length ? [(/\n\s*\n\s*\/[/*]/.test(src.slice(items.length ? items[items.length - 1].pieces.slice(-1)[0].end : 0)) && items.length ? '\n' : '') + tail.join('\n')] : [])].join('\n');
    return src.endsWith('\n') ? text + '\n' : text;
  } catch { return src; }
}

// ---- Texts of the app: arb.<key> ----

/** The .arb files of an app: [of] language → key → message, [base] = the language of the template */
export interface BistTexts {
  base: string;
  of: Record<string, Record<string, string>>;
  /** What the template says about the values in a message: key → name → its type, format */
  values: Record<string, Record<string, { type?: string; format?: string }>>;
  /** `use-escaping: true` in l10n.yaml: '…' in a message is text as it is */
  escaping?: boolean;
}
/** The language of an .arb file: its `@@locale`, or the end of its name: `app_zh_Hant.arb` → `zh-Hant` */
function arbLocale(name: string, json: Json): string | null {
  if (typeof json['@@locale'] === 'string') return (json['@@locale'] as string).replace(/_/g, '-');
  const m = /(?:^|_)([a-z]{2,3}(?:_[A-Z][a-z]{3})?(?:_(?:[A-Z]{2}|\d{3}))?)\.arb$/.exec(baseName(name));
  return m ? m[1].replace(/_/g, '-') : null;
}
/** Reads the .arb files of an app. [template]: the name of the one the others are translated from (missing: the one with the most keys) */
export function readTexts(files: Iterable<{ name: string; text: string }>, template?: string, escaping = false): BistTexts | { error: string } {
  const of: BistTexts['of'] = {}, values: BistTexts['values'] = {}, raw = new Map<string, Json>();
  let base = '';
  for (const { name, text } of files) {
    let json: Json;
    try { json = JSON.parse(text.replace(/^\uFEFF/, '')) as Json; } catch (e) { return { error: `${name}: not valid JSON (${(e as Error).message})` }; }
    const l = arbLocale(name, json);
    if (!l) return { error: `${name}: the language is not known – name it like app_en.arb` };
    of[l] = Object.fromEntries(Object.entries(json).filter(([k, v]) => !k.startsWith('@') && typeof v === 'string')) as Record<string, string>;
    raw.set(l, json);
    if (template && baseName(name) === baseName(template)) base = l;
  }
  const all = Object.keys(of);
  if (!all.length) return { error: 'no .arb files' };
  if (template && !base) return { error: `${template} is not there` };
  // The template also says what the values in a message are (`@key`): it wins when the others have all its texts too
  const keys = (l: string) => Object.keys(raw.get(l)!).length;
  base ||= all.reduce((a, b) => (keys(b) > keys(a) ? b : a));
  for (const [k, v] of Object.entries(raw.get(base)!)) {
    const p = k.startsWith('@') && !k.startsWith('@@') ? (v as Json | null)?.placeholders : null;
    if (p && typeof p === 'object') values[k.slice(1)] = Object.fromEntries(Object.entries(p).map(([n, x]) => [n, { ...(x as object) }]));
  }
  return { base, of, values, ...(escaping ? { escaping } : {}) };
}
/** What l10n.yaml says: where the .arb files are and which one is the template */
export function readL10nYaml(text: string): { dir: string; template: string; escaping: boolean } {
  const v = (k: string) => new RegExp(`^${k}:[ \\t]*(.*)$`, 'm').exec(text)?.[1].replace(/\s+#.*$/, '').trim().replace(/^(['"])(.*)\1$/, '$2');
  return { dir: v('arb-dir') || 'lib/l10n', template: v('template-arb-file') || 'app_en.arb', escaping: v('use-escaping') === 'true' };
}
/** The language of [t] that is [locale], else null */
export const textsLocale = (t: BistTexts, locale: string): string | null => Object.keys(t.of).find((l) => sameLocale(l, locale)) ?? null;

/** [path] seen from the folder [dir] (both with `/`), without `.` and `..` inside: `test/bist` + `../../lib` → `lib`; it can start with `..` */
function pathFrom(dir: string, path: string): string {
  const out: string[] = [];
  for (const p of `${dir}/${path}`.split('/')) if (p === '..' && out.length && out[out.length - 1] !== '..') out.pop(); else if (p && p !== '.') out.push(p);
  return out.join('/');
}
/**
 * The texts among the [files] of an app (its .arb files, l10n.yaml: path → text, all from the same folder) for the project in
 * [dir]: those in its folder localizations, else those of [pattern], the `texts:` of project.bist, else those of the nearest l10n.yaml above it, else the only .arb files.
 */
export function findAppTexts(files: Map<string, string>, dir = '', pattern = ''): BistTexts | { error: string } | null {
  const dirOf = (p: string) => p.slice(0, Math.max(0, p.lastIndexOf('/')));
  const at = (d: string, ok: (name: string) => boolean = () => true) => [...files].filter(([p]) => p.endsWith('.arb') && dirOf(p) === d && ok(baseName(p))).sort(([x], [y]) => (x < y ? -1 : 1)).map(([name, text]) => ({ name, text }));
  const own = at(pathFrom(dir, TEXTS_FOLDER));
  if (own.length) return readTexts(own);
  if (pattern) {
    const p = pathFrom(dir, pattern), [a, z] = baseName(p).split('{locale}');
    if (z === undefined) return { error: `texts: '${pattern}' needs {locale} in the file name: '../lib/l10n/app_{locale}.arb'` };
    const list = at(dirOf(p), (n) => n.startsWith(a) && n.endsWith(z) && n.length > a.length + z.length);
    return list.length ? readTexts(list) : { error: `texts: no file ${pattern}` };
  }
  for (let d = pathFrom(dir, ''), i = 0; i < 12; d = pathFrom(d, '..'), i++) {
    const yaml = files.get(d ? `${d}/l10n.yaml` : 'l10n.yaml');
    if (yaml === undefined) continue;
    const c = readL10nYaml(yaml), list = at(pathFrom(d, c.dir));
    return list.length ? readTexts(list, c.template, c.escaping) : null;
  }
  const dirs = [...new Set([...files.keys()].filter((p) => p.endsWith('.arb')).map(dirOf))];
  if (!dirs.length) return null;
  return dirs.length === 1 ? readTexts(at(dirs[0])) : { error: `.arb files in several folders (${dirs.slice(0, 3).join(', ')}): write texts: '…/app_{locale}.arb' in ${PROJECT_FILE}` };
}

type Deflate = (data: Uint8Array, path: string) => Uint8Array | undefined;
/** A .zip of [[path, text]]; [deflate] (raw, no header) makes it smaller, without it the files are stored as they are */
function zipOf(list: [string, string][], deflate?: Deflate): Uint8Array {
  const enc = new TextEncoder(), out: Uint8Array[] = [], dir: Uint8Array[] = [], now = new Date();
  const crcOf = (b: Uint8Array) => { let c = ~0; for (const x of b) { c ^= x; for (let i = 0; i < 8; i++) c = (c >>> 1) ^ (0xedb88320 & -(c & 1)); } return ~c >>> 0; };
  const date = ((now.getFullYear() - 1980) << 9) | ((now.getMonth() + 1) << 5) | now.getDate(), time = (now.getHours() << 11) | (now.getMinutes() << 5) | (now.getSeconds() >> 1);
  const block = (sig: number, ...f: [number, number][]) => { const v = new DataView(new ArrayBuffer(4 + f.reduce((a, [n]) => a + n, 0))); v.setUint32(0, sig, true); let o = 4; for (const [n, x] of f) { if (n === 2) v.setUint16(o, x, true); else v.setUint32(o, x, true); o += n; } return new Uint8Array(v.buffer); };
  let at = 0, dirSize = 0;
  for (const [path, text] of list) {
    const name = enc.encode(path), raw = enc.encode(text), crc = crcOf(raw), small = deflate?.(raw, path), data = small && small.length < raw.length ? small : raw;
    // 0x0800: the names are UTF-8
    const same: [number, number][] = [[2, 20], [2, 0x0800], [2, data === raw ? 0 : 8], [2, time], [2, date], [4, crc], [4, data.length], [4, raw.length], [2, name.length], [2, 0]];
    out.push(block(0x04034b50, ...same), name, data);
    const d = block(0x02014b50, [2, 20], ...same, [2, 0], [2, 0], [2, 0], [4, 0], [4, at]);
    dir.push(d, name); dirSize += d.length + name.length;
    at += 30 + name.length + data.length;
  }
  const all = [...out, ...dir, block(0x06054b50, [2, 0], [2, 0], [2, list.length], [2, list.length], [4, dirSize], [4, at], [2, 0])];
  const zip = new Uint8Array(all.reduce((a, x) => a + x.length, 0));
  let o = 0; for (const x of all) { zip.set(x, o); o += x.length; }
  return zip;
}
/** The .zip of [files] (path → text). A folder every project has stays in it when it is empty: with a .gitkeep, as on disk */
export function projectZip(files: Map<string, string>, deflate?: Deflate): Uint8Array {
  const list: [string, string][] = [...files];
  for (const p of files.keys()) if (isProjectFile(p)) {
    const at = p.slice(0, -PROJECT_FILE.length);
    for (const d of PROJECT_FOLDERS) if (![...files.keys()].some((f) => f.startsWith(`${at}${d}/`))) list.push([`${at}${d}/.gitkeep`, '']);
  }
  return zipOf(list, deflate);
}
const BUILD_LINE = /^\/\/ Build: .*\n/;
/**
 * The files of a project to give out with a build: [files] (path → text) with the [arbs] of the app in its folder localizations.
 * [build]: which build they belong to, written on the first line of project.bist
 */
export function packProject(files: Map<string, string>, arbs: { name: string; text: string }[], build = ''): Map<string, string> {
  const out = new Map([...files].filter(([p]) => inProject(p)));
  if (![...out.keys()].some(isProjectText)) for (const a of arbs) out.set(`${TEXTS_FOLDER}/${a.name}`, a.text);
  const main = (out.get(PROJECT_FILE) ?? '').replace(BUILD_LINE, '');
  out.set(PROJECT_FILE, build ? `// Build: ${build.replace(/\s+/g, ' ').trim()}\n${main}` : main);
  return new Map([...out].sort(([a], [b]) => (a < b ? -1 : 1)));
}

type ArbPart = string | { value: string } | { value: string; kind: 'plural' | 'select'; cases: Record<string, ArbPart[]> };
const arbParsed = new Map<string, ArbPart[] | null>();
/** The parts of an ICU message, as gen-l10n reads it; null: it can't be read */
function arbParts(msg: string, escaping?: boolean): ArbPart[] | null {
  const id = (escaping ? "'" : ' ') + msg, had = arbParsed.get(id);
  if (had !== undefined) return had;
  let i = 0;
  const name = () => { const m = /^\s*([A-Za-z_=][A-Za-z0-9_=]*)\s*/.exec(msg.slice(i)); if (!m) throw new Error('name'); i += m[0].length; return m[1]; };
  const want = (c: string) => { if (msg[i] !== c) throw new Error(c); i++; };
  const parts = (inner: boolean): ArbPart[] => {
    const out: ArbPart[] = [];
    let text = '';
    const flush = () => { if (text) out.push(text); text = ''; };
    while (i < msg.length && !(inner && msg[i] === '}')) {
      if (escaping && msg[i] === "'") {
        if (msg[i + 1] === "'") { text += "'"; i += 2; continue; }
        const j = msg.indexOf("'", i + 1);
        if (j < 0) throw new Error("'");
        text += msg.slice(i + 1, j); i = j + 1;
        continue;
      }
      if (msg[i] !== '{') { text += msg[i++]; continue; }
      flush(); i++;
      const value = name();
      if (msg[i] === '}') { i++; out.push({ value }); continue; }
      want(',');
      const kind = name();
      if (kind !== 'plural' && kind !== 'select') throw new Error(kind);
      want(',');
      const cases: Record<string, ArbPart[]> = {};
      while (/^\s*[^\s}]/.test(msg.slice(i))) { const k = name(); want('{'); cases[k] = parts(true); want('}'); }
      i += /^\s*/.exec(msg.slice(i))![0].length;
      want('}');
      out.push({ value, kind, cases });
    }
    flush();
    return out;
  };
  let r: ArbPart[] | null;
  try { r = parts(false); } catch { r = null; }
  arbParsed.set(id, r);
  return r;
}
/** The values a text needs, in the order the function of the app has them */
export function arbParams(t: BistTexts, key: string): string[] {
  const out = new Set(Object.keys(t.values[key] ?? {}));
  const look = (l: ArbPart[]) => { for (const p of l) if (typeof p !== 'string') { out.add(p.value); if ('kind' in p) Object.values(p.cases).forEach(look); } };
  look(arbParts(t.of[t.base][key] ?? '', t.escaping) ?? []);
  return [...out];
}
/** The text of [key] in [locale] with the values [args]; that of the template where it is not translated ([missing]), as in the app */
export function arbText(t: BistTexts, key: string, locale: string, args: Record<string, string | number> = {}): { text: string; missing?: boolean } | { error: string } {
  const own = t.of[locale]?.[key], msg = own ?? t.of[t.base][key], lang = own === undefined ? t.base : locale;
  if (msg === undefined) return { error: 'no such text' };
  const parts = arbParts(msg, t.escaping);
  if (!parts) return { error: `the text "${msg}" (${lang}) can't be read` };
  const write = (l: ArbPart[]): string => l.map((p) => {
    if (typeof p === 'string') return p;
    const v = args[p.value];
    if (!('kind' in p)) {
      const format = t.values[key]?.[p.value]?.format;
      if (typeof v !== 'number' || !format) return String(v ?? `{${p.value}}`);
      if (format !== 'decimalPattern') throw new Error(`the app formats ${p.value} – give it as the text shown, e.g. ${p.value}: '${v}'`);
      return new Intl.NumberFormat(lang).format(v);
    }
    if (p.kind === 'select') return write(p.cases[String(v)] ?? p.cases.other ?? []);
    if (v === undefined) return write(p.cases.other ?? []);
    if (typeof v !== 'number') throw new Error(`${p.value} must be a number: the text depends on it`);
    const exact = ['zero', 'one', 'two'][v];
    return write(p.cases[`=${v}`] ?? (exact && p.cases[exact]) ?? p.cases[new Intl.PluralRules(lang).select(v)] ?? p.cases.other ?? []);
  }).join('');
  try { return { text: write(parts).trim(), ...(own === undefined ? { missing: true } : {}) }; } catch (e) { return { error: (e as Error).message }; }
}
/** `added(name: 'Tea')`: how a text is written, also its name in the JSON. No { } in it: it goes in {{ }} */
function arbCode(key: string, args: Record<string, string | number>): string {
  const names = Object.keys(args);
  const value = (v: string | number) => {
    if (typeof v === 'number') return String(v);
    const d = valueDoc(v) as { t: 'atom'; s: string };
    return /[{}]/.test(d.s) ? `'${v.replace(/[^\x20-\x7e\u00a0-\uffff]|[{}'\\$]/g, (c) => `\\u${c.charCodeAt(0).toString(16).padStart(4, '0')}`)}'` : d.s;
  };
  return names.length ? `${key}(${names.map((k) => `${k}: ${value(args[k])}`).join(', ')})` : key;
}
/** `added(name: 'Tea')` → what it calls; null: not that */
function arbAst(code: string): Ast | null {
  try {
    const p = new BistParser(lexBist(`arb.${code}`)), a = p.expr();
    return p.peek().t === 'eof' && a.k === 'member' && a.name!.startsWith('arb.') ? a : null;
  } catch { return null; }
}
/** The text a step finds by, and whether all of it must be the same (`match:` not written) */
function labelsOf(a: Ast): { at: Ast; whole: boolean }[] {
  const sig = Object.hasOwn(BIST_SIGNATURES, a.name!) ? BIST_SIGNATURES[a.name!] : undefined;
  if (sig?.kind !== 'step' || !FIELDS[a.name!]?.find) return [];
  const whole = !a.named!.some((x) => x.name === 'match');
  return [sig.text ? a.args![sig.pos.length] : undefined, a.named!.find((y) => y.name === 'label')?.value].flatMap((at) => (at ? [{ at, whole }] : []));
}
const insideOf = (a: Ast) => [...(a.args ?? []), ...(a.items ?? []), ...(a.named ?? []).map((y) => y.value), ...(a.entries ?? []).map((y) => y.value)];
/** The parameters of the functions in [srcs] a step finds by: `open(tab) => [tap(tab)]` → open: [{whole: true}] */
export function arbHelpers(srcs: string[]): Map<string, ({ whole: boolean } | undefined)[]> {
  const out = new Map<string, ({ whole: boolean } | undefined)[]>(), all = srcs.flatMap((s) => { try { return [...parseProgram(s).helpers]; } catch { return []; } });
  for (let more = true; more;) {
    more = false;
    for (const [name, h] of all) {
      const seen = out.get(name) ?? [];
      const use = (at: Ast, whole: boolean) => {
        const i = at.k === 'ref' ? h.params.indexOf(at.name!) : -1;
        if (i < 0 || (seen[i] && (seen[i]!.whole === whole || !seen[i]!.whole))) return;
        seen[i] = { whole }; out.set(name, seen); more = true;
      };
      const look = (a: Ast) => {
        if (a.k === 'call') { for (const x of labelsOf(a)) use(x.at, x.whole); a.args!.forEach((x, i) => { const p = out.get(a.name!)?.[i]; if (p) use(x, p.whole); }); }
        insideOf(a).forEach(look);
      };
      look(h.body);
    }
  }
  return out;
}
/** The texts written in [src] that are texts of the app in [locale] → `arb.<key>`: those that are one text only. [unsure]: the others to look at. [helpers]: the functions of the other files ([arbHelpers]) */
export function toArb(src: string, t: BistTexts, locale: string, helpers = arbHelpers([src])): { text: string; changed: number; unsure: { line: number; text: string; keys: string[] }[]; unknown: { line: number; text: string }[] } {
  const l = textsLocale(t, locale) ?? t.base, by = new Map<string, string[]>(), forms: { key: string; re: RegExp; params: string[] }[] = [];
  for (const key of Object.keys(t.of[t.base])) {
    const parts = arbParts(t.of[l][key] ?? t.of[t.base][key], t.escaping) ?? [];
    if (parts.every((p) => typeof p === 'string')) { const x = parts.join('').trim(); if (x) by.set(x, [...(by.get(x) ?? []), key]); continue; }
    if (parts.some((p) => typeof p !== 'string' && 'kind' in p) || !parts.some((p) => typeof p === 'string' && /\p{L}/u.test(p))) continue;
    forms.push({ key, params: parts.flatMap((p) => (typeof p === 'string' ? [] : [p.value])), re: new RegExp(`^${parts.map((p) => (typeof p === 'string' ? p.replace(/[.*+?^${}()|[\]\\]/g, '\\$&') : '(.+?)')).join('')}$`, 's') });
  }
  const edits: { from: number; to: number; text: string }[] = [], unsure: { line: number; text: string; keys: string[] }[] = [], unknown: { line: number; text: string }[] = [];
  const text = (a: Ast, whole: boolean) => {
    if (a.k !== 'lit' || typeof a.v !== 'string' || !/\p{L}/u.test(a.v.replace(VALUE_PATTERN, ''))) return;
    const keys = by.get(a.v.trim()) ?? [], line = a.pos.line;
    // Several keys with the same text in every language: any of them is right
    const says = (k: string) => JSON.stringify(Object.keys(t.of).map((x) => t.of[x][k] ?? null));
    // Only a part of what is shown: other languages may put it in other words
    if (!whole) { if (keys.length) unsure.push({ line, text: a.v, keys: keys.map((k) => `arb.${k}`).slice(0, 5) }); return; }
    if (keys.length && keys.every((k) => says(k) === says(keys[0]))) return void edits.push({ from: a.pos.off, to: a.end, text: `arb.${keys[0]}` });
    const like = keys.length ? keys.map((k) => `arb.${k}`) : forms.flatMap((f) => { const m = f.re.exec(a.v as string); return m ? [`arb.${f.key}(${f.params.map((p, i) => `${p}: ${dartString(m[i + 1])}`).join(', ')})`] : []; });
    if (like.length) unsure.push({ line, text: a.v, keys: like.slice(0, 5) }); else unknown.push({ line, text: a.v });
  };
  const look = (a: Ast) => {
    if (a.k === 'call') {
      for (const x of labelsOf(a)) text(x.at, x.whole);
      a.args!.forEach((x, i) => { const p = helpers.get(a.name!)?.[i]; if (p) text(x, p.whole); });
    }
    insideOf(a).forEach(look);
  };
  const p = parseProgram(src);
  for (const h of p.helpers.values()) look(h.body);
  if (p.root) look(p.root);
  let out = src;
  const once = [...new Map(edits.map((e) => [e.from, e])).values()].sort((a, b) => b.from - a.from);
  for (const e of once) out = out.slice(0, e.from) + e.text + out.slice(e.to);
  return { text: out, changed: once.length, unsure, unknown };
}
/** Each `arb.<key>` written in [src] that is a text of the app, and what it says in [locale] ([missing]: not translated, that of the template) */
export function arbMarks(src: string, t: BistTexts, locale: string): { from: number; to: number; key: string; text: string; missing?: boolean }[] {
  const l = textsLocale(t, locale) ?? t.base, out: { from: number; to: number; key: string; text: string; missing?: boolean }[] = [];
  for (const m of src.matchAll(/(?<![\w.$])arb\.([A-Za-z_]\w*)(\((?:[^()'"]|'(?:[^'\\]|\\.)*'|"(?:[^"\\]|\\.)*")*\))?/g)) {
    const key = m[1];
    if (!Object.hasOwn(t.of[t.base], key)) continue;
    const args: Record<string, string | number> = {};
    for (const x of (m[2] && arbAst(key + m[2])?.named) || []) try { args[x.name] = new BistEval(new Map(), true).ev(x.value, {}, 0) as string | number; } catch { /* a value known when the test runs */ }
    let r = arbText(t, key, l, args);
    if ('error' in r) r = arbText(t, key, l);
    if (!('error' in r)) out.push({ from: m.index!, to: m.index! + m[0].length, key, text: r.text, ...(r.missing ? { missing: true } : {}) });
  }
  return out;
}
/** Every `{{arb.…}}` in [json]: what is in the braces after `arb.` */
export function arbUses(json: unknown): string[] {
  const out = new Set<string>();
  const look = (v: unknown): void => {
    if (typeof v === 'string') for (const m of v.matchAll(/\{\{arb\.([^{}]+)\}\}/g)) out.add(m[1]);
    else if (Array.isArray(v)) v.forEach(look);
    else if (v && typeof v === 'object') for (const [k, x] of Object.entries(v)) if (k !== 'texts') look(x);
  };
  look(json);
  return [...out].sort();
}
/**
 * [json] with the `texts` its steps read, in the languages it runs in (those of `locales`, else its `locale`, else all of
 * the app's). [warnings]: languages without a translation, or without a file.
 */
export function withTexts(json: Json, t: BistTexts | null): { json: Json; warnings: string[] } {
  const { texts: _old, ...rest } = json, uses = arbUses(rest), warnings: string[] = [];
  const asked = (rest.locales ?? (rest.locale ? [rest.locale] : null)) as string[] | null, names: [string, string][] = [];
  if (t) for (const l of asked ?? Object.keys(t.of)) {
    const own = textsLocale(t, l) ?? textsLocale(t, l.split(/[-_]/)[0]);
    if (own) names.push([l, own]); else if (uses.length || rest.locales) warnings.push(`the app has no texts in ${l} (there are ${Object.keys(t.of).join(', ')})`);
  }
  if (!uses.length) return { json: rest, warnings };
  const missing = new Map<string, Set<string>>();
  const texts = Object.fromEntries(uses.map((code) => {
    const a = t && arbAst(code), of: Record<string, string> = {}, args: Record<string, string | number> = {};
    for (const x of a?.named ?? []) args[x.name] = new BistEval(new Map(), true).ev(x.value, {}, 0) as string | number;
    if (a) for (const [l, own] of names) {
      // A value that is a text of the app too: `arb.saved(name: arb.meals)`
      const values = Object.fromEntries(Object.entries(args).map(([k, v]) => [k, typeof v !== 'string' ? v : v.replace(/\{\{arb\.([A-Za-z_]\w*)\}\}/g, (all, x: string) => { const y = arbText(t!, x, own, {}); return 'error' in y ? all : y.text; })]));
      const key = a.name!.slice(4), r = arbText(t!, key, own, values);
      if ('error' in r) continue;
      of[l] = r.text;
      if (r.missing) missing.set(l, (missing.get(l) ?? new Set()).add(key));
    }
    return [code, of];
  }));
  for (const [l, keys] of missing) warnings.push(`not translated to ${l} (the app shows the ${t!.base} text): ${[...keys].join(', ')}`);
  const out = sorted({ ...rest, texts });
  return { json: out.bist ? { ...out, bist: formatFor(out) } : out, warnings };
}

// ---- Writing: JSON → .bist ----

type Doc = { t: 'atom'; s: string } | { t: 'cmp'; left: Doc; op: string; right: Doc } | { t: 'logic'; or: boolean; items: Doc[] } | { t: 'not'; item: Doc } | { t: 'for'; from: Doc; to: Doc; up: boolean } | { t: 'block'; word: string; cond: Doc; args: { name?: string; v: Doc }[]; steps: ListDoc; other?: ListDoc } | { t: 'switch'; value: Doc; cases: { value?: Doc; steps: ListDoc }[] } | { t: 'list' | 'map'; items: Doc[]; keys?: string[]; force: boolean } | { t: 'call'; name: string; args: { name?: string; v: Doc }[]; force?: boolean };
type ListDoc = { t: 'list' | 'map'; items: Doc[]; keys?: string[]; force: boolean };
const WIDTH = 110;

/** A Dart string literal: raw r'…' for regular expressions / backslashes, $ escaped */
export function dartString(s: string): string {
  // eslint-disable-next-line no-control-regex
  const ctl = /[\u0000-\u001f\u007f]/;
  if (/[\\$]/.test(s) && !ctl.test(s) && (!s.includes("'") || !s.includes('"'))) return s.includes("'") ? `r"${s}"` : `r'${s}'`;
  const q = s.includes("'") && !s.includes('"') ? '"' : "'";
  return q + s.replace(/[\\$\n\r\t]|[\u0000-\u001f\u007f]/g, (c) => ({ '\\': '\\\\', $: '\\$', '\n': '\\n', '\r': '\\r', '\t': '\\t' })[c] ?? `\\u{${c.charCodeAt(0).toString(16)}}`).replace(new RegExp(q, 'g'), `\\${q}`) + q;
}

/** A name with dots that can be written as it is: `user.name` */
const NAME_PATH = '[A-Za-z_][A-Za-z0-9_]*(?:\\.[A-Za-z_][A-Za-z0-9_]*)*';
/** [settings]: the names of the script's settings; the JSON reads them like data */
function valueDoc(v: unknown, key?: string, settings: Set<string> = new Set()): Doc {
  if (isMarker(v)) return { t: 'atom', s: v as string };
  if (typeof v === 'string') {
    if (key && ENUM_OF[key]) {
      const g = ENUM_OF[key], name = Object.keys(BIST_ENUMS[g]).find((x) => BIST_ENUMS[g][x] === v);
      if (name) return { t: 'atom', s: `${g}.${name}` };
    }
    let m: RegExpExecArray | null;
    if ((m = /^\{\{tc:([^{}.]+)\.([^{}]+)\}\}$/.exec(v))) return { t: 'atom', s: `tc(${dartString(m[1])}, ${dartString(m[2])})` };
    const text = v.replace(/\{\{data\.([A-Za-z0-9_]+)\}\}/g, (x, n: string) => (settings.has(n) ? `{{setting.${n}}}` : x));
    if ((m = /^\{\{(arb\.[^{}]+)\}\}$/.exec(v)) && arbAst(m[1].slice(4))) return { t: 'atom', s: m[1] };
    if ((m = new RegExp(`^\\{\\{(?:env:|((?:data|setting)\\.))(${NAME_PATH})\\}\\}$`).exec(text))) return { t: 'atom', s: `${m[1] ?? 'env.'}${m[2]}` };
    return { t: 'atom', s: dartString(text) };
  }
  if (typeof v === 'number' || typeof v === 'boolean' || v === null) return { t: 'atom', s: String(v) };
  if (Array.isArray(v)) return { t: 'list', items: v.map((x) => valueDoc(x, key === 'data' ? key : undefined, settings)), force: false };
  if (v && typeof v === 'object') {
    const o = v as Json;
    return { t: 'map', keys: Object.keys(o).map((k) => (key === 'data' && DATA_KEY.test(k) ? k : dartString(k))), items: Object.values(o).map((x) => valueDoc(x, key === 'data' ? key : undefined, settings)), force: false };
  }
  throw new Error(`Can't write the value ${String(v)}`);
}

function flatDoc(d: Doc): string | null {
  if (d.t === 'atom') return d.s;
  if (d.t === 'block' || d.t === 'switch') return null;
  if (d.t === 'cmp') return `${flatDoc(d.left)} ${d.op} ${flatDoc(d.right)}`;
  if (d.t === 'for') return `var i = ${flatDoc(d.from)}; i ${d.up ? '<' : '>'}= ${flatDoc(d.to)}; i${d.up ? '++' : '--'}`;
  if (d.t === 'not') return d.item.t === 'cmp' || d.item.t === 'logic' ? `!(${flatDoc(d.item)})` : `!${flatDoc(d.item)}`;
  if (d.t === 'logic') return d.items.map((x) => (x.t === 'logic' && (x.or || !d.or) ? `(${flatDoc(x)})` : flatDoc(x))).join(d.or ? ' || ' : ' && ');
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
  if (d.t === 'cmp' || d.t === 'logic' || d.t === 'not' || d.t === 'for') return flat!;
  if (d.t === 'block' || d.t === 'switch') {
    const lines = (l: ListDoc, at: string) => l.items.map((x) => at + renderDoc(x, at.length, at) + ',\n').join('');
    if (d.t === 'switch') return `switch (${flatDoc(d.value)}) {\n${d.cases.map((c) => `${ind2}${c.value ? `case ${flatDoc(c.value)}` : 'default'}:\n${lines(c.steps, ind2 + '  ')}`).join('')}${ind}}`;
    const head = renderDoc({ t: 'call', name: `${d.word} `, args: [{ v: d.cond }, ...d.args] }, col, ind);
    const only = d.other?.items.length === 1 ? d.other.items[0] : undefined;
    const other = !d.other ? '' : only?.t === 'block' && only.word === 'if' ? ` else ${renderDoc(only, ind.length + 7, ind)}` : ` else {\n${lines(d.other, ind2)}${ind}}`;
    return `${head} {\n${lines(d.steps, ind2)}${ind}}${other}`;
  }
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
    const ev = new BistEval(h.scope ?? map, true);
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
    for (const s of list as Json[]) { steps(s.onError); steps(s.steps); steps(s.else); }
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
  // Texts that can't become a parameter: the command, the operator of an if, constants
  const fixed = (k: string) => k === 'cmd' || k === 'op' || !!ENUM_OF[k];
  const shape = (v: unknown, key?: string): unknown => {
    if (typeof v === 'string') return key && fixed(key) ? v : HOLE;
    if (Array.isArray(v)) return v.map((x) => shape(x));
    if (v && typeof v === 'object') { const o: Json = {}; for (const [k, x] of Object.entries(v)) o[k] = shape(x, k); return o; }
    return v;
  };
  const leaves = (v: unknown, out: unknown[] = []): unknown[] => {
    if (typeof v === 'string') out.push(v);
    else if (Array.isArray(v)) v.forEach((x) => leaves(x, out));
    else if (v && typeof v === 'object') for (const [k, x] of Object.entries(v)) { if (!fixed(k)) leaves(x, out); else if (typeof x !== 'string') leaves(x, out); }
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
      if (typeof v === 'string' && !(key && fixed(key))) {
        const j = k++;
        if (!vary[j]) return v;
        const idx = vary.slice(0, j).filter(Boolean).length;
        paramKeys[idx] = owner && key === 'value' && typeof owner.label === 'string' ? owner.label : key ?? 'value';
        return MARK + idx;
      }
      if (Array.isArray(v)) return v.map((x) => mark(x));
      if (v && typeof v === 'object') { const o: Json = {}; for (const [kk, x] of Object.entries(v)) o[kk] = mark(x, kk, v as Json); return o; }
      return v;
    };
    const steps = (wins[0] as unknown[]).map((s) => mark(s));
    const lastTap = [...wins[0]].reverse().find((s) => typeof s.label === 'string' && s.cmd !== 'expect' && s.cmd !== 'notExpect') ?? wins[0].find((s) => typeof s.label === 'string');
    let name = identFrom(lastTap ? String(lastTap.label) : '', `steps${result.length + 1}`);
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
  settings: Set<string>;
  /** [settings]: those of the script the code is for */
  constructor(public templates: Template[], settings: unknown = []) { this.settings = new Set((settings as Json[] | undefined ?? []).map((s) => s.id as string)); }
  val(v: unknown, key?: string): Doc { return valueDoc(v, key, this.settings); }
  steps(list: Json[], path: string): ListDoc {
    const items: Doc[] = [];
    for (let i = 0; i < list.length;) {
      let hit = false;
      for (const t of this.templates) {
        if (i + t.steps.length > list.length) continue;
        const bind: unknown[] = [];
        if (!bindTemplate(t.steps, list.slice(i, i + t.steps.length), bind)) continue;
        items.push({ t: 'call', name: t.name, args: bind.map((v) => ({ v: this.val(v) })) });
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
    const cases = this.cases(s, path);
    if (cases) return cases;
    const c = s.condition as Json | undefined;
    const block = (s.cmd === 'if' || s.cmd === 'loopWhile') && !!c && CONDITIONS.includes(c.cmd as string) && Array.isArray(s.steps);
    if (block) for (const k of ['condition', 'steps', ...(Array.isArray(s.else) ? ['else'] : [])]) done.add(k);
    else if (s.cmd === 'if' || s.cmd === 'loopWhile') throw new Error(`${path}: ${s.cmd} needs a condition and steps`);
    else if (s.cmd === 'loop' && !Array.isArray(s.steps)) throw new Error(`${path}: loop needs steps`);
    else for (const [k] of sig.pos) {
      if (s[k] === undefined) break;
      args.push({ v: this.arg(s.cmd, k, s[k], path) });
      done.add(k);
    }
    if (sig.text && typeof s.label === 'string') { args.push({ v: this.val(s.label) }); done.add('label'); }
    for (const [k, v] of Object.entries(s)) {
      if (done.has(k) || v === undefined) continue;
      if (!sig.named[k]) throw new Error(`${path}: ${s.cmd} has no parameter "${k}"`);
      args.push({ name: k, v: this.arg(s.cmd, k, v, path) });
    }
    if (block) {
      const cond = this.condition(c!, `${path} condition`);
      return { t: 'block', word: s.cmd === 'if' ? 'if' : 'while', cond, args, steps: this.steps(s.steps as Json[], `${path} steps`), other: Array.isArray(s.else) ? this.steps(s.else as Json[], `${path} else`) : undefined };
    }
    if (s.cmd === 'loop') return { t: 'block', word: 'for', cond: { t: 'for', from: args[0].v, to: args[1].v, up: !(Number(s.from) > Number(s.to)) }, args: args.slice(3), steps: args[2].v as ListDoc };
    return { t: 'call', name: s.cmd, args };
  }
  condition(c: Json, path: string): Doc {
    const only = (...keys: string[]) => Object.keys(c).every((k) => k === 'cmd' || keys.includes(k));
    if (c.cmd === 'compare' && c.op === '==' && c.right === true && typeof c.left === 'string' && /^\{\{[^{}]+\}\}$/.test(c.left) && only('left', 'op', 'right')) return this.val(c.left);
    if (c.cmd === 'not' && only('condition') && isCondition(c.condition)) return { t: 'not', item: this.condition(c.condition as Json, path) };
    if (c.cmd === 'compare' && COMPARE_OPS.includes(c.op as string) && only('left', 'op', 'right')) return { t: 'cmp', left: this.val(c.left), op: c.op as string, right: this.val(c.right) };
    const list = c.conditions as Json[] | undefined;
    if ((c.cmd === 'and' || c.cmd === 'or') && only('conditions') && Array.isArray(list) && list.length > 1) return { t: 'logic', or: c.cmd === 'or', items: list.map((x, k) => this.condition(x, `${path} ${k + 1}`)) };
    return this.step(c, path);
  }
  /** if (v == 'a') … else if (v == 'b') … with one value v: a switch */
  cases(s: Json, path: string): Doc | null {
    const found: { value?: Doc; steps: ListDoc }[] = [];
    let first: Json | undefined, at: Json | undefined = s;
    while (at) {
      const c: Json | undefined = at.condition as Json | undefined;
      if (at.cmd !== 'if' || !Array.isArray(at.steps) || c?.cmd !== 'compare' || c.op !== '==' || Object.keys(c).length !== 4 || Object.keys(at).some((k) => !['cmd', 'condition', 'steps', 'else'].includes(k)) || (first && c.left !== first.left)) break;
      if (found.length && typeof c.right === 'string' && c.right.includes('{{')) break;
      first ??= c;
      const value = this.val(c.right);
      if (found.some((x) => flatDoc(x.value!) === flatDoc(value))) return null;
      found.push({ value, steps: this.steps(at.steps as Json[], `${path} steps`) });
      const other: Json[] | undefined = at.else as Json[] | undefined;
      if (!other) { at = undefined; break; }
      const next: Json | undefined = other.length === 1 && other[0].cmd === 'if' ? other[0] : undefined, nc = next?.condition as Json | undefined;
      if (next && nc?.cmd === 'compare' && nc.left === first.left) { at = next; continue; }
      found.push({ steps: this.steps(other, `${path} else`) });
      at = undefined;
    }
    return at || !first || found.filter((c) => c.value).length < 2 ? null : { t: 'switch', value: this.val(first.left), cases: found };
  }
  arg(cmd: string, k: string, v: unknown, path: string): Doc {
    const ty = BIST_SIGNATURES[cmd].named[k] ?? KEY_TYPES[k];
    if (ty === 'steps' && Array.isArray(v)) return this.steps(v as Json[], `${path} ${k}`);
    if (ty === 'step' && v && typeof v === 'object') return this.step(v as Json, `${path} ${k}`);
    return this.val(v, k);
  }
  unit(u: Json, path: string): Doc {
    const fn = u.type === 'case' ? 'test' : u.type === 'suite' || u.type === 'sequence' ? u.type : null;
    if (!fn) throw new Error(`${path}: unknown type "${u.type}" – must be case, suite or sequence`);
    const where = `${path}${typeof u.name === 'string' ? ` "${u.name}"` : ''}`;
    if (typeof u.name !== 'string') throw new Error(`${where}: name is missing`);
    const sig = BIST_SIGNATURES[fn];
    const args: { name?: string; v: Doc }[] = [{ v: this.val(u.name) }];
    for (const [k, v] of Object.entries(u)) {
      if (k === 'type' || k === 'name' || v === undefined) continue;
      if (!sig.named[k]) throw new Error(`${where}: unknown field "${k}"`);
      if (k === 'pre' || k === 'after' || k === 'steps') args.push({ name: k, v: this.steps(v as Json[], `${where} ${k}`) });
      else if (k === 'units') args.push({ name: k, v: { t: 'list', items: (v as Json[]).map((x, i) => this.unit(x, `${path}.${i + 1}`)), force: true } });
      else args.push({ name: k, v: this.val(v, k) });
    }
    return { t: 'call', name: fn, args };
  }
  setting(s: Json, path: string): Doc {
    const fn = SETTINGS.includes(s.type as string) ? (s.type as string) : null;
    if (!fn) throw new Error(`${path}: setting type must be text, bool or choice`);
    for (const k of Object.keys(s)) if (!['id', 'label', 'type', 'default', 'options', 'hint'].includes(k)) throw new Error(`${path}: unknown field "${k}"`);
    const args: { name?: string; v: Doc }[] = [{ v: this.val(s.label) }];
    if (fn === 'choice') args.push({ v: this.val(s.options) });
    args.push({ v: this.val(s.default) });
    if (s.hint != null) args.push({ name: 'hint', v: this.val(s.hint) });
    return { t: 'call', name: fn, args };
  }
  script(j: Json): Doc {
    const args: { name?: string; v: Doc }[] = [{ v: this.val(j.name) }];
    for (const [k, v] of Object.entries(j)) {
      if (k === 'bist' || k === 'schema' || k === 'type' || k === 'name' || k === 'texts' || v === undefined) continue;
      if (!SCRIPT_ARGS[k] && k !== 'settings') throw new Error(`Script: unknown field "${k}"`);
      if (k === 'pre' || k === 'after' || k === 'units') args.push({ name: k, v: { t: 'list', items: (v as Json[]).map((x, i) => this.unit(x, k === 'units' ? String(i + 1) : `${k}${i + 1}`)), force: true } });
      else if (k === 'settings') args.push({ name: 'setting', v: { t: 'map', keys: (v as Json[]).map((x) => String(x.id)), items: (v as Json[]).map((x, i) => this.setting(x, `settings[${i + 1}]`)), force: (v as Json[]).length > 1 } });
      else args.push({ name: k, v: this.val(v, k) });
    }
    return { t: 'call', name: 'script', args, force: true };
  }
}

/**
 * Writes a script JSON (BIST format 1.0; the old format is converted first) as a .bist file: one step per line, so a Git diff
 * shows only the changed steps. Runs of steps made by the [options.helpers] of the original file, and runs repeated in the
 * script, are written as helper calls. `parseBist(toBist(json)).json` equals the JSON.
 */
export function toBist(json: Json, options: ToBistOptions = {}): string {
  const root = migrate(json);
  if (root.type !== 'script') throw new Error('The root must be a BistScript');
  if (newerFormat(root)) throw new Error(formatError(root)!);
  if (typeof root.name !== 'string') throw new Error('Script: name is missing');
  const known = helperTemplates((options.helpers ?? []).filter((h) => !h.file));
  const taken = new Set(known.map((t) => t.name));
  const auto = options.autoHelpers === false ? [] : autoTemplates(root, taken);
  const all = [...known, ...auto].sort((a, b) => b.steps.length - a.steps.length);
  const w = new BistWriter(all, root.settings);
  const main = renderDoc(w.script(root), 0, '') + ';';
  const helpers = all.filter((t) => w.used.has(t)).sort((a, b) => [...known, ...auto].indexOf(a) - [...known, ...auto].indexOf(b)).map((t) => {
    const env: Record<string, Doc> = {};
    t.params.forEach((p, i) => (env[MARK + i] = { t: 'atom', s: p }));
    const sub = (d: Doc): Doc => {
      if (d.t === 'atom') return env[d.s] ?? d;
      if (d.t === 'call') return { ...d, args: d.args.map((a) => ({ ...a, v: sub(a.v) })) };
      if (d.t === 'cmp') return { ...d, left: sub(d.left), right: sub(d.right) };
      if (d.t === 'for') return { ...d, from: sub(d.from), to: sub(d.to) };
      if (d.t === 'not') return { ...d, item: sub(d.item) };
      if (d.t === 'logic') return { ...d, items: d.items.map(sub) };
      if (d.t === 'block') return { ...d, cond: sub(d.cond), args: d.args.map((a) => ({ ...a, v: sub(a.v) })), steps: sub(d.steps) as ListDoc, other: d.other && (sub(d.other) as ListDoc) };
      if (d.t === 'switch') return { ...d, value: sub(d.value), cases: d.cases.map((c) => ({ value: c.value && sub(c.value), steps: sub(c.steps) as ListDoc })) };
      return { ...d, items: d.items.map(sub) };
    };
    const head = `${t.name}(${t.params.join(', ')}) => `;
    const body = sub(new BistWriter([], root.settings).steps(t.steps as Json[], t.name));
    return head + renderDoc(body.t === 'list' ? { ...body, force: true } : body, head.length, '') + ';';
  });
  const text = [...helpers, main].join('\n\n') + '\n';
  return options.eol && options.eol !== '\n' ? text.replace(/\n/g, options.eol) : text;
}

/** The steps of one list as .bist code (BIST Editor: the code of an item); [ind] = indentation of the line; runs made by [helpers] are written as their calls */
export function stepsToBist(steps: Json[], ind = '', col = ind.length, helpers: BistHelper[] = [], settings: Json[] = []): string {
  return renderDoc(new BistWriter(helperTemplates(helpers), settings).steps(steps, 'steps'), col, ind);
}

/** One unit as .bist code (BIST Editor: Format of the selected item) */
export function unitToBist(unit: Json, helpers: BistHelper[] = [], settings: Json[] = []): string {
  return renderDoc(new BistWriter(helperTemplates(helpers), settings).unit(unit, '1'), 0, '');
}

/** Units of a list as .bist code (the script's pre / after in BIST Editor) */
export function unitsToBist(units: Json[], ind = '', col = ind.length, helpers: BistHelper[] = [], settings: Json[] = []): string {
  const w = new BistWriter(helperTemplates(helpers), settings);
  return renderDoc({ t: 'list', items: units.map((u, i) => w.unit(u, String(i + 1))), force: units.length > 0 }, col, ind);
}

// ---- Completion and signature help (BIST Editor) ----

/** The texts of the app with [word] in their name or in what they say, without regard to accents: the best first */
export function findTexts(t: BistTexts | null, word: string, locale?: string): BistCompletion[] {
  if (!t) return [];
  const l = (locale && textsLocale(t, locale)) || t.base, base = t.of[t.base], own = t.of[l], plain = (s: string) => ascii(s).toLowerCase();
  const w = plain(word).replace(/_/g, ' ').trim(), rank = (key: string, says: string) => {
    if (!w) return 0;
    const k = plain(key), s = plain(says), tight = w.replace(/ /g, '');
    if (k === tight || s === w) return 0;
    if (s.startsWith(w) || k.startsWith(tight)) return 1;
    if (s.split(/[^a-z0-9]+/).join('').startsWith(tight)) return 2;
    return ` ${s}`.includes(` ${w}`) ? 3 : k.includes(tight) || s.includes(w) || s.split(/[^a-z0-9]+/).join('').includes(tight) ? 4 : -1;
  };
  const hits = Object.keys(base).map((key) => ({ key, says: own[key] ?? base[key], at: rank(key, own[key] ?? base[key]) })).filter((x) => x.at >= 0);
  hits.sort((a, b) => a.at - b.at || a.says.length - b.says.length || (a.key < b.key ? -1 : 1));
  const same = new Map<string, number>();
  for (const x of hits) same.set(x.says, (same.get(x.says) ?? 0) + 1);
  const other = ['en', t.base, ...Object.keys(t.of)].find((x) => x !== l && t.of[x]);
  return hits.slice(0, 100).map(({ key, says }) => {
    const params = arbParams(t, key);
    return { text: key, kind: 'value', detail: says + (same.get(says)! > 1 && other && t.of[other][key] ? ` · ${t.of[other][key]}` : ''), ...(params.length ? { insert: `${key}(${params.map((p) => `${p}: `).join(', ')})` } : {}) };
  });
}

/** One suggestion while typing */
export interface BistCompletion {
  /** Text inserted */
  text: string;
  /** What it is: command, unit, param, value, helper, section, id */
  kind: string;
  /** Short description (signature) */
  detail?: string;
  /** What to insert when it is not [text]: `added(name: )` */
  insert?: string;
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
  /** The { } of an if, else, switch, while, for */
  block?: boolean;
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
      stack.push({ ch: c, argIndex: 0, named: [], block: c === '{' && (prev[prev.length - 1]?.t === ')' || prev[prev.length - 1]?.v === 'else'), key: t.ch === '(' || t.ch === 'top' ? t.curKey : t.key, slot: t.argIndex, parent: t });
    } else if (c === ')' || c === ']' || c === '}') {
      if (stack.length > 1) stack.pop();
    } else if (c === ',') {
      top().argIndex++;
      top().curKey = undefined;
    } else if (c === ':') {
      const p1 = prev[prev.length - 1];
      if (p1?.t === 'id' && (top().ch === '(' || top().ch === 'top')) { top().curKey = p1.v; top().named.push(p1.v!); }
    } else if (c === ';' && top().block) {
      top().argIndex++;
    } else if (c === ';' && top().callee === 'for') {
      top().argIndex++;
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
    const sig = f.callee ? sigOf(f.callee) : undefined;
    if (!sig) return null;
    if (f.curKey) return sig.named[f.curKey] ?? null;
    const slots = [...sig.pos, ...(sig.text ? [['label', 'str'] as [string, ArgType]] : [])];
    return slots[f.argIndex]?.[1] ?? null;
  }
  if (f.block) return 'steps';
  const p = f.parent;
  if (!p) return null;
  if (p.ch === 'top') return f.key === 'units' ? 'units' : f.key === 'pre' || f.key === 'after' || f.key === 'steps' ? 'steps' : null;
  if (p.ch === '(') {
    const sig = p.callee ? sigOf(p.callee) : undefined;
    if (!sig) return p.callee ? 'steps' : null;
    if (f.key) return sig.named[f.key] ?? null;
    const slots = [...sig.pos, ...(sig.text ? [['label', 'str'] as [string, ArgType]] : [])];
    return slots[f.slot ?? 0]?.[1] ?? null;
  }
  return slotType(p);
}

/** Short signature: `tap([label], {id, type, …})` */
export function bistSignatureText(name: string): string {
  const s = sigOf(name);
  if (!s) return '';
  if (name === 'if') return BIST_BLOCKS.if;
  if (OLD_LOOPS[name]) return OLD_LOOPS[name];
  if (name === 'data') return "data(name: 'value', other: {name: 'value'}, …)";
  if (name === 'setting') return 'setting(name: text(…) | bool(…) | choice(…), …)';
  const pos = s.pos.map(([k]) => k);
  if (s.text) pos.push('[label]');
  const named = Object.keys(s.named).filter((k) => !s.pos.some(([p]) => p === k) && !(s.text && k === 'label'));
  return `${name}(${[...pos, ...(named.length ? [`{${named.join(', ')}}`] : [])].join(', ')})`;
}

/** Names of the types in help texts, as TypeScript writes them (enums: the name of the constant group, e.g. `TextMatch`) */
const TYPE_NAMES: Record<Exclude<ArgType, 'enum'>, string> = {
  scalar: 'string | number | bool', str: 'string', int: 'int', num: 'number', bool: 'bool', steps: 'step[]', stepsMap: 'map<step[]>', step: 'step', units: 'unit[]', map: 'map', strMap: 'map<string>', strList: 'string[]',
  setting: 'setting', settings: 'map<setting>', since: "'case' | 'run' | int", body: 'JSON', any: 'any',
};
const typeName = (t: ArgType | undefined, key: string): string => (t === 'enum' ? ENUM_OF[key] ?? 'string' : t ? TYPE_NAMES[t] : '');

/** The parameters of a function with their types, for the help box: one line each. `optional`: may be left out (shown in [ ]) */
export function bistSignatureLines(name: string): { name: string; type: string; optional?: boolean }[] {
  const s = sigOf(name);
  if (!s) return [];
  return [
    ...s.pos.map(([k, t]) => ({ name: k, type: typeName(t, k) })),
    ...(s.text ? [{ name: 'label', type: typeName('str', 'label'), optional: true }] : []),
    ...Object.entries(s.named).filter(([k]) => !s.pos.some(([p]) => p === k) && !(s.text && k === 'label')).map(([k, t]) => ({ name: k, type: typeName(t, k) })),
  ];
}

/** Anchor of a function in docs/references/scripts.md (each has an `<a id="…">` there; a test checks it) */
export const bistDocAnchor = (name: string): string => (SETTINGS.includes(name) ? 'bistsetting' : name.split('.')[0].toLowerCase());
/** The page about a function on GitHub, at its row */
export const bistDocUrl = (name: string): string => (libSig(name) ? `${REPO_URL}/blob/main/docs/testcase/${name.startsWith('testcase.') ? `catalog/${CASE_FILES[CASES[name.split('.')[1]][0]]}` : `components/${CHECKLISTS[name.split('.')[1]][0]}`}` : BIST_SIGNATURES[name] ? `${REPO_URL}/blob/main/docs/references/scripts.md#${bistDocAnchor(name)}` : '');

/**
 * Suggestions at [offset] of a .bist text (or of the code of one item when [o.sections] is given): commands and helpers in a
 * list of steps, test / suite / sequence in units, parameter names inside a call, constants (WidgetType.button), true /
 * false, ids in runTest('…'), the names after `data.`, `setting.`, `env.`. Returns the range the suggestion replaces.
 */
export function bistCompletions(src: string, offset: number, o: { helpers?: string[]; ids?: string[]; sections?: string[]; top?: 'units'; /** What can follow `data.`, `setting.`, `env.` */ names?: Record<string, string[]>; /** The texts of the app, what follows `arb.`; [locale]: the language they are found and shown in */ texts?: BistTexts | null; locale?: string } = {}): { from: number; to: number; items: BistCompletion[] } | null {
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
  // data.user.| → the names there
  const value = src[from - 1] === '.' ? new RegExp(`(?:^|[^A-Za-z0-9_.])(${VALUE_ROOTS.join('|')})((?:\\.[A-Za-z0-9_]+)*)\\.$`).exec(before.slice(-200)) : null;
  if (value?.[1] === 'arb') return { from, to: offset, items: value[2] ? [] : findTexts(o.texts ?? null, word, o.locale) };
  if (value) {
    const path = value[2] ? `${value[2].slice(1)}.` : '', all = (o.names?.[value[1]] ?? []).filter((n) => n.startsWith(path)).map((n) => n.slice(path.length));
    return done([...new Set(all.map((n) => n.split('.')[0]))].map((n) => ({ text: n, kind: 'value' })));
  }
  // WidgetType.| → its values
  const mm = /([A-Za-z_][A-Za-z0-9_]*)\.$/.exec(before.slice(-60));
  if (src[from - 1] === '.' && mm && BIST_ENUMS[mm[1]]) return done(Object.keys(BIST_ENUMS[mm[1]]).map((v) => ({ text: v, kind: 'value', detail: `'${BIST_ENUMS[mm[1]][v]}'` })));
  // testcase.| → the cases, also found by the words of their name; components.| → the kinds of widgets
  if (src[from - 1] === '.' && mm && (mm[1] === 'testcase' || mm[1] === 'components') && !(o.helpers ?? []).some((h) => h.startsWith(`${mm[1]}.`))) {
    if (mm[1] === 'components') return done(Object.keys(COMPONENTS).map((c) => ({ text: c, kind: 'unit', detail: COMPONENTS[c].doc })));
    const w = word.toLowerCase();
    return { from, to: offset, items: Object.entries(CASES).filter(([c, x]) => !w || c.toLowerCase().includes(w) || x[1].toLowerCase().includes(w)).map(([c, x]) => ({ text: c, kind: 'command', detail: x[1] })) };
  }
  // loi.| → functions of the file imported `as loi`
  if (src[from - 1] === '.' && mm) return done((o.helpers ?? []).filter((h) => h.startsWith(`${mm[1]}.`)).map((h) => ({ text: h.slice(mm[1].length + 1), kind: 'helper' })));
  const last = before[before.length - 1];
  const commands = (): BistCompletion[] => [
    ...(o.helpers ?? []).map((h) => ({ text: h, kind: 'helper' })),
    ...COMMANDS.filter((c) => !OLD_LOOPS[c]).map((c) => ({ text: c, kind: 'command', detail: bistSignatureText(c) })),
    ...Object.keys(BIST_BLOCKS).filter((c) => c !== 'if').map((c) => ({ text: c, kind: 'command', detail: BIST_BLOCKS[c] })),
    { text: 'testcase.', kind: 'value', detail: 'a case of the test case catalog, by its code' },
  ];
  const units = (): BistCompletion[] => [
    ...['test', 'suite', 'sequence'].map((c) => ({ text: c, kind: 'unit', detail: bistSignatureText(c) })),
    { text: 'components.', kind: 'value', detail: 'the test cases of a kind of widget' },
  ];
  const valuesOf = (ty: ArgType | 'section' | null, key?: string): BistCompletion[] => {
    if (ty === 'steps' || ty === 'step' || (ty === 'stepsMap' && f.ch === '[')) return commands();
    if (ty === 'units') return units();
    if (ty === 'setting') return SETTINGS.map((v) => ({ text: v, kind: 'unit', detail: bistSignatureText(v) }));
    if (ty === 'bool') return [{ text: 'true', kind: 'value' }, { text: 'false', kind: 'value' }];
    if (ty === 'enum' && key && ENUM_OF[key]) return Object.keys(BIST_ENUMS[ENUM_OF[key]]).map((v) => ({ text: `${ENUM_OF[key]}.${v}`, kind: 'value' }));
    if (ty === 'str' || ty === 'scalar') return [...VALUE_ROOTS.map((v) => ({ text: `${v}.`, kind: 'value', detail: VALUE_HELP[v] })), { text: 'tc', kind: 'value', detail: bistSignatureText('tc') }];
    return [];
  };
  if (f.ch === 'top') {
    if (o.sections) return last === ':' ? done(valuesOf(f.curKey === 'units' ? 'units' : 'steps')) : done(o.sections.filter((s) => !f.named.includes(s)).map((s) => ({ text: s, kind: 'section' })));
    if (o.top === 'units') return done(units());
    if (last === '>' && before.endsWith('=>')) return done([...commands(), ...units()]);
    if (!last || last === ';') return done(FILE_CALLS.map((c) => ({ text: c, kind: 'unit', detail: bistSignatureText(c) })));
    return null;
  }
  if (f.ch === '(') {
    const sig = f.callee ? sigOf(f.callee) : undefined;
    if (last === ':' && f.curKey) return done(valuesOf(sig?.named[f.curKey] ?? sig?.open ?? null, f.curKey));
    if (f.callee && BIST_BLOCKS[f.callee]) {
      if (last === ',') return f.callee === 'if' || f.callee === 'while' ? done([...(f.callee === 'while' ? ['max'] : []), ...OPT].filter((k) => !f.named.includes(k)).map((k) => ({ text: `${k}: `, kind: 'param', detail: typeName(KEY_TYPES[k], k) }))) : null;
      if (f.callee === 'for' || !'(=<>!&|'.includes(last)) return null;
      return done([...('(!&|'.includes(last) && f.callee !== 'switch' ? ['expect', 'notExpect'].map((c) => ({ text: c, kind: 'command', detail: bistSignatureText(c) })) : []), ...valuesOf('scalar')]);
    }
    if (last === '(' || last === ',') {
      const out: BistCompletion[] = [];
      if (sig) {
        const given = new Set(f.named);
        const slots = [...sig.pos, ...(sig.text ? [['label', 'str'] as [string, ArgType]] : [])];
        if (!f.named.length && f.argIndex < slots.length) out.push(...valuesOf(slots[f.argIndex][1], slots[f.argIndex][0]));
        for (const k of Object.keys(sig.named)) if (!given.has(k) && !(sig.pos.findIndex(([p]) => p === k) >= 0 && sig.pos.findIndex(([p]) => p === k) < f.argIndex)) out.push({ text: `${k}: `, kind: 'param', detail: typeName(sig.named[k], k) });
      } else if (f.callee && o.helpers?.includes(f.callee)) out.push(...valuesOf('str'));
      return done(out);
    }
    return null;
  }
  // In a list / map
  if (f.ch === '{' && !f.block && last === ':' && slotType(f) === 'settings') return done(valuesOf('setting'));
  if ((f.ch === '[' || f.block) && (last === f.ch || last === ',' || last === '}' || (f.block && (last === ';' || last === ':')))) return done(valuesOf(slotType(f), f.key));
  return null;
}

/** The call the cursor is in, for the signature line: name, its parameters, the one being typed */
export function bistSignatureAt(src: string, offset: number): { name: string; text: string; param?: string } | null {
  const ctx = scanContext(src, offset);
  for (let k = ctx.stack.length - 1; k >= 0; k--) {
    const f = ctx.stack[k];
    const sig = f.ch === '(' && f.callee ? sigOf(f.callee) : undefined;
    if (!sig || !f.callee) continue;
    const slots = [...sig.pos, ...(sig.text ? [['label', 'str'] as [string, ArgType]] : [])];
    if (f.callee === 'if') return { name: 'if', text: bistSignatureText('if'), param: f.curKey ?? (f.argIndex ? undefined : 'condition') };
    return { name: f.callee, text: bistSignatureText(f.callee), param: f.curKey ?? (f.named.length ? undefined : slots[f.argIndex]?.[0]) };
  }
  return null;
}

/** Type of a parameter for help texts: `int`, `WidgetType`… ([of]: the function it belongs to, when known) */
export function bistParamType(key: string, of?: string): string {
  const sig = of ? sigOf(of) : undefined;
  return typeName(sig?.named[key] ?? sig?.pos.find(([p]) => p === key)?.[1] ?? KEY_TYPES[key] ?? UNIT_ARGS[key] ?? SCRIPT_ARGS[key], key);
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
//   node bin/bist.mjs <scripts dir | file.bist> <JSON dir> [--dart <file.dart>] [--entry <file.bist>] [--mjs <dir>]
//       .bist files (and the old .ts files) → <id>.json for the app (written with line breaks). Other files in <JSON dir>
//       are never deleted (a warning lists the .json files this run did not write).
//       A folder with project.bist is one project, one .json: every test, suite, sequence of its folders components,
//       screens, workflows, with data.bist and setting.bist. The layout is checked, other files are ignored.
//       --dart: also the JSON as the Dart list bistScripts, for Bist.init(scripts: bistScripts): a build whose main() does not
//       import that file does not have the scripts, while an asset is in every build.
//       Another folder is read with its sub-folders: every file with script(…) gives <id>.json, also the projects in it;
//       --entry <file.bist>: only that one. Items with `export: false` are left out, with everything in them.
//   node bin/bist.mjs --split <project.bist> <id> <screens/new.bist>      moves a suite / test to its own file
//   node bin/bist.mjs --format <file.bist | folder>…           formats the code (a comma after the last item = one per line)
//   node bin/bist.mjs --to-arb <file.bist | project folder>   texts of the app written in the steps → arb.<key>, those that are
//       one key only; lists the others. The .arb files are found by the l10n.yaml above the folder, or `texts:` of project.bist.
//   node bin/bist.mjs --pack <project folder> <out.zip> [--build "1.2.0 (34) a1b2c3d"]
//       the project to give out with a build: checked, with the .arb files of the app in its folder localizations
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
  const posix = (p: string) => p.split(path.sep).join('/');
  const readIn = (dir: string): BistRead => (f) => { try { return fs.readFileSync(path.resolve(dir, f), 'utf8').replace(/\r\n/g, '\n'); } catch { return null; } };
  /** The .bist files under [dir], hidden folders and node_modules aside */
  const bistTree = (dir: string, at = ''): string[] => fs.readdirSync(dir, { withFileTypes: true }).flatMap((d: any) =>
    d.isDirectory() ? (d.name.startsWith('.') || d.name === 'node_modules' ? [] : bistTree(path.join(dir, d.name), `${at}${d.name}/`)) : d.name.endsWith('.bist') ? [`${at}${d.name}`] : []);
  /** The .arb files for the scripts in [dir]: those in the folder localizations of the project, else [pattern] from there, else those of the l10n.yaml above it */
  const arbsOf = new Map<BistTexts, { name: string; text: string }[]>();
  const textsIn = (dir: string) => {
    const had = new Map<string, BistTexts | null>();
    const read = (at: string, names: string[], template?: string, escaping = false): BistTexts => {
      const list = names.map((name) => ({ name, text: fs.readFileSync(path.join(at, name), 'utf8') as string }));
      const r = readTexts(list, template, escaping);
      if ('error' in r) throw new Error(`${rel(at)}: ${r.error}`);
      arbsOf.set(r, list);
      return r;
    };
    const arbs = (at: string): string[] => (fs.existsSync(at) ? fs.readdirSync(at).filter((n: string) => n.endsWith('.arb')).sort() : []);
    let home = path.resolve(dir);
    while (!fs.existsSync(path.join(home, PROJECT_FILE)) && home !== path.dirname(home)) home = path.dirname(home);
    const find = (pattern: string): BistTexts | null => {
      const at = path.join(home, TEXTS_FOLDER), own = fs.existsSync(path.join(home, PROJECT_FILE)) ? arbs(at) : [];
      if (own.length) return read(at, own);
      if (pattern) {
        const p = path.resolve(dir, pattern), at = path.dirname(p), [a, b] = path.basename(p).split('{locale}');
        if (b === undefined) throw new Error(`texts: '${pattern}' needs {locale} in the file name: '../lib/l10n/app_{locale}.arb'`);
        const names = fs.existsSync(at) ? fs.readdirSync(at).filter((n: string) => n.startsWith(a) && n.endsWith(b) && n.length > a.length + b.length).sort() : [];
        if (!names.length) throw new Error(`texts: no file ${pattern}`);
        return read(at, names);
      }
      for (let d = path.resolve(dir); ; d = path.dirname(d)) {
        const yaml = path.join(d, 'l10n.yaml'), own = fs.existsSync(yaml);
        if (own || fs.existsSync(path.join(d, 'pubspec.yaml'))) {
          const c = readL10nYaml(own ? fs.readFileSync(yaml, 'utf8') : ''), at = path.resolve(d, c.dir);
          const names = arbs(at);
          return names.length ? read(at, names, own ? c.template : undefined, c.escaping) : null;
        }
        if (d === path.dirname(d)) return null;
      }
    };
    return (pattern: string) => { if (!had.has(pattern)) had.set(pattern, find(pattern)); return had.get(pattern)!; };
  };
  const issueLine = (f: string, i: BistIssue) => `${i.file ?? f}:${i.line}:${i.col}: ${i.message}`;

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
        if (!jsonEquals(back.json, (({ texts: _, ...x }) => x)(migrate(json) as Json))) throw new Error('reading the .bist back gives a different JSON');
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

  if (flag('--to-arb')) {
    if (args.length !== 1) { console.error('Usage: node bist.mjs --to-arb <file.bist | project folder>'); return 2; }
    const at = path.resolve(args[0]), one = fs.statSync(at).isFile();
    let home = one ? path.dirname(at) : at;
    while (!fs.existsSync(path.join(home, PROJECT_FILE)) && home !== path.dirname(home)) home = path.dirname(home);
    const project = fs.existsSync(path.join(home, PROJECT_FILE)) ? PROJECT_FILE : undefined;
    if (!project) home = one ? path.dirname(at) : at;
    let texts: BistTexts | null;
    try { texts = appTexts({ project, read: readIn(home), texts: textsIn(home) }); } catch (e: any) { console.error(e.message); return 1; }
    if (!texts) { console.error(`${args[0]}: the .arb files of the app are not found: no l10n.yaml above it – put them in ${TEXTS_FOLDER}/, or write texts: '…/app_{locale}.arb' in ${PROJECT_FILE}`); return 1; }
    const locale = project ? (parseProgram(readIn(home)(PROJECT_FILE)!).root?.named?.find((x) => x.name === 'locale')?.value.v as string | undefined) ?? texts.base : texts.base;
    const helpers = arbHelpers(bistTree(home).map((x) => fs.readFileSync(path.join(home, x), 'utf8').replace(/\r\n/g, '\n')));
    for (const f of one ? [at] : bistTree(at).map((x) => path.join(at, x))) {
      let r: ReturnType<typeof toArb>;
      try { r = toArb(fs.readFileSync(f, 'utf8').replace(/\r\n/g, '\n'), texts, locale, helpers); } catch (e: any) { console.error(`${rel(f)}: ${e.message}`); return 1; }
      if (r.changed) fs.writeFileSync(f, r.text);
      if (r.changed || r.unsure.length || r.unknown.length) console.log(`${rel(f)}: ${r.changed} changed, ${r.unsure.length} to choose, ${r.unknown.length} not a text of the app`);
      for (const x of r.unsure) console.log(`  ${x.line}: "${x.text}" → ${x.keys.join(' | ')}`);
      for (const x of r.unknown) console.log(`  ${x.line}: "${x.text}" – no such text in ${locale}: data, or written in the code of the app`);
    }
    return 0;
  }
  if (flag('--pack')) {
    const i = args.indexOf('--build'), build: string = i >= 0 ? args.splice(i, 2)[1] ?? '' : '';
    if (args.length !== 2 || !args[1].endsWith('.zip')) { console.error('Usage: node bist.mjs --pack <project folder> <out.zip> [--build "<version (build number) commit>"]'); return 2; }
    const [dir, out] = args.map((a: string) => path.resolve(a));
    if (!fs.existsSync(path.join(dir, PROJECT_FILE))) { console.error(`${args[0]}: no ${PROJECT_FILE} in this folder`); return 1; }
    // Only scripts the app can read are given out: the same checks as the export
    const tmp = fs.mkdtempSync(path.join(path.dirname(out), '.bist-pack-'));
    try { if (cp.spawnSync(process.execPath, [self, dir, tmp], { stdio: ['ignore', 'ignore', 'inherit'] }).status) return 1; } finally { fs.rmSync(tmp, { recursive: true, force: true }); }
    const arbs = path.join(dir, TEXTS_FOLDER), own = fs.existsSync(arbs) ? fs.readdirSync(arbs).filter((n: string) => /\.arb$/i.test(n)).map((n: string) => `${TEXTS_FOLDER}/${n}`) : [];
    const files = new Map<string, string>([...bistTree(dir), ...own].map((f: string) => [f, fs.readFileSync(path.join(dir, f), 'utf8')]));
    const texts = appTexts({ project: PROJECT_FILE, read: readIn(dir), texts: textsIn(dir) });
    if (texts?.escaping) console.warn(`warning: use-escaping of l10n.yaml is not in the package: a text with '…' reads differently there`);
    const packed = packProject(files, texts ? arbsOf.get(texts) ?? [] : [], build);
    fs.writeFileSync(out, projectZip(packed, ((zlib) => (b: Uint8Array) => zlib.deflateRawSync(b))(await imp('node:zlib'))));
    const n = [...packed.keys()].filter(isProjectText).length;
    console.log(`Wrote ${rel(out)}: ${packed.size - n} .bist, ${n} .arb`);
    return 0;
  }
  if (flag('--format')) {
    if (!args.length) { console.error('Usage: node bist.mjs --format <file.bist | folder>…'); return 2; }
    const all = (p: string): string[] => (fs.statSync(p).isDirectory() ? fs.readdirSync(p).filter((n: string) => !n.startsWith('.') && n !== 'node_modules').flatMap((n: string) => { const q = path.join(p, n); return fs.statSync(q).isDirectory() || n.endsWith('.bist') ? all(q) : []; }) : [p]);
    for (const f of args.flatMap(all)) {
      const text = fs.readFileSync(f, 'utf8'), eol = text.includes('\r\n') ? '\r\n' : '\n';
      if (/^\s*\{/.test(text)) continue; // an old .bist holding JSON
      const out = formatBist(text).replace(/\n/g, eol);
      if (out !== text) { fs.writeFileSync(f, out); console.log(`Formatted ${rel(f)}`); }
    }
    return 0;
  }
  if (flag('--split')) {
    if (args.length !== 3) { console.error('Usage: node bist.mjs --split <project.bist> <id of a suite / test> <new.bist>'); return 2; }
    const abs = path.resolve(args[0]), dir = path.dirname(abs), file = path.basename(abs), other = posix(path.relative(dir, path.resolve(args[2])));
    const options = { file, read: readIn(dir), list: () => bistTree(dir) }, text = fs.readFileSync(abs, 'utf8').replace(/\r\n/g, '\n');
    const r = parseBist(text, options);
    if (r.issues.length || !r.json) { console.error(r.issues.map((i) => issueLine(file, i)).join('\n') || `${file}: ${bistNote(r)}`); return 1; }
    let at: [string, number][] | null = null;
    const look = (u: Json, p: [string, number][]) => {
      if (p.length && !at && u.id === args[1]) at = p;
      for (const k of ['pre', 'units', 'after']) if (!at && Array.isArray(u[k])) (u[k] as Json[]).forEach((c, i) => { if (c.type) look(c, [...p, [k, i]]); });
    };
    look(r.json, []);
    if (!at) { console.error(`No item with the id "${args[1]}" in ${args[0]}`); return 1; }
    const done = splitBist(text, at, other, options);
    if ('error' in done) { console.error(done.error); return 1; }
    for (const [f, t] of done.files) { const p = f ? path.join(dir, f) : abs; fs.mkdirSync(path.dirname(p), { recursive: true }); fs.writeFileSync(p, t); console.log(`Wrote ${rel(p)}`); }
    for (const n of done.notes) console.log(`Note: ${n}`);
    return 0;
  }

  const entryFlag = args.indexOf('--entry');
  const entry: string | null = entryFlag >= 0 ? args.splice(entryFlag, 2)[1] : null;
  const dartFlag = args.indexOf('--dart');
  const dartArg: string | null = dartFlag >= 0 ? args.splice(dartFlag, 2)[1] ?? '' : null;
  const mjsFlag = args.indexOf('--mjs');
  const mjsArg = mjsFlag >= 0 ? args.splice(mjsFlag, 2)[1] : null;
  if (args.length !== 2 || (dartArg != null && !dartArg.endsWith('.dart'))) {
    console.error('Usage: node bist.mjs <scripts dir | file.bist> <JSON dir> [--dart <file.dart>] [--entry <file.bist>] [--mjs <.mjs dir>]\n       node bist.mjs --split <project.bist> <id> <new.bist>\n       node bist.mjs --format <file.bist | folder>…\n       node bist.mjs --pack <project folder> <out.zip> [--build <text>]\n       node bist.mjs --to-arb <file.bist | project folder>\n       node bist.mjs --to-bist <file.json | JSON dir> [<out dir>] [--force]');
    return 2;
  }
  const [srcArg, outDir] = args.map((a: string) => path.resolve(a));
  const isFile = fs.existsSync(srcArg) && fs.statSync(srcArg).isFile();
  const srcDir = isFile ? path.dirname(srcArg) : srcArg;
  // .bist: the whole folder tree (hidden folders, node_modules and the output folder aside); .ts: the folder itself
  const tree = (dir: string, at = ''): string[] => fs.readdirSync(dir, { withFileTypes: true }).flatMap((d: any) =>
    d.isDirectory() ? (d.name.startsWith('.') || d.name === 'node_modules' || path.join(dir, d.name) === outDir ? [] : tree(path.join(dir, d.name), `${at}${d.name}/`))
      : d.name.endsWith('.bist') || (!at && d.name.endsWith('.ts') && !d.name.endsWith('.d.ts')) ? [`${at}${d.name}`] : []);
  const all: string[] = isFile ? [path.basename(srcArg)] : tree(srcDir).sort();
  if (entry && !all.includes(posix(path.normalize(entry)))) {
    console.error(`--entry ${entry}: no such file in ${srcDir}`);
    return 1;
  }
  // A folder with a project.bist is one project: one .json
  const only = entry ? posix(path.normalize(entry)) : !isFile && all.includes(PROJECT_FILE) ? PROJECT_FILE : null;
  // The files of a project deeper in the folder are read with its project.bist
  const homes = all.filter((f) => isProjectFile(f)).map((f) => f.slice(0, -PROJECT_FILE.length));
  const files = only ? [only] : isFile ? all : all.filter((f) => isProjectFile(f) || !homes.some((h) => f.startsWith(h)));
  // One file of many: a runTest of another script is only a warning
  const single = isFile || !!only;
  if (!files.length) {
    console.error(`No .bist or .ts files in ${srcDir}`);
    return 1;
  }
  const errors: string[] = [];
  const roots = new Map<string, BistScriptNode>();
  const from = new Map<string, string>();
  /** Ids of items with export: false → their file */
  const off = new Map<string, string>();
  const add = (f: string, json: Json, texts: BistTexts | null = null) => {
    const e = validate(json, f), id = json.id as string;
    let out = e.length ? null : bistForApp(migrate(json));
    if (out && (!('texts' in out) || texts)) {
      const uses = arbUses(out), full = withTexts(out, texts);
      if (uses.length && !texts) e.push(`arb.${uses[0]}: the .arb files of the app are not found: no l10n.yaml above the folder – put them in ${TEXTS_FOLDER}/, or write texts: '…/app_{locale}.arb' in ${PROJECT_FILE}`);
      else out = full.json;
      for (const w of full.warnings) if (texts) console.warn(`${f}: warning: ${w}`);
    }
    const leftOut: string[] = [];
    const look = (u: Json) => { if (isOff(u)) { if (u.id) leftOut.push(u.id as string); } for (const k of ['pre', 'units', 'after']) if (Array.isArray(u[k])) for (const c of u[k] as Json[]) if (c?.type) look(isOff(u) ? { ...c, export: false } : c); };
    look(json);
    for (const x of leftOut) off.set(x, f);
    if (!e.length && !out) {
      if (single) errors.push(`${f}: nothing to export – ${isOff(json) ? 'the script has' : 'all its items have'} export: false`);
      else console.log(`${f}: not exported (${isOff(json) ? 'the script has' : 'all its items have'} export: false)`);
      return;
    }
    if (e.length) errors.push(`${f}:\n  ${e.join('\n  ')}`);
    else if (roots.has(id)) errors.push(`${f} and ${from.get(id)} would both be written to ${id}.json – rename one of them`);
    else { roots.set(id, out as unknown as BistScriptNode); from.set(id, f); }
    for (const w of [...formatWarnings(json), ...localeWarnings(json)]) console.warn(`${f}: warning: ${w}`);
  };

  // .bist: read directly (an old .bist written by BIST Editor before is JSON)
  for (const f of files.filter((x) => x.endsWith('.bist'))) {
    const text = fs.readFileSync(path.join(srcDir, f), 'utf8').replace(/\r\n/g, '\n');
    if (/^\s*\{/.test(text)) {
      try { add(f, JSON.parse(text)); } catch (e: any) { errors.push(`${f}: not valid JSON (${e.message})`); }
      continue;
    }
    let r: BistParsed;
    try { r = parseBist(text, { file: f, read: readIn(srcDir), list: () => bistTree(srcDir), texts: textsIn(path.join(srcDir, path.dirname(f))) }); } catch (e: any) { errors.push(`${f}: ${e.message}`); continue; }
    // A problem of a shared file is found by every file that imports it: say it once
    if (r.issues.length) { for (const i of r.issues) { const l = issueLine(f, i); if (!errors.includes(l)) errors.push(l); } }
    else if (r.json && !r.unit) add(f, r.json, r.texts);
    else console.log(`${f}: ${bistNote(r)}`);
  }

  // The layout of the projects
  for (const f of files.filter((x) => isProjectFile(x))) {
    if (/^\s*\{/.test(readIn(srcDir)(f) ?? '')) continue;
    const dir = path.join(srcDir, path.dirname(f)), inIt: string[] = bistTree(dir), at = f.slice(0, -PROJECT_FILE.length);
    const dirs = fs.readdirSync(dir, { withFileTypes: true }).filter((d: any) => d.isDirectory()).map((d: any) => d.name);
    const ignored = [...new Set(inIt.filter((x) => !inProject(x)).map((x) => x.replace(/\/.*/, '/')))];
    if (ignored.length) console.log(`Ignored, not part of the project: ${ignored.map((x) => at + x).join(', ')}`);
    for (const i of projectIssues(PROJECT_FILE, inIt, dirs)) errors.push(issueLine(f, i));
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

  // The app looks for a runTest id in the same script first, then in the others
  const owner = new Map<string, string[]>();
  const own = new Map([...roots].map(([id, root]) => [id, new Set(collectIds(root).ids)]));
  for (const [f, ids] of own) for (const id of ids) owner.set(id, [...(owner.get(id) ?? []), f]);
  // (not when a file could not be read: the ids in it would all be reported missing)
  if (!errors.length) for (const [script, root] of roots) {
    const file = from.get(script)!;
    for (const id of collectIds(root).runTests) {
      // runTest('login.{{data.account}}'): every id it can become must exist
      const ids = runTestIds(id, root);
      if (ids == null) { console.warn(`${file}: warning: runTest("${id}") – not checked: the values of its {{…}} are not known (only {{data.<key>}} of a setting or of data)`); continue; }
      for (const x of ids) {
        if (own.get(script)!.has(x)) continue;
        const others = (owner.get(x) ?? []).map((o) => from.get(o)!), what = x === id ? 'this id' : `the id "${x}"`;
        if (!others.length && off.has(x)) { errors.push(`${file}: runTest("${id}") – ${what} is left out of the .json (export: false in ${off.get(x)})`); continue; }
        if (!others.length) {
          if (!single) errors.push(`${file}: runTest("${id}") – no item has ${what}`);
          else if (only) console.warn(`${file}: warning: runTest("${id}") – no item of this script has ${what}`);
        }
        if (others.length > 1) console.warn(`${file}: warning: runTest("${id}") – ${what} is in ${others.join(' and ')}: the app runs the first one it loads`);
      }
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
  if (dartArg != null) {
    // r'''…''' takes every character but ''' itself; in JSON a ' only stands inside a text
    const list = [...roots].map(([id, json]) => `  // ${id}.json\n  r'''${JSON.stringify(toRootJson(json)).replace(/'/g, '\\u0027')}''',\n`);
    fs.mkdirSync(path.dirname(path.resolve(dartArg)), { recursive: true });
    fs.writeFileSync(path.resolve(dartArg), `// Written by bin/bist.mjs of flutter_bist from the .bist files – do not edit.\n// Import it only where BIST starts: Bist.init(scripts: bistScripts).\n\nconst bistScripts = <String>[\n${list.join('')}];\n`);
  }
  // Never delete: a .json in the folder may be a script written by hand
  if (!single) {
    const other = fs.readdirSync(outDir).filter((f: string) => f.endsWith('.json') && !written.has(f));
    if (other.length) console.warn(`Kept (not written by this run, delete them if they are old exports): ${other.join(', ')}`);
  }
  console.log(`BIST: ${roots.size} script(s) → ${rel(outDir)}${dartArg ? `, ${rel(path.resolve(dartArg))}` : ''}${mjsDir ? ` (.mjs in ${rel(mjsDir)})` : ''}`);
  return 0;
}

// Run the command line when called directly as `node bist.mjs ...` (not when imported by a script / the browser)
// (compares the file name, not the path: when called through a symlink, import.meta.url is the real path)
if (typeof process !== 'undefined' && import.meta.url.startsWith('file:') && /[\\/]bist\.m?js$/.test(process.argv?.[1] ?? '')) {
  main(process.argv.slice(2)).then((code) => process.exit(code));
}
