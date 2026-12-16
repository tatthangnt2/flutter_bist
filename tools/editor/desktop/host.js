// BIST Editor desktop app: the bridge between the page (editor.html, host mode like in VS Code) and the app (Tauri).
// The page posts ready / edit / save / saveJson; the app answers with load. One window = one file (?file=<path>).
(() => {
  const T = window.__TAURI__;
  if (!T) return;
  const invoke = T.core.invoke;
  const win = T.webviewWindow.getCurrentWebviewWindow();
  let path = new URLSearchParams(location.search).get('file') || null;
  let saved = null, current = null, lastSave = 0, saveAs = false;
  const NEW = "main() => script('New script', id: 'new_script', units: [\n  test('First test', id: 'new_script.first', steps: [\n  ]),\n]);\n";
  const base = (p) => (p ? p.split(/[\\/]/).pop() : 'Untitled.bist');
  const toPage = (m) => window.postMessage(m, '*');
  const tellApp = () => invoke('set_doc', { path, dirty: current !== saved }).catch(() => {});
  const fail = (what, e) => invoke('show_error', { message: `${what}: ${e}` }).catch(() => {});

  async function load(p) {
    let text;
    try { text = p ? await invoke('read_text', { path: p }) : NEW; } catch (e) { fail(`Couldn't open ${base(p)}`, e); text = NEW; p = null; }
    path = p; saved = current = text;
    toPage({ type: 'load', text, fileName: base(p), readOnly: false });
    tellApp();
  }
  async function writeTo(p) {
    await invoke('write_text', { path: p, text: current });
    path = p; saved = current;
    tellApp();
  }
  async function pickAndWrite() {
    const p = await invoke('pick_save', { name: base(path), near: path, ext: 'bist' });
    if (p) await writeTo(p);
  }
  async function handle(m) {
    if (m.type === 'ready') await load(path);
    else if (m.type === 'edit') { current = m.text; tellApp(); }
    else if (m.type === 'save') {
      // Cmd/Ctrl+S reaches both the page and the menu: one save
      if (Date.now() - lastSave < 600) return;
      lastSave = Date.now();
      const as = m.as || saveAs; saveAs = false;
      if (path && !as) await writeTo(path); else await pickAndWrite();
    } else if (m.type === 'saveJson') {
      const p = await invoke('pick_save', { name: m.fileName, near: path, ext: 'json' });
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
  win.listen('open-path', ({ payload }) => load(payload));

  // Light / dark as the system: the page follows the vscode-light / vscode-dark class of <body> in host mode
  const mq = matchMedia('(prefers-color-scheme: dark)');
  const theme = () => { if (!document.body) return; document.body.classList.toggle('vscode-dark', mq.matches); document.body.classList.toggle('vscode-light', !mq.matches); };
  mq.addEventListener('change', theme);
  addEventListener('DOMContentLoaded', theme);
})();
