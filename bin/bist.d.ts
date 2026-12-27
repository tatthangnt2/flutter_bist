/** Where this package lives: the link of BIST Editor and of the help texts */
export declare const REPO_URL = "https://github.com/tatthangnt2/flutter_bist";
/**
 * Version of the BIST JSON format, at the root of a script file: `"bist": "1.0"`.
 * Not the version of flutter_bist, nor the one of BIST Editor. A new minor only adds things, a new major changes what is
 * there: every 1.x is read (a newer minor with a warning), another major is refused.
 *
 * What is written: 1.0, so that apps not updated yet read the file, and 1.1 when a unit has `needs`, an `expect` checks
 * how a widget looks, or the script has languages, sizes, texts of the app ([formatFor]).
 */
export declare const FORMAT = "1.0";
/** The newest format this version reads and writes – same as `kBistFormat` in the Dart model */
export declare const NEWEST_FORMAT = "1.1";
/** The version to write in [json]: the lowest one that has everything it uses */
export declare function formatFor(json: unknown): string;
/** Conditions of expect / notExpect on how a widget looks – same as `kLookKeys` in the Dart model */
export declare const LOOK_KEYS: string[];
/** `schema` of files written before `"bist"` (the same format as 1.0) – still read, never written */
export declare const SCHEMA = 5;
/** Schema of the old format (root BistSuite / BistSequence) – still read, converted by `migrate` */
export declare const OLD_SCHEMA = 4;
/** Platforms of the `appIds` keys (`<platform>:<package>`) */
export declare const PLATFORMS: string[];
/** Kind of widget for `type:` (`checkbox` also covers switches) */
export declare const WidgetType: {
    readonly button: "button";
    readonly input: "input";
    readonly text: "text";
    readonly image: "image";
    readonly checkbox: "checkbox";
    readonly radio: "radio";
    readonly dropdown: "dropdown";
};
export type WidgetType = (typeof WidgetType)[keyof typeof WidgetType];
export declare const LogLevel: {
    readonly debug: "debug";
    readonly info: "info";
    readonly warn: "warn";
    readonly error: "error";
    readonly damage: "damage";
    readonly success: "success";
};
export type LogLevel = (typeof LogLevel)[keyof typeof LogLevel];
export declare const SwipeDirection: {
    readonly up: "up";
    readonly down: "down";
    readonly left: "left";
    readonly right: "right";
};
/** How `label` / `value` is compared: exact (default), contains, regular expression */
export declare const TextMatch: {
    readonly exact: "exact";
    readonly contains: "contains";
    readonly regex: "regex";
};
export type TextMatch = (typeof TextMatch)[keyof typeof TextMatch];
/** HTTP method for mockApi */
export type HttpMethod = 'GET' | 'POST' | 'PUT' | 'PATCH' | 'DELETE';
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
/** Secret-looking keys / paths – getEnv, getLog refuse them */
export declare const SECRET_PATTERN: RegExp;
/** Placeholders replaced at run time: `{{tc:group.field}}`, `{{env:key}}`, `{{data.key}}`, `{{arb.key}}`, `{{date:+1}}` (`dd/MM/yyyy`; other format: `{{date:+1|d}}`, `{{date|dd-MM-yyyy}}`), `{{now}}`, `{{i}}`, `{{variable}}` */
export declare const VALUE_PATTERN: RegExp;
export declare const COMMANDS: string[];
type Json = Record<string, unknown>;
/** Operators of the command `compare` – same as `kCompareOps` in the Dart model */
export declare const COMPARE_OPS: string[];
/** Keys of `data` / ids of `settings` */
export declare const DATA_KEY: RegExp;
/** Language code of `locale`: `vi`, `en`, `en-US`, `zh-Hant-TW` (`_` is accepted for `-`) */
export declare const LOCALE: RegExp;
/** Screen sizes every script can use – same as `kBistSizes` in the Dart model */
export declare const BIST_SIZES: Record<string, [number, number]>;
/** `fold=344x882` → its name and size; `phone` → the size it has here; null: not a size */
export declare function bistSize(v: unknown): {
    name: string;
    width: number;
    height: number;
} | null;
/** Left out of the app's .json, with everything in it (`export: false`) */
export declare const isOff: (u: unknown) => boolean;
/**
 * The script as it goes into the app's .json: without the items that have `export: false`, the suites that hold nothing else,
 * and the field itself. null: nothing is left to export.
 */
export declare function bistForApp(json: Json): Json | null;
/** The version of a script file made for a newer flutter_bist / BIST Editor (`format 2.0`, `schema 6`), else null */
export declare function newerFormat(json: Json): string | null;
/** What is wrong with the format version of a script file (root BistScript), null when it can be read */
export declare function formatError(json: Json): string | null;
/** Validates a script file's JSON (new or old format), returns the list of errors. [fileName]: check the root id matches the file name. [forApp]: it is the app's .json, which has no `export` field. Items with `export: false` are not checked. Not errors: formatWarnings, localeWarnings. */
export declare function validate(json: Json, fileName?: string, forApp?: boolean): string[];
/** Warnings that do not stop a script (besides localeWarnings): old format, minVersion / maxVersion ignored, data keys that look secret, passwords typed */
export declare function formatWarnings(json: Json): string[];
/**
 * A script file's JSON in the new format, with `"bist": "1.0"` instead of `schema` at the root; the old format (root BistSuite / BistSequence, schema 4)
 * as a `"type": "script"` root with the same id and name, minVersion / maxVersion removed. A root with pre / after actions
 * (run around EACH child), manual, or a sequence becomes the one unit of the script (its tests are numbered 1.x – ids stay).
 * Same as `migrateScriptJson` of the Dart model.
 */
export declare function migrate(json: Json): Json;
/**
 * Warnings (not errors – the script still runs): steps that find a widget by text only in a suite / case without
 * `locale` – they fail on a device in another language. One line each: `1 "Wrong code" step 2: finds by text but no
 * locale is set – add id or locale`.
 */
export declare function localeWarnings(json: Json): string[];
/**
 * Ids a `runTest` id can become: `login.{{data.account}}` → `login.test`, `login.review` (each value of the
 * `{{data.<key>}}`: options of a choice setting, true / false of a toggle, the default of a text setting, the values of
 * `data.<key>` anywhere in the script). An id without `{{…}}` → itself. `null`: a placeholder whose values are not known
 * (another kind of `{{…}}`, a key with no value anywhere) – not checked.
 */
export declare function runTestIds(id: string, root: BistUnitNode | BistScriptNode): string[] | null;
/** Every id and every `runTest` in the tree */
export declare function collectIds(root: BistUnitNode | BistScriptNode): {
    ids: string[];
    runTests: string[];
};
/** Test data provided by the app (`BistProvider.testData`, e.g. test accounts) – keeps passwords out of scripts */
export declare const tc: (group: string, field: string) => string;
/** Environment info used directly in text (see getEnv) */
export declare const env: (key: string) => string;
/** A value of `data` (script → suite → case, the nearest wins; the chosen settings win over all) used in text: `{{data.<key>}}`. No passwords / codes in data: use tc(). */
export declare const dataValue: (key: string) => string;
/** Taps the widget matching all given properties */
export declare const tap: (f: Find & Opt) => BistAction;
/** Long press (700 ms) */
export declare const tapLong: (f: Find & Opt) => BistAction;
/** Double tap */
export declare const tapDouble: (f: Find & Opt) => BistAction;
/** Moves the mouse over the widget (web, desktop: tooltips, hover menus) */
export declare const hover: (f: Find & Opt) => BistAction;
/** Puts a finger on the widget and keeps it there, until touchUp */
export declare const touchDown: (f: Find & Opt) => BistAction;
/** Moves the finger of touchDown: off the widget found, or by dx / dy logical pixels (negative: left / up) */
export declare const touchMove: (f: Find & Opt & {
    dx?: number;
    dy?: number;
}) => BistAction;
/** Lifts the finger of touchDown */
export declare const touchUp: (o?: Omit<Opt, "timeout">) => BistAction;
/** Enters text (replaces existing text, '' clears it); no finder = the focused field. Dropdown: the text of the item to pick. */
export declare const input: (value: string, f?: Find & Opt) => BistAction;
/** Picks a date `dd/MM/yyyy` (or `{{date:+1}}`) */
export declare const inputDate: (value: string, f?: Find & Opt) => BistAction;
/** Picks a date range */
export declare const inputDateRange: (start: string, end: string, f?: Find & Opt) => BistAction;
/** Sample file for the next file / image picker: downloads `url` (https, cached) when reached */
export declare const pickFile: (url: string, o?: {
    name?: string;
    note?: string;
}) => BistAction;
/** Waits until a widget matching all properties is visible (scrolls to find it); only `route` = waits for that screen */
export declare const expect: (f: Find & FieldState & Opt) => BistAction;
/** Waits until the widget is gone; with field conditions: the field must exist but not match them */
export declare const notExpect: (f: Find & FieldState & Opt) => BistAction;
/** Goes back / closes the dialog */
export declare const back: (o?: Omit<Opt, "timeout">) => BistAction;
/** Swipe: up = see content below, down = pull to refresh; with a finder, swipes inside the scrollable containing that widget */
export declare const swipe: (direction: SwipeDirection, f?: Find & Omit<Opt, "timeout">) => BistAction;
/** Waits exactly ms milliseconds */
export declare const wait: (ms: number, o?: {
    note?: string;
    shot?: boolean;
}) => BistAction;
/** Sends the app to the background for ms milliseconds, then brings it back (lifecycle states only: the system does not suspend it) */
export declare const toBackground: (ms: number, o?: {
    note?: string;
    shot?: boolean;
}) => BistAction;
/** Runs the item with this id (a sub-script), then continues */
export declare const runTest: (script: string, o?: {
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Repeats steps with {{i}} = from..to (at most 200 iterations) */
export declare const loop: (from: number, to: number, steps: BistAction[], o?: {
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** While the condition (expect / notExpect / compare / and / or) holds, runs steps; stops when it doesn't; fails after max iterations (default 20) */
export declare const loopWhile: (condition: BistAction, steps: BistAction[], o?: {
    max?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Compares two values, each a text (with placeholders), a number or true / false; the condition of ifThen / loopWhile, or a step that fails when it is not true */
export declare const compare: (left: string | number | boolean, op: "==" | "!=" | ">" | ">=" | "<" | "<=", right: string | number | boolean, o?: {
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Holds when every condition does (.bist: `a && b`); the ones after the first that does not are not checked */
export declare const and: (conditions: BistAction[], o?: {
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Holds when one of the conditions does (.bist: `a || b`); the ones after it are not checked */
export declare const or: (conditions: BistAction[], o?: {
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Holds when the condition does not (.bist: `!a`) */
export declare const not: (condition: BistAction, o?: {
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Runs steps when the condition (compare / expect / notExpect / and / or / not) holds, the steps of `else` when it does not; .bist: `if (env('user.name') == '') { … } else { … }` */
export declare const ifThen: (condition: BistAction, steps: BistAction[], o?: {
    else?: BistAction[];
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Random integer min..max saved to {{name}}; format may contain `{value}` */
export declare const randInt: (name: string, min: number, max: number, o?: {
    format?: string;
    note?: string;
}) => BistAction;
/** Random text of length minLength..maxLength saved to {{name}} */
export declare const randText: (name: string, minLength: number, maxLength: number, o?: {
    chars?: string;
    format?: string;
    note?: string;
}) => BistAction;
/** Text of a widget / input → {{name}} */
export declare const getText: (name: string, f: Find & Omit<Opt, "shot">) => BistAction;
/** Value from the newest app log whose tag contains `tag`, at `path` (e.g. responseBody.data.userId) → {{name}} */
export declare const getLog: (name: string, tag: string, o?: {
    path?: string;
    level?: LogLevel;
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** user.id, user.name, user.role, user.logged, app.id, app.name, app.version, env, server.name, server.url, route, locale, size, setting:<name>, values provided by the app (`Bist.instance.values`, `BistProvider.env`) → {{name}} */
/**
 * Reads environment info [key] into variable [name]. With `value`: fails (→ `onError`) when the value differs (case-insensitive),
 * e.g. log in only when not already logged in as that user:
 * `getEnv('u', 'user.userName', { value: tc('Admin', 'userName'), onError: [runTest('logout'), ...loginSteps] })`
 */
export declare const getEnv: (name: string, key: string, o?: {
    value?: string;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Writes to the step log and the BIST| log */
export declare const log: (message: string, o?: {
    note?: string;
}) => BistAction;
/** Short message on screen (3 seconds) */
export declare const toast: (message: string, o?: {
    note?: string;
}) => BistAction;
/** Confirmation dialog for the tester: Yes passes, No fails (waits up to 5 minutes) */
export declare const confirm: (message: string, o?: {
    yes?: string;
    no?: string;
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Dialog asking the tester for input (OTP…) → {{name}} */
export declare const ask: (name: string, message: string, o?: {
    initial?: string;
    hint?: string;
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Goes straight to a route */
export declare const nav: (path: string, o?: Opt) => BistAction;
/** Switches the server, like picking one in the app's server settings */
export declare const server: (name: string, o?: {
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Switches the app's language (`vi`, `en-US`) and waits for the rebuilt screen (`BistProvider.switchLocale`). Not switched back by itself – a suite / case `locale` is. */
export declare const locale: (code: string, o?: {
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Turns the app's test toggle `id` on / off (`BistProvider.toggles`, declared by the app's developers). Not turned back by itself. */
export declare const toggle: (id: string, on: boolean, o?: {
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Saves every element on screen (type, label, Key, state – like MCP snapshot) as `snapshot_<phase>_<step>.txt` in the test's result folder, next to its screenshots */
export declare const snapshot: (o?: {
    note?: string;
}) => BistAction;
/** Waits for a new app log whose tag contains `tag` – new since the previous step started, or `since`: `'case'` (the test
 *  started), `'run'` (the run started) or a step number of the test (when optional steps sit between the action and the check) */
export declare const expectLog: (tag: string, o?: {
    level?: LogLevel;
    since?: "case" | "run" | number;
    timeout?: number;
    note?: string;
    onError?: BistAction[];
}) => BistAction;
/** Requests whose URL contains `api` (and match `method`, if given) get a fake response: `status` (default 200), `body` (JSON text or object),
 *  after `delay` ms, for `times` requests, then it removes itself. Use it to test error screens, empty data, slow networks. */
export declare const mockApi: (api: string, o?: {
    status?: number;
    body?: string | object;
    delay?: number;
    times?: number;
    method?: HttpMethod;
    keep?: boolean;
    enable?: boolean;
    note?: string;
}) => BistAction;
/** Simulates going offline (`on` defaults to true) or back online (`on: false`): every request fails with "Disconnected".
 *  `keep: true`: stays after the run until `offline({ on: false })` or `resetApi` */
export declare const offline: (o?: {
    on?: boolean;
    keep?: boolean;
    note?: string;
}) => BistAction;
/** Removes every active mockApi / offline */
export declare const resetApi: (o?: {
    note?: string;
}) => BistAction;
/** Frame timing of the steps in between: `perf('start')`, the steps, then `perf('stop', { maxSlowPercent: 5, maxP90Ms: 16 })`.
 * Works in release builds (Flutter `FrameTiming`); the summary goes to the step log, the `BIST|` line and `{{perf}}` (JSON).
 * Numbers from a debug build or a simulator only compare before / after. */
export declare const perf: (mode: "start" | "stop", o?: {
    budgetMs?: number;
    maxSlowPercent?: number;
    maxP90Ms?: number;
    note?: string;
}) => BistAction;
/** One test: the actions in steps */
export declare const BistCase: (p: UnitProps & {
    steps?: BistAction[];
}) => BistCaseNode;
/** Suite: independent children; pre / after run around each child. */
export declare const BistSuite: (p: UnitProps & {
    units: BistUnitNode[];
}) => BistSuiteNode;
/** Suite run in order: if a child fails, the remaining children are skipped; pre / after run once */
export declare const BistSequence: (p: UnitProps & {
    units: BistUnitNode[];
}) => BistSuiteNode;
/**
 * Root of a script file: the apps it is for (`appIds`), who published it and when, `data`, run `settings`, `pre` / `after`
 * units run once before / after the whole script, and its `units`. One script file = one BistScript.
 */
export declare const BistScript: (p: ScriptProps) => BistScriptNode;
/** Run settings of a script (`settings: [...]`): free text, on / off, one of a list */
export declare const BistSetting: {
    text: (id: string, label: string, value: string, o?: {
        hint?: string;
    }) => BistSettingNode;
    toggle: (id: string, label: string, value: boolean, o?: {
        hint?: string;
    }) => BistSettingNode;
    choice: (id: string, label: string, options: string[], value: string, o?: {
        hint?: string;
    }) => BistSettingNode;
};
/** Script file JSON (root with bist); an old root BistSuite is converted (`migrate`) */
export declare const toRootJson: (root: BistScriptNode | BistSuiteNode) => Json;
/** Prints the script file JSON – at the end of each `<id>.ts` file: `printJson(script)`. Throws on errors instead of printing. */
export declare function printJson(root: BistScriptNode | BistSuiteNode): void;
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
    at?: {
        line: number;
        col: number;
        from: number;
        to: number;
    };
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
export declare function bistResolve(from: string, target: string): string;
/** What to write in an import of the file [from] to reach [target] */
export declare function bistRelative(from: string, target: string): string;
interface SrcPos {
    line: number;
    col: number;
    off: number;
}
/** Constants written as `WidgetType.button` (a plain string `'button'` works too) */
export declare const BIST_ENUMS: Record<string, Record<string, string>>;
type ArgType = 'stepsMap' | 'scalar' | 'str' | 'int' | 'num' | 'bool' | 'steps' | 'step' | 'units' | 'map' | 'strMap' | 'strList' | 'setting' | 'settings' | 'since' | 'body' | 'any' | 'enum';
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
/** Every function of a .bist file: the BIST commands (same names as `cmd`), test / suite / sequence / script, settings, placeholders */
export declare const BIST_SIGNATURES: Record<string, BistSignature>;
/** Names of the ready-made test cases: `testcase.ITA_0301`, `components.button` */
export declare const bistLibNames: () => {
    testcase: string[];
    components: string[];
};
/** What a ready-made test case does ('' for other names) */
export declare function bistLibDoc(name: string): string;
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
    entries?: {
        key: Ast;
        value: Ast;
    }[];
    name?: string;
    args?: Ast[];
    named?: {
        name: string;
        pos: SrcPos;
        end: number;
        value: Ast;
    }[];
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
/** Blocks among steps, with how they are written */
export declare const BIST_BLOCKS: Record<string, string>;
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
/** Folders every project has, beside project.bist; the scripts of each are a group of the tree: `<id>.screens` */
export declare const PROJECT_FOLDERS: string[];
/** Files every project has, beside project.bist: `data(…);` and `setting(…);` */
export declare const PROJECT_FILES: string[];
/** The folder of a project for the .arb files of its texts. Not needed: without them the app's own are read */
export declare const TEXTS_FOLDER = "localizations";
export declare const PROJECT_FILE = "project.bist";
/** [file] (path from the folder of the project) is one of its .arb files */
export declare const isProjectText: (file: string) => boolean;
/** [file] (path from the folder of the project file [main]) is a part of the project: everything else there is ignored */
export declare function inProject(file: string, main?: string): boolean;
/** Why [file] can't be in the project of [main] */
export declare const outsideProject: (file: string, main?: string) => string;
/** [file] is the file of a project */
export declare const isProjectFile: (file: string) => boolean;
/** What is missing in the layout of a project; what is wrong in its files is told by [parseBist]. [file]: its project file; [files]: every .bist beside it; [dirs]: the folders there (missing: not checked) */
export declare function projectIssues(file: string, files: Iterable<string>, dirs?: Iterable<string>): BistIssue[];
/** The files of a new project: one small item in every folder, to start from */
export declare function newProjectFiles(name: string): Map<string, string>;
export declare const BIST_LIBRARY_NOTE = "Only functions for other files: nothing to export";
/** What to say about a file that has no script of its own */
export declare const bistNote: (r: {
    holds?: string;
    unit?: boolean;
}) => string;
/** The names in data.bist, setting.bist of the project [file] is in; null: they can't be read here */
export declare function projectNames(o: BistReadOptions): {
    data: Set<string>;
    setting: Set<string>;
} | null;
/** The texts of the app as the project says, read with [o]; [root]: the script(…) of project.bist, when it is the text itself */
export declare function appTexts(o: BistReadOptions, root?: Ast): BistTexts | null;
/** Reads a .bist file (Dart subset), the files it imports – for project.bist: every file of the project – into the script JSON. No code is run. */
export declare function parseBist(src: string, options?: BistReadOptions): BistParsed;
/** Reads the code of one test(…) / suite(…) / sequence(…) (BIST Editor: the code of the selected item) with the file's [helpers] */
export declare function parseBistUnit(src: string, helpers?: BistHelper[], texts?: BistTexts | null): {
    json: Json | null;
    issues: BistIssue[];
};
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
    via: {
        name: string;
        from: number;
        to: number;
        ind: string;
        file?: string;
    } | null;
    /** It is a whole file of the project: [from]…[to] is all of that file */
    whole?: boolean;
}
/** [parseBist], read once while the text and the files it uses stay the same (do not change the result) */
export declare function bistParsed(src: string, options?: BistReadOptions): BistParsed;
/** The file a parsed unit is the whole of, else undefined */
export declare const bistUnitFile: (o: object) => string | undefined;
/** The folder a suite of a project stands for; [name]: only its files with `group: '[name]'`. undefined: a unit someone wrote */
export declare const bistGroup: (o: object) => {
    folder: string;
    name?: string;
} | undefined;
/** The file a parsed unit is written in; undefined = the text itself */
export declare const bistFileOf: (o: object) => string | undefined;
export declare function bistUnitAt(src: string, path: [string, number][], options?: BistReadOptions): BistUnitPlace | null;
/** What [patchBistFiles] changed. [files]: path → text of the other files (new ones too); [moved]: old path → new path; [removed]: files to delete */
export interface BistPatch {
    text: string;
    files: Map<string, string>;
    moved: Map<string, string>;
    removed: string[];
}
type PatchOptions = {
    helpers?: BistHelper[]; /** The code of a new unit: [text] = a file that holds it */
    made?: {
        unit: Json;
        text: string;
    };
} & BistReadOptions;
/**
 * The .bist text [src] changed to hold [json]: only the items whose own fields changed are written again (their lists of
 * steps / units that did not change keep their text, comments and helper calls); the rest of the file stays as it is.
 * null when that is not possible (the file has errors, an item made by a helper changed…) – then write the file with toBist.
 * With several files use [patchBistFiles]: here a change in another one gives null.
 */
export declare function patchBist(src: string, json: Json, options?: PatchOptions): string | null;
/** Like [patchBist], each item written in the file it is in. In a project a unit added to a folder gets a file, one taken away loses it */
export declare function patchBistFiles(src: string, json: Json, options?: PatchOptions): BistPatch | null;
/** New texts of the files changed by [splitBist]; '' = the text given. [notes]: what to look at afterwards */
export type BistRefactor = {
    files: Map<string, string>;
    notes: string[];
} | {
    error: string;
};
/**
 * Moves the unit at [path] to the new file [target] of the project (in components, screens or workflows), with the functions
 * and imports it needs.
 */
export declare function splitBist(src: string, path: [string, number][], target: string, options?: BistReadOptions): BistRefactor;
/** The files that import [target] ([files]: path → text) */
export declare function bistImporters(files: Map<string, string>, target: string): string[];
/**
 * Renames / moves files ([moves]: old path → new path): the imports that lead to them and their own imports are corrected.
 * An item whose id is its file name gets the new name as id, also in runTest('…').
 * [files]: path → text of every file of the folder. Returns the texts that change, by new path.
 */
export declare function moveBist(files: Map<string, string>, moves: Map<string, string>): {
    files: Map<string, string>;
    notes: string[];
} | {
    error: string;
};
/** How to search: [case] = match case, [word] = whole words (of any language), [regex] = the query is a regular expression */
export interface BistFindOptions {
    case?: boolean;
    word?: boolean;
    regex?: boolean;
    limit?: number; /** The texts of the app: words it shows are found at the `arb.<key>` that says them */
    texts?: BistTexts | null;
}
/** A place found: [file], [line] and [col] (from 1), [from] / [to] in the text of the file, [text] = the whole line; [with]: what replaces it; [says]: the words are in the text of the app this `arb.<key>` stands for (not replaced here) */
export interface BistHit {
    file: string;
    line: number;
    col: number;
    from: number;
    to: number;
    text: string;
    with?: string;
    says?: string;
}
/**
 * Finds [query] in the files ([files]: path → text), line by line. [replace]: every hit also says what would replace it
 * (with [regex]: `$1`, `$&`, `$<name>` are the parts found). [more]: there are more than [limit] hits.
 */
export declare function findBist(files: Map<string, string>, query: string, options?: BistFindOptions, replace?: string): {
    hits: BistHit[];
    more: boolean;
} | {
    error: string;
};
/**
 * Puts `with` of every hit in its place. [files]: the texts that change. [broken]: files that could be read before and can't
 * be read after it, with their first problem (a quote in a text, a function that another file still calls by its old name…).
 */
export declare function replaceBist(files: Map<string, string>, hits: BistHit[]): {
    files: Map<string, string>;
    broken: {
        file: string;
        issue: BistIssue;
    }[];
};
/**
 * The unit at [path] as a .bist file of its own that needs no other file (a backup, or to use in another script): `suite(…);`,
 * or a script(…) with the settings it reads. Functions of the same file go with it; what comes from other files is written
 * out ([expanded]).
 */
export declare function exportBist(src: string, path: [string, number][], options?: BistReadOptions): {
    text: string;
    expanded: boolean;
} | {
    error: string;
};
/**
 * A file that holds a script(…) as a file with the unit it is in another script: a suite; with pre / after units a sequence,
 * so that they still run once; a script around one test, the test. [src] reads without problems and imports no units.
 */
export declare function scriptToUnit(src: string, options?: BistReadOptions): {
    text: string;
    unit: Json;
    settings: Json[];
    data?: Json;
    appIds?: Json;
} | {
    error: string;
};
/**
 * Puts the item of the file [text] (.bist, or the JSON of the app) into the list `units` of the item at [parent], at [index]
 * (in a folder of a project: as a file of its own). Its functions and settings come along. Ids that are already used get a
 * number. [path]: where the new item is.
 */
export declare function importBist(src: string, parent: [string, number][], index: number, text: string, options?: BistReadOptions): {
    files: Map<string, string>;
    notes: string[];
    path: [string, number][];
} | {
    error: string;
};
/** Position (line, column, offsets) in the .bist text of each unit / step of the last parse – for jumping from the tree to the code */
export declare function bistPosition(o: object): {
    line: number;
    col: number;
    from: number;
    to: number;
    file?: string;
} | null;
/**
 * Reads the code of one item in BIST Editor: `pre: [ … ], steps: [ … ], after: [ … ]` ([sections] = the allowed names and
 * whether they hold steps or units; [helpers] = the helper functions of the file). Missing sections are [].
 */
export declare function parseBistSections(src: string, sections: Record<string, 'steps' | 'units'>, helpers?: BistHelper[]): {
    values: Record<string, Json[]> | null;
    issues: BistIssue[];
};
/**
 * Formats .bist code (a whole file or one item) and keeps its comments, imports and calls. As in Dart: a comma after the last
 * parameter / item puts each one on its own line; without it they stay on one line while it fits in 110 columns.
 * Text that can't be read (a string or bracket not closed) is returned as it is.
 */
export declare function formatBist(src: string): string;
/** The .arb files of an app: [of] language → key → message, [base] = the language of the template */
export interface BistTexts {
    base: string;
    of: Record<string, Record<string, string>>;
    /** What the template says about the values in a message: key → name → its type, format */
    values: Record<string, Record<string, {
        type?: string;
        format?: string;
    }>>;
    /** `use-escaping: true` in l10n.yaml: '…' in a message is text as it is */
    escaping?: boolean;
}
/** Reads the .arb files of an app. [template]: the name of the one the others are translated from (missing: the one with the most keys) */
export declare function readTexts(files: Iterable<{
    name: string;
    text: string;
}>, template?: string, escaping?: boolean): BistTexts | {
    error: string;
};
/** What l10n.yaml says: where the .arb files are and which one is the template */
export declare function readL10nYaml(text: string): {
    dir: string;
    template: string;
    escaping: boolean;
};
/** The language of [t] that is [locale], else null */
export declare const textsLocale: (t: BistTexts, locale: string) => string | null;
/**
 * The texts among the [files] of an app (its .arb files, l10n.yaml: path → text, all from the same folder) for the project in
 * [dir]: those in its folder localizations, else those of [pattern], the `texts:` of project.bist, else those of the nearest l10n.yaml above it, else the only .arb files.
 */
export declare function findAppTexts(files: Map<string, string>, dir?: string, pattern?: string): BistTexts | {
    error: string;
} | null;
type Deflate = (data: Uint8Array, path: string) => Uint8Array | undefined;
/** The .zip of [files] (path → text). A folder every project has stays in it when it is empty: with a .gitkeep, as on disk */
export declare function projectZip(files: Map<string, string>, deflate?: Deflate): Uint8Array;
/**
 * The files of a project to give out with a build: [files] (path → text) with the [arbs] of the app in its folder localizations.
 * [build]: which build they belong to, written on the first line of project.bist
 */
export declare function packProject(files: Map<string, string>, arbs: {
    name: string;
    text: string;
}[], build?: string): Map<string, string>;
/** The values a text needs, in the order the function of the app has them */
export declare function arbParams(t: BistTexts, key: string): string[];
/** The text of [key] in [locale] with the values [args]; that of the template where it is not translated ([missing]), as in the app */
export declare function arbText(t: BistTexts, key: string, locale: string, args?: Record<string, string | number>): {
    text: string;
    missing?: boolean;
} | {
    error: string;
};
/** The parameters of the functions in [srcs] a step finds by: `open(tab) => [tap(tab)]` → open: [{whole: true}] */
export declare function arbHelpers(srcs: string[]): Map<string, ({
    whole: boolean;
} | undefined)[]>;
/** The texts written in [src] that are texts of the app in [locale] → `arb.<key>`: those that are one text only. [unsure]: the others to look at. [helpers]: the functions of the other files ([arbHelpers]) */
export declare function toArb(src: string, t: BistTexts, locale: string, helpers?: Map<string, ({
    whole: boolean;
} | undefined)[]>): {
    text: string;
    changed: number;
    unsure: {
        line: number;
        text: string;
        keys: string[];
    }[];
    unknown: {
        line: number;
        text: string;
    }[];
};
/** Each `arb.<key>` written in [src] that is a text of the app, and what it says in [locale] ([missing]: not translated, that of the template) */
export declare function arbMarks(src: string, t: BistTexts, locale: string): {
    from: number;
    to: number;
    key: string;
    text: string;
    missing?: boolean;
}[];
/** Every `{{arb.…}}` in [json]: what is in the braces after `arb.` */
export declare function arbUses(json: unknown): string[];
/**
 * [json] with the `texts` its steps read, in the languages it runs in (those of `locales`, else its `locale`, else all of
 * the app's). [warnings]: languages without a translation, or without a file.
 */
export declare function withTexts(json: Json, t: BistTexts | null): {
    json: Json;
    warnings: string[];
};
/** A Dart string literal: raw r'…' for regular expressions / backslashes, $ escaped */
export declare function dartString(s: string): string;
/** Options of toBist */
export interface ToBistOptions {
    /** Helpers of the file the script was read from: runs of steps they make are written as calls again */
    helpers?: BistHelper[];
    /** Also make helpers for repeated runs of steps (default true) */
    autoHelpers?: boolean;
    /** Line ending (default '\n') */
    eol?: string;
}
/**
 * Writes a script JSON (BIST format 1.0; the old format is converted first) as a .bist file: one step per line, so a Git diff
 * shows only the changed steps. Runs of steps made by the [options.helpers] of the original file, and runs repeated in the
 * script, are written as helper calls. `parseBist(toBist(json)).json` equals the JSON.
 */
export declare function toBist(json: Json, options?: ToBistOptions): string;
/** The steps of one list as .bist code (BIST Editor: the code of an item); [ind] = indentation of the line; runs made by [helpers] are written as their calls */
export declare function stepsToBist(steps: Json[], ind?: string, col?: number, helpers?: BistHelper[], settings?: Json[]): string;
/** One unit as .bist code (BIST Editor: Format of the selected item) */
export declare function unitToBist(unit: Json, helpers?: BistHelper[], settings?: Json[]): string;
/** Units of a list as .bist code (the script's pre / after in BIST Editor) */
export declare function unitsToBist(units: Json[], ind?: string, col?: number, helpers?: BistHelper[], settings?: Json[]): string;
/** The texts of the app with [word] in their name or in what they say, without regard to accents: the best first */
export declare function findTexts(t: BistTexts | null, word: string, locale?: string): BistCompletion[];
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
/** Short signature: `tap([label], {id, type, …})` */
export declare function bistSignatureText(name: string): string;
/** The parameters of a function with their types, for the help box: one line each. `optional`: may be left out (shown in [ ]) */
export declare function bistSignatureLines(name: string): {
    name: string;
    type: string;
    optional?: boolean;
}[];
/** Anchor of a function in docs/references/scripts.md (each has an `<a id="…">` there; a test checks it) */
export declare const bistDocAnchor: (name: string) => string;
/** The page about a function on GitHub, at its row */
export declare const bistDocUrl: (name: string) => string;
/**
 * Suggestions at [offset] of a .bist text (or of the code of one item when [o.sections] is given): commands and helpers in a
 * list of steps, test / suite / sequence in units, parameter names inside a call, constants (WidgetType.button), true /
 * false, ids in runTest('…'), the names after `data.`, `setting.`, `env.`. Returns the range the suggestion replaces.
 */
export declare function bistCompletions(src: string, offset: number, o?: {
    helpers?: string[];
    ids?: string[];
    sections?: string[];
    top?: 'units'; /** What can follow `data.`, `setting.`, `env.` */
    names?: Record<string, string[]>; /** The texts of the app, what follows `arb.`; [locale]: the language they are found and shown in */
    texts?: BistTexts | null;
    locale?: string;
}): {
    from: number;
    to: number;
    items: BistCompletion[];
} | null;
/** The call the cursor is in, for the signature line: name, its parameters, the one being typed */
export declare function bistSignatureAt(src: string, offset: number): {
    name: string;
    text: string;
    param?: string;
} | null;
/** Type of a parameter for help texts: `int`, `WidgetType`… ([of]: the function it belongs to, when known) */
export declare function bistParamType(key: string, of?: string): string;
/** Same JSON, key order aside (a script round trip JSON → .bist → JSON keeps every value) */
export declare function jsonEquals(a: unknown, b: unknown): boolean;
/** Error with a line number */
export interface Diagnostic {
    line: number;
    message: string;
}
export declare const MINI_LIB = "\ninterface Array<T> { length: number; [n: number]: T; map<U>(f: (v: T, i: number) => U): U[]; filter(f: (v: T, i: number) => unknown): T[]; forEach(f: (v: T, i: number) => void): void; some(f: (v: T, i: number) => unknown): boolean; every(f: (v: T, i: number) => unknown): boolean; find(f: (v: T, i: number) => unknown): T | undefined; includes(v: T): boolean; indexOf(v: T): number; slice(a?: number, b?: number): T[]; join(s?: string): string; push(...v: T[]): number; concat(...v: (T | T[])[]): T[]; }\ninterface ArrayConstructor { from<T>(a: { length: number }, f?: (v: unknown, i: number) => T): T[]; isArray(v: unknown): v is unknown[]; }\ndeclare const Array: ArrayConstructor;\ninterface ReadonlyArray<T> { length: number; readonly [n: number]: T; }\ninterface Boolean {} interface Function {} interface CallableFunction {} interface NewableFunction {} interface IArguments {}\ninterface Number { toString(r?: number): string; } interface Object {} interface RegExp {}\ninterface String { length: number; replace(a: string | RegExp, b: string): string; padStart(n: number, s?: string): string; toUpperCase(): string; toLowerCase(): string; trim(): string; }\ninterface TemplateStringsArray extends ReadonlyArray<string> {}\ntype Record<K extends keyof any, T> = { [P in K]: T };\ntype Partial<T> = { [P in keyof T]?: T[P] };\ntype Pick<T, K extends keyof T> = { [P in K]: T[P] };\ntype Exclude<T, U> = T extends U ? never : T;\ntype Omit<T, K extends keyof any> = Pick<T, Exclude<keyof T, K>>;\ndeclare const console: { log(...a: unknown[]): void };\ndeclare const Math: { random(): number; floor(n: number): number; ceil(n: number): number; round(n: number): number; min(...n: number[]): number; max(...n: number[]): number };\ndeclare const JSON: { stringify(v: unknown, r?: unknown, s?: number | string): string; parse(s: string): any };\n";
/** Transpiles TS → CommonJS JS (import 'flutter_bist' / '@tlt/bist' becomes require) – [ts] is the `typescript` module */
export declare function transpile(ts: any, source: string, fileName: string): {
    code: string;
    errors: Diagnostic[];
};
/**
 * Type checks a script (command names, parameter names, value types). [bist]: the contents of `bist.d.ts`, or `bist.ts` itself (the browser
 * reads it directly, no build needed). [libFiles]: TypeScript lib files (the command line passes the real libs; the browser leaves it empty – minimal
 * base types are used). Only returns errors of the script file.
 */
export declare function typecheck(ts: any, source: string, fileName: string, bist: string, libFiles?: Record<string, string>): Diagnostic[];
/**
 * Standalone `.mjs` file: the library embedded ([bistSource] = contents of `bist.mjs`) + the transpiled script ([code], CommonJS).
 * Run: `node <id>.mjs` (or import it in a module Web Worker) – prints JSON.
 */
export declare function bundleMjs(id: string, fileName: string, code: string, bistSource: string): string;
export {};
