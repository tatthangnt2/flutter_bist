// BIST Editor in VS Code: a custom text editor. The page (media/bist-editor.html, built by build.mjs) shows the tree and the
// code; the text document stays the source of truth: the page sends the edited text ("edit"), VS Code saves it (undo, Git,
// dirty marker as for any file). Changes made outside the page (text editor, Git) are sent back to it ("load").
// A script made of several files (import 'x.bist'): the page also gets the other .bist files of the folder ("files") and sends
// back the ones it changed with "edit"; "openFile" opens one of them in its own tab.
// A .bist file renamed or moved in the Explorer: the imports that lead to it and its own are corrected (moveBist of bist.mjs).
'use strict';
const vscode = require('vscode');
const crypto = require('crypto');
const path = require('path');

/** @param {vscode.ExtensionContext} context */
function activate(context) {
  const provider = new BistEditorProvider(context);
  const opts = { webviewOptions: { retainContextWhenHidden: true }, supportsMultipleEditorsPerDocument: false };
  context.subscriptions.push(
    vscode.window.registerCustomEditorProvider('flutterBist.editor', provider, opts),
    vscode.window.registerCustomEditorProvider('flutterBist.jsonEditor', provider, opts),
    vscode.workspace.onWillRenameFiles((e) => e.waitUntil(fixImports(e.files, context.extensionUri))),
    vscode.workspace.onDidRenameFiles(saveFixed),
    vscode.workspace.onWillDeleteFiles((e) => { warnUsed(e.files, context.extensionUri); }),
  );
}

// A script kept in a big folder must not read the whole disk
const MAX_FILES = 500, MAX_DIRS = 1000;
const decode = (bytes) => Buffer.from(bytes).toString('utf8');
const openDoc = (uri) => vscode.workspace.textDocuments.find((d) => d.uri.toString() === uri.toString() && !d.isClosed);

// ---- Files renamed, moved or deleted in the Explorer ----
let lib = null;
const bist = (ext) => (lib ??= import(require('url').pathToFileURL(vscode.Uri.joinPath(ext, 'media', 'bist.mjs').fsPath).href));
/** Every .bist file of the workspace folder of [uri]: path from it → text (with the changes not saved yet) */
async function workspaceFiles(uri) {
  const ws = vscode.workspace.getWorkspaceFolder(uri);
  const list = ws ? await vscode.workspace.findFiles(new vscode.RelativePattern(ws, '**/*.bist'), '**/{node_modules,build,.*}/**', MAX_FILES) : [];
  const files = new Map();
  for (const u of list) { try { files.set(u.path.slice(ws.uri.path.length + 1), openDoc(u)?.getText() ?? decode(await vscode.workspace.fs.readFile(u))); } catch { /* deleted meanwhile */ } }
  return { ws, files };
}
let fixed = { uris: [], notes: [] };
/** The edit that goes with a rename: the imports, and the id that is the file name */
async function fixImports(renames, ext) {
  fixed = { uris: [], notes: [] };
  const edit = new vscode.WorkspaceEdit();
  try {
    const { ws, files } = await workspaceFiles(renames[0].oldUri);
    if (!ws || !files.size) return edit;
    const rel = (u) => (u.path.startsWith(ws.uri.path + '/') ? u.path.slice(ws.uri.path.length + 1) : null), moves = new Map();
    for (const { oldUri, newUri } of renames) {
      const a = rel(oldUri), b = rel(newUri);
      if (!a || !b) continue;
      // A folder: every file in it
      for (const p of files.keys()) if (p === a) { if (/\.bist$/i.test(b)) moves.set(p, b); } else if (p.startsWith(a + '/')) moves.set(p, b + p.slice(a.length));
    }
    if (!moves.size) return edit;
    const r = (await bist(ext)).moveBist(files, moves);
    if (r.error) return edit;
    const back = new Map([...moves].map(([a, b]) => [b, a]));
    for (const [p, text] of r.files) {
      // The edit is made before the rename: on the old path
      const uri = vscode.Uri.joinPath(ws.uri, back.get(p) ?? p), doc = await vscode.workspace.openTextDocument(uri);
      fixed.uris.push({ uri: vscode.Uri.joinPath(ws.uri, p), save: !doc.isDirty });
      edit.replace(uri, new vscode.Range(0, 0, doc.lineCount, 0), doc.eol === vscode.EndOfLine.CRLF ? text.replace(/\r?\n/g, '\r\n') : text);
    }
    fixed.notes = r.notes;
  } catch (e) { vscode.window.showWarningMessage(`BIST Editor: the imports were not corrected: ${e.message}`); }
  return edit;
}
/** Files that had no changes of their own are saved, so the folder is right on the disk at once */
async function saveFixed() {
  const { uris, notes } = fixed;
  fixed = { uris: [], notes: [] };
  if (!uris.length) return;
  for (const { uri, save } of uris) { const d = save && openDoc(uri); if (d?.isDirty) await d.save(); }
  vscode.window.showInformationMessage([`BIST: ${uris.length} file(s) corrected after the rename.`, ...notes].join(' '));
}
async function warnUsed(uris, ext) {
  try {
    const { ws, files } = await workspaceFiles(uris[0]);
    if (!ws) return;
    const gone = [...files.keys()].filter((p) => uris.some((u) => { const a = vscode.Uri.joinPath(ws.uri, p).path; return a === u.path || a.startsWith(u.path + '/'); }));
    const { bistImporters } = await bist(ext);
    const users = [...new Set(gone.flatMap((p) => bistImporters(files, p)))].filter((p) => !gone.includes(p));
    if (users.length) vscode.window.showWarningMessage(`BIST: ${gone.join(', ')} is still used by ${users.join(', ')}. They can't be read until their import is removed (Undo brings the file back).`);
  } catch { /* only a warning */ }
}

/** The folder the imports of [uri] can reach: the folder `bist` (or bist-…) it is in, else the highest one above it that still holds .bist files */
async function rootOf(uri) {
  const ws = vscode.workspace.getWorkspaceFolder(uri)?.uri.path;
  let dir = vscode.Uri.joinPath(uri, '..'), root = dir;
  for (let i = 0; i < 6; i++) {
    if (/^bist([-_].*)?$/.test(path.posix.basename(dir.path))) return dir;
    if (dir.path === ws) break;
    const up = vscode.Uri.joinPath(dir, '..');
    if (up.path === dir.path) break;
    let has = false;
    try { has = (await vscode.workspace.fs.readDirectory(up)).some(([n, t]) => n.endsWith('.bist') && t & vscode.FileType.File); } catch { break; }
    if (has) root = up; else if (!/\/bist([-_][^/]*)?\//.test(up.path + '/')) break;
    dir = up;
  }
  return root;
}
/** A file the editor reads and writes: a .bist, or the texts of a project (localizations/app_en.arb) */
const isOurs = (p) => p.endsWith('.bist') || /(^|\/)localizations\/[^/]+\.arb$/.test(p);
/** Every .bist file under [root], and the .arb files of its folders `localizations`: path from it → text (with the changes not saved yet) */
async function readFolder(root) {
  const out = {};
  let n = 0, dirs = 0;
  const go = async (dir, at) => {
    if (++dirs > MAX_DIRS) return;
    let list = [];
    try { list = await vscode.workspace.fs.readDirectory(dir); } catch { return; }
    for (const [name, type] of list.sort(([a], [b]) => a.localeCompare(b))) {
      if (n >= MAX_FILES) return;
      const uri = vscode.Uri.joinPath(dir, name);
      if (type & vscode.FileType.Directory) { if (!name.startsWith('.') && name !== 'node_modules' && name !== 'build') await go(uri, `${at}${name}/`); }
      else if (isOurs(at + name)) { n++; try { out[at + name] = openDoc(uri)?.getText() ?? decode(await vscode.workspace.fs.readFile(uri)); } catch { /* deleted meanwhile */ } }
    }
  };
  await go(root, '');
  return out;
}

/**
 * The .arb files of the app the folder [root] is in, for arb.<key>, with its l10n.yaml: path from [root] (`../` above it) → text.
 * [dir]: the folder of the project in it; [pattern]: its `texts:` ('' = the app is the nearest folder above with a l10n.yaml or pubspec.yaml)
 */
async function readApp(root, dir, pattern, ext) {
  const out = {}, fs = vscode.workspace.fs, rel = (uri) => path.posix.relative(root.path, uri.path), at = vscode.Uri.joinPath(root, dir);
  const arbs = async (d) => {
    let list = [];
    try { list = await fs.readDirectory(d); } catch { return; }
    for (const [name] of list) if (name.endsWith('.arb')) { const uri = vscode.Uri.joinPath(d, name); out[rel(uri)] = openDoc(uri)?.getText() ?? decode(await fs.readFile(uri)); }
  };
  if (pattern) { await arbs(vscode.Uri.joinPath(at, pattern, '..')); return out; }
  const { readL10nYaml } = await bist(ext);
  for (let d = at, i = 0; i < 12; d = vscode.Uri.joinPath(d, '..'), i++) {
    const names = await fs.readDirectory(d).then((l) => l.map(([n]) => n), () => []);
    if (names.includes('l10n.yaml') || names.includes('pubspec.yaml')) {
      const yaml = vscode.Uri.joinPath(d, 'l10n.yaml'), text = names.includes('l10n.yaml') ? decode(await fs.readFile(yaml)) : '';
      if (text) out[rel(yaml)] = text;
      await arbs(vscode.Uri.joinPath(d, readL10nYaml(text).dir));
      break;
    }
    if (d.path === '/') break;
  }
  return out;
}

/** Open editors: document → its panel, and where to go in a file that is being opened */
const panels = new Map(), goTo = new Map();

class BistEditorProvider {
  constructor(context) { this.context = context; }

  /** @param {vscode.TextDocument} document @param {vscode.WebviewPanel} panel */
  async resolveCustomTextEditor(document, panel) {
    const media = vscode.Uri.joinPath(this.context.extensionUri, 'media');
    // Scripts must be allowed before the HTML is set
    panel.webview.options = { enableScripts: true, localResourceRoots: [media] };
    const key = document.uri.toString(), fileName = path.basename(document.uri.path), isBist = fileName.endsWith('.bist');
    const root = isBist && document.uri.scheme !== 'git' && document.uri.scheme !== 'untitled' ? await rootOf(document.uri) : null;
    const relOf = (uri) => (root && uri.scheme === root.scheme && uri.path.startsWith(root.path + '/') && isOurs(uri.path.slice(root.path.length + 1)) ? uri.path.slice(root.path.length + 1) : null);
    /** A path the page names: only .bist files and the texts of a project, inside the folder */
    const inRoot = (rel) => { const uri = root && typeof rel === 'string' && vscode.Uri.joinPath(root, rel); return uri && relOf(uri) ? uri : null; };

    let applying = 0, queue = Promise.resolve();
    const touched = new Set(); // other files this page changed: saved together with this one
    const post = (m) => panel.webview.postMessage(m);
    const send = async () => {
      const files = root ? await readFolder(root) : null;
      const at = goTo.get(key); goTo.delete(key);
      post({ type: 'load', text: document.getText(), fileName, readOnly: document.uri.scheme === 'git', ...(files ? { file: relOf(document.uri), files, folder: path.posix.basename(root.path) } : {}), ...(at != null ? { at } : {}) });
    };
    const saveOthers = async () => { const list = [...touched]; touched.clear(); for (const k of list) { const d = openDoc(vscode.Uri.parse(k)); if (d?.isDirty) await d.save(); } };
    const handle = async (m) => {
      if (m.type === 'ready') await send();
      else if (m.type === 'app') post({ type: 'app', files: root ? await readApp(root, String(m.dir ?? ''), String(m.pattern ?? ''), this.context.extensionUri) : {} });
      else if (m.type === 'edit' && typeof m.text === 'string') {
        const edit = new vscode.WorkspaceEdit();
        let any = false;
        if (m.text !== document.getText()) { any = true; edit.replace(document.uri, new vscode.Range(0, 0, document.lineCount, 0), m.text); }
        for (const [rel, text] of Object.entries(m.files ?? {})) {
          const uri = inRoot(rel);
          if (!uri || typeof text !== 'string') continue;
          let doc = null;
          try { doc = await vscode.workspace.openTextDocument(uri); } catch { /* a new file */ }
          if (!doc) edit.createFile(uri, { ignoreIfExists: true, contents: Buffer.from(text, 'utf8') });
          else if (doc.getText() !== text) edit.replace(uri, new vscode.Range(0, 0, doc.lineCount, 0), text);
          else continue;
          any = true; touched.add(uri.toString());
        }
        if (!any) return;
        applying++;
        try { if (!(await vscode.workspace.applyEdit(edit))) vscode.window.showErrorMessage('BIST Editor: VS Code refused the change'); } finally { applying--; }
      } else if (m.type === 'save') { await document.save(); await saveOthers(); }
      else if (m.type === 'openFile') {
        const uri = inRoot(m.file);
        if (!uri) return;
        const k = uri.toString(), open = panels.get(k);
        if (m.at != null && !open) goTo.set(k, m.at);
        // The texts of the app are JSON: VS Code's own editor
        if (uri.path.endsWith('.arb')) { await vscode.commands.executeCommand('vscode.open', uri); return; }
        await vscode.commands.executeCommand('vscode.openWith', uri, 'flutterBist.editor');
        if (m.at != null && open) open.webview.postMessage({ type: 'goto', at: m.at });
      } else if (m.type === 'reveal') { await vscode.commands.executeCommand('revealInExplorer', document.uri);
      } else if (m.type === 'saveJson' && typeof m.text === 'string') {
        const dir = vscode.Uri.joinPath(document.uri, '..');
        const uri = await vscode.window.showSaveDialog({ defaultUri: vscode.Uri.joinPath(dir, m.fileName || 'script.json'), filters: /\.bist$/.test(m.fileName) ? { 'BIST script': ['bist'] } : { 'BIST script (JSON for the app)': ['json'] } });
        if (!uri) return;
        await vscode.workspace.fs.writeFile(uri, Buffer.from(m.text, 'utf8'));
        vscode.window.showInformationMessage(`Saved ${path.basename(uri.path)}${uri.path.endsWith('.json') ? ' for the app' : ''}`);
      }
    };
    const subs = [
      vscode.workspace.onDidChangeTextDocument((e) => {
        if (!e.contentChanges.length) return;
        if (e.document.uri.toString() === key) { if (!applying) send(); return; }
        const rel = relOf(e.document.uri);
        if (rel) post({ type: 'files', files: { [rel]: e.document.getText() } });
      }),
      vscode.workspace.onDidSaveTextDocument((d) => { if (d.uri.toString() === key) saveOthers(); }),
      // One message at a time: a save waits for the edit before it
      panel.webview.onDidReceiveMessage((m) => { queue = queue.then(() => handle(m)).catch((e) => vscode.window.showErrorMessage(`BIST Editor: ${e.message}`)); }),
    ];
    if (root) {
      // Files changed on the disk (Git, another program), new and deleted ones
      const watcher = vscode.workspace.createFileSystemWatcher(new vscode.RelativePattern(root, '**/*.{bist,arb}'));
      const changed = async (uri) => {
        const rel = relOf(uri);
        if (!rel || openDoc(uri)?.isDirty || rel.split('/').slice(0, -1).some((d) => d.startsWith('.') || d === 'node_modules' || d === 'build')) return;
        try { post({ type: 'files', files: { [rel]: decode(await vscode.workspace.fs.readFile(uri)) } }); } catch { /* deleted meanwhile */ }
      };
      subs.push(watcher, watcher.onDidChange(changed), watcher.onDidCreate(changed), watcher.onDidDelete((uri) => { const rel = relOf(uri); if (rel) post({ type: 'files', files: { [rel]: null } }); }));
    }
    panels.set(key, panel);
    panel.onDidDispose(() => { if (panels.get(key) === panel) panels.delete(key); subs.forEach((s) => s.dispose()); });
    panel.webview.html = await this.html(panel.webview, media);
  }

  /** The page with a Content Security Policy: only scripts of this page (nonce), nothing from the network */
  async html(webview, media) {
    const bytes = await vscode.workspace.fs.readFile(vscode.Uri.joinPath(media, 'bist-editor.html'));
    const nonce = crypto.randomBytes(16).toString('base64');
    const csp = `default-src 'none'; img-src ${webview.cspSource} data: blob:; font-src ${webview.cspSource}; style-src ${webview.cspSource} 'unsafe-inline'; script-src 'nonce-${nonce}';`;
    return Buffer.from(bytes).toString('utf8').replace(/\{\{csp\}\}/g, csp).replace(/\{\{nonce\}\}/g, nonce);
  }
}

function deactivate() {}
module.exports = { activate, deactivate };
