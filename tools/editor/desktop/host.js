// BIST Editor desktop app: the bridge between the page (editor.html, host mode like in VS Code) and the app (Tauri).
// The page posts ready / edit / save / saveJson; the app answers with load. One window = one file (?file=<path>) and the
// other .bist files of its folder (&root=<folder> when the user chose it), which the script can import: the page shows them in
// the same window and saves them too. Files it renamed, moved or deleted ("removed") leave the disk with the next save.
(() => {
  const T = window.__TAURI__;
  if (!T) return;
  const invoke = T.core.invoke;
  const win = T.webviewWindow.getCurrentWebviewWindow();
  let path = new URLSearchParams(location.search).get('file') || null;
  let chosen = new URLSearchParams(location.search).get('root') || null;
  let saved = null, current = null, lastSave = 0, saveAs = false;
  let root = null, file = null;          // the folder of the script, and the open file in it (a/b.bist)
  let disk = {}, others = {};            // files of the folder: text on the disk; texts the page changed
  let removed = [];                      // [{ file, moved }]: to take off the disk
  const NEW = "script('New script', id: 'new_script', units: [\n  test('First test', id: 'new_script.first', steps: [\n  ]),\n]);\n";
  const base = (p) => (p ? p.split(/[\\/]/).pop() : 'Untitled.bist');
  const toPage = (m) => window.postMessage(m, '*');
  const tellApp = () => invoke('set_doc', { path, dirty: current !== saved || Object.keys(others).length > 0 || removed.length > 0 }).catch(() => {});
  const full = (rel) => root + (root.includes('\\') ? '\\' + rel.replace(/\//g, '\\') : '/' + rel);
  const fail = (what, e) => invoke('show_error', { message: `${what}: ${e}` }).catch(() => {});

  async function load(p, folder = null) {
    let text;
    try { text = p ? await invoke('read_text', { path: p }) : NEW; } catch (e) { fail(`Couldn't open ${base(p)}`, e); text = NEW; p = null; }
    path = p; saved = current = text;
    root = file = null; disk = {}; others = {}; removed = []; chosen = folder;
    if (p && /\.(bist|arb)$/i.test(p)) {
      try { const f = await invoke('read_folder', { path: p, root: chosen }); root = f.root; file = f.file; disk = f.files; } catch { /* only this file */ }
    }
    toPage({ type: 'load', text, fileName: base(p), readOnly: false, tabs: false, ...(root ? { file, files: disk, folder: base(root) } : {}) });
    tellApp();
  }
  /** The file changed on the disk since it was read: ask before writing over it */
  async function mayWrite(p, was) {
    if (was == null) return !(await invoke('file_exists', { path: p })) || window.bistEditor.ui.confirm(`${base(p)} already exists on the disk. Write over it?`, { ok: 'Write over it', danger: true });
    let now; try { now = await invoke('read_text', { path: p }); } catch { return true; }
    return now === was || window.bistEditor.ui.confirm(`${base(p)} was changed by another program since it was opened. Write over it?`, { ok: 'Write over it', danger: true });
  }
  /** Takes the files renamed, moved or deleted in the page off the disk. [same]: those that differ from a new name by upper / lower case only (one file on most disks: the old name goes first) */
  async function takeOff(same) {
    const now = new Set([file, ...Object.keys(disk), ...Object.keys(others)].filter((r) => !removed.some((x) => x.file === r)).map((r) => r.toLowerCase()));
    for (const x of [...removed]) {
      if (now.has(x.file.toLowerCase()) !== same) continue;
      await invoke('delete_file', { path: full(x.file), root, trash: !x.moved });
      delete disk[x.file]; removed = removed.filter((y) => y !== x);
    }
  }
  async function writeTo(p) {
    // A copy under another name while files are being moved: only the copy is written
    if (p !== path && removed.length) { await invoke('write_text', { path: p, text: current }); return; }
    if (root) await takeOff(true);
    if (p === path && !(await mayWrite(p, saved))) return;
    for (const [rel, text] of Object.entries(others)) {
      if (!(await mayWrite(full(rel), disk[rel]))) return;
      await invoke('write_text', { path: full(rel), text });
      disk[rel] = text; delete others[rel];
    }
    await invoke('write_text', { path: p, text: current });
    const same = p === path;
    if (root && same) await takeOff(false);
    path = p; saved = current;
    if (root && same) { disk[file] = current; toPage({ type: 'saved' }); tellApp(); } else await load(p);
  }
  async function pickAndWrite() {
    const p = await invoke('pick_save', { name: base(path), near: path, ext: 'bist' });
    if (p) await writeTo(p);
  }
  /** Back in this window: files another program (or window) changed are read again, unless they have changes here */
  async function refresh() {
    if (!root || !path) return;
    let f; try { f = await invoke('read_folder', { path, root }); } catch { return; }
    const changes = {};
    for (const [rel, t] of Object.entries(f.files)) if (rel !== file && !(rel in others) && disk[rel] !== t) { changes[rel] = t; disk[rel] = t; }
    for (const rel of Object.keys(disk)) if (rel !== file && !(rel in others) && !(rel in f.files)) { changes[rel] = null; delete disk[rel]; }
    if (Object.keys(changes).length) toPage({ type: 'files', files: changes });
    const mine = f.files[file];
    if (mine != null && mine !== saved && current === saved && !Object.keys(others).length && !removed.length) await load(path, chosen);
  }
  win.onFocusChanged(({ payload }) => { if (payload) refresh(); });
  async function handle(m) {
    if (m.type === 'ready') await load(path, chosen);
    // The texts of the app the folder is in (arb.<key>)
    else if (m.type === 'app') { let files = {}; if (root) try { files = await invoke('read_app', { root, dir: m.dir ?? '', pattern: m.pattern ?? '' }); } catch { /* none */ } toPage({ type: 'app', files }); }
    else if (m.type === 'edit') {
      // The page shows another file of the folder now: it is the window's file
      if (root && m.file && m.file !== file) {
        file = m.file; path = full(file); saved = disk[file] ?? null;
      }
      current = m.text; others = { ...(m.files ?? {}) };
      delete others[file];
      removed = m.removed ?? [];
      tellApp();
    }
    else if (m.type === 'save') {
      // Cmd/Ctrl+S reaches both the page and the menu: one save
      if (Date.now() - lastSave < 600) return;
      lastSave = Date.now();
      const as = m.as || saveAs; saveAs = false;
      if (path && !as) await writeTo(path); else await pickAndWrite();
    } else if (m.type === 'saveJson') {
      const p = await invoke('pick_save', { name: m.fileName, near: path, ext: /\.bist$/i.test(m.fileName) ? 'bist' : 'json' });
      if (p) await invoke('write_text', { path: p, text: m.text });
    }
  }
  // The page asks for the host the way a VS Code webview does
  window.acquireVsCodeApi = () => ({ postMessage: (m) => { handle(m).catch((e) => fail("Couldn't save", e)); }, getState: () => null, setState: () => {} });

  // Menu commands of the app (File → Save, Save As…, Export JSON…) and a file to open in this window
  win.listen('menu', ({ payload }) => {
    const ed = window.bistEditor;
    if (!ed) return;
    if (payload === 'save') ed.save(false);
    else if (payload === 'save_as') { saveAs = true; lastSave = 0; ed.save(true); }
    else if (payload === 'export_json') ed.saveJson();
  });
  win.listen('open-path', ({ payload }) => load(payload.path, payload.root));

  // Links to the web open in the browser: the window itself has nowhere to show them
  document.addEventListener('click', (e) => {
    const a = e.target.closest?.('a[href^="https://"]');
    if (!a) return;
    e.preventDefault();
    invoke('open_url', { url: a.href }).catch((err) => fail("Couldn't open the link", err));
  });

  // Light / dark as the system: the page follows the vscode-light / vscode-dark class of <body> in host mode
  const mq = matchMedia('(prefers-color-scheme: dark)');
  const theme = () => { if (!document.body) return; document.body.classList.toggle('vscode-dark', mq.matches); document.body.classList.toggle('vscode-light', !mq.matches); };
  mq.addEventListener('change', theme);
  addEventListener('DOMContentLoaded', theme);
})();
