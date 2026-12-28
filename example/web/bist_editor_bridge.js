// Lets BIST drive BIST Editor (an HTML page) from a Flutter page: lib/bist_editor.dart.
// The editor runs in an iframe. `snapshot()` lists what a user can see and reach in it (buttons, inputs, rows, texts, with their
// place on the page); `act()` clicks or types there with real DOM events. Files are kept in memory: nothing is read from or
// written to the computer.
(() => {
  // ── The disk the file dialogs of the editor show ──
  const FILES = {
    'app/api/.gitkeep': '',
    'app/components/common.bist': `// Steps other scripts use
signIn(user) => [
  input(user, id: 'user'),
  tap('Sign in'),
];
`,
    'app/data.bist': 'data();\n',
    'app/project.bist': `// The whole app
script('Shop', id: 'shop', locale: 'en');
`,
    'app/screens/login/login.bist': `import '../../components/common.bist';

suite('Login', id: 'login', units: [
  test('Right password', id: 'login.ok', steps: [signIn('alice'), expect('Orders')]),
  test('Wrong password', id: 'login.bad', steps: [signIn('bob'), expect('Wrong password')]),
]);
`,
    'app/screens/orders.bist': `import '../components/common.bist';

sequence('Orders', id: 'orders', units: [
  test('Open orders', id: 'orders.open', steps: [signIn('alice'), tap('Orders')]),
  test('Add an order', id: 'orders.add', steps: [
    tap(icon: 'add'), // the round button
    expect('Order 3'),
  ]),
]);
`,
    'app/setting.bist': 'setting();\n',
    'app/workflows/sign_out.bist': `test('Sign out', id: 'out', steps: [tap('Sign out')]);
`,
    'one.bist': `// One file
script('One', id: 'one', locale: 'en', units: [
  suite('Login', id: 'login', units: [
    test('First', id: 'one.1', steps: [
      tap('Save'), // keep me
      expect('Saved'),
    ]),
    test('Second', id: 'one.2', steps: [tap('Cancel')]),
  ]),
  test('Third', id: 'one.3', steps: [tap('Close')]),
]);
`,
    'windows.bist': "script('Win', id: 'windows', locale: 'en', units: [\r\n  test('A', id: 'w.1', steps: [tap('A')]),\r\n]);\r\n",
    'broken.bist': "script('Broken', id: 'broken', locale: 'en', units: [\n  test('A', id: 'b.1', steps: [tapp('A')]),\n]);\n",
    'functions.bist': "open() => [nav('/')];\n",
    'old.json': '{"schema":5,"type":"script","id":"old","name":"Old","locale":"en","units":[{"type":"case","id":"old.1","name":"Old test","steps":[{"cmd":"tap","label":"Go"}]}]}',
    'piece.bist': "script('Piece', id: 'piece', locale: 'en', units: [\n  test('Imported', id: 'one.1', steps: [tap('Imported button')]),\n]);\n",
  };
  // Names a careless page would run as HTML, Vietnamese letters, an emoji made of several characters
  FILES['names.bist'] = `script('Đặt hàng & <b>thử</b>', id: 'names', locale: 'vi', units: [
  suite('Giỏ hàng 👨‍👩‍👧‍👦', id: 'cart', units: [
    test('<img src=x onerror="hacked=1">', id: 'n.1', steps: [tap('Thêm vào giỏ')]),
  ]),
  test("' OR 1=1 --", id: 'n.2', steps: [tap('Xoá')]),
]);
`;
  FILES['empty.bist'] = '';
  FILES['cut.json'] = '{"schema":5,"type":"script","id":"cut","na';
  FILES['list.json'] = '[1, 2, 3]';
  FILES['next.json'] = '{"bist":"2.0","type":"script","id":"next","name":"Next","units":[]}';
  // Put on the disk when a test picks it: the panel at the right shows every file
  const LARGE = {
    'big.bist': () => `script('Big', id: 'big', locale: 'en', units: [\n${Array.from({ length: 20 }, (_, g) => `  suite('Suite ${g + 1}', id: 'g${g + 1}', units: [\n${Array.from({ length: 50 }, (_, t) => `    test('Test ${g * 50 + t + 1}', id: 'b.${g * 50 + t + 1}', steps: [tap('Button ${g * 50 + t + 1}')]),\n`).join('')}  ]),\n`).join('')}]);\n`,
  };
  // An app with its texts, and the scripts in it. Put on the disk when a test picks it
  const APP = {
    'store/l10n.yaml': 'arb-dir: lib/l10n\ntemplate-arb-file: app_en.arb\n',
    'store/lib/l10n/app_en.arb': '{"@@locale":"en","close":"Close","cart":"Your cart","added":"Added {name}","@added":{"placeholders":{"name":{"type":"String"}}},"help":"Help"}',
    'store/lib/l10n/app_vi.arb': '{"@@locale":"vi","close":"Đóng","cart":"Giỏ hàng","added":"Đã thêm {name}"}',
    'store/bist/api/.gitkeep': '',
    'store/bist/components/.gitkeep': '',
    'store/bist/data.bist': 'data();\n',
    'store/bist/project.bist': "script('Store', id: 'store', locale: 'vi', locales: ['vi', 'en'], sizes: ['phone', 'desktop']);\n",
    'store/bist/screens/cart.bist': "test('Cart', id: 'cart', steps: [tap(arb.cart), expect(arb.added(name: 'Tea')), tap(arb.help)]);\n",
    'store/bist/setting.bist': 'setting();\n',
    'store/bist/workflows/.gitkeep': '',
  };
  // A folder of scripts without a project. Put on the disk when a test picks it
  const LOOSE = {
    'loose/common.bist': "signIn(user) => [input(user, id: 'user'), tap('Sign in')];\n",
    'loose/auth/login.bist': `import '../common.bist';

script('Login', id: 'login', locale: 'en', units: [
  test('Right password', id: 'login.ok', steps: [signIn('alice'), expect('Orders')]),
  test('Wrong password', id: 'login.bad', steps: [signIn('bob'), expect('Wrong password')]),
]);
`,
  };
  let disk = new Map(), queue = [], clip = '', locked = new Set(), dialogs = 0;

  const err = (name) => new DOMException(name, name);
  const fileHandle = (path) => ({
    kind: 'file',
    name: path.split('/').pop(),
    getFile: async () => { if (!disk.has(path)) throw err('NotFoundError'); return new File([disk.get(path)], path.split('/').pop()); },
    createWritable: async () => { if (locked.has(path)) throw err('NoModificationAllowedError'); let t = ''; return { write: async (x) => { t += x; }, close: async () => { disk.set(path, t); } }; },
    requestPermission: async () => 'granted',
    queryPermission: async () => 'granted',
  });
  const dirHandle = (dir) => {
    const under = () => [...disk.keys()].filter((p) => p.startsWith(dir + '/')).map((p) => p.slice(dir.length + 1));
    return {
      kind: 'directory',
      name: dir.split('/').pop(),
      async *entries() {
        for (const n of new Set(under().map((p) => p.split('/')[0]))) yield [n, disk.has(`${dir}/${n}`) ? fileHandle(`${dir}/${n}`) : dirHandle(`${dir}/${n}`)];
      },
      getFileHandle: async (n, o) => { if (!disk.has(`${dir}/${n}`)) { if (!o?.create) throw err('NotFoundError'); disk.set(`${dir}/${n}`, ''); } return fileHandle(`${dir}/${n}`); },
      getDirectoryHandle: async (n, o) => { if (!o?.create && !under().some((p) => p.startsWith(n + '/'))) throw err('NotFoundError'); return dirHandle(`${dir}/${n}`); },
      removeEntry: async (n) => {
        if (disk.delete(`${dir}/${n}`)) return;
        throw err(under().some((p) => p.startsWith(n + '/')) ? 'InvalidModificationError' : 'NotFoundError');
      },
    };
  };
  /** The file the next dialog picks (`pickFile` step); '' = the user pressed Cancel */
  const picked = (otherwise) => { dialogs++; const f = queue.length ? queue.shift() : otherwise; if (!f) throw err('AbortError'); return f; };

  // ── The page ──
  let frame = null, box = null, focused = null; // focused: the last element of the editor that had the focus
  const win = () => frame?.contentWindow, doc = () => frame?.contentDocument, editor = () => win()?.bistEditor;

  function install(w) {
    w.showDirectoryPicker = async () => dirHandle(picked('app'));
    w.showOpenFilePicker = async () => [fileHandle(picked('one.bist'))];
    w.showSaveFilePicker = async (o) => fileHandle(picked(`saved/${o.suggestedName}`));
    // <input type="file">: the next file of the queue, or nothing
    const click = w.HTMLInputElement.prototype.click;
    w.HTMLInputElement.prototype.click = function () {
      if (this.type !== 'file') return click.call(this);
      const p = queue.shift();
      if (!p) return;
      const t = new w.DataTransfer(); t.items.add(new w.File([disk.get(p)], p.split('/').pop()));
      this.files = t.files; this.dispatchEvent(new w.Event('change'));
    };
    Object.defineProperty(w.navigator, 'clipboard', { value: { writeText: async (t) => { clip = t; }, readText: async () => clip } });
  }
  /** The page around the editor, as VS Code or a web site with projects of its own: opens the folder `app`, keeps what the editor sends */
  let sent = [];
  const tell = (data) => win().dispatchEvent(new (win().MessageEvent)('message', { data }));
  function embed(w) {
    w.acquireVsCodeApi = () => ({ getState: () => null, setState: () => {}, postMessage: (m) => {
      if (m.type === 'ready') setTimeout(() => {
        const files = Object.fromEntries([...disk].filter(([p]) => p.startsWith('app/') && p.endsWith('.bist')).map(([p, t]) => [p.slice(4), t]));
        tell({ type: 'load', tabs: false, folder: 'app', file: 'project.bist', fileName: 'project.bist', files, text: files['project.bist'] });
      });
      if (/^(run|import|export)$/.test(m.type)) sent.push(Object.entries(m).filter(([k]) => k !== 'type').reduce((s, [k, v]) => `${s} ${k}=${v}`, m.type));
    } });
  }
  /** Opens the editor as on a first visit; [again]: the page is loaded again, the files and the settings stay */
  async function reset(again = false, inPage = false) {
    queue = []; dialogs = 0; sent = [];
    if (!again) {
      disk = new Map(Object.entries(FILES)); clip = ''; locked = new Set();
      for (const k of Object.keys(localStorage)) if (k.startsWith('bist-')) localStorage.removeItem(k);
    }
    frame?.remove();
    frame = document.createElement('iframe');
    if (inPage) frame.srcdoc = (await (await fetch('editor.html')).text()).replace('<head>', () => '<head><script>parent.bistBridge.embed(window)</scr' + 'ipt>');
    else frame.src = 'editor.html';
    frame.style.cssText = 'border:0;width:100%;height:100%';
    const ready = new Promise((ok) => { frame.onload = ok; });
    box.append(frame); await ready;
    for (let i = 0; i < 100 && !editor(); i++) await new Promise((r) => setTimeout(r, 50));
    if (!editor()) throw new Error('The editor did not start: is web/editor.html there (npm run example)? Is there internet?');
    install(win());
    focused = null; doc().addEventListener('focusin', (e) => { focused = e.target; });
    // Buttons shown under the mouse only: a script has no mouse
    const css = doc().createElement('style'); css.textContent = '#sList .ibtn, body:not(.phone) #tree .run { display: inline-flex !important; }'; doc().head.append(css);
  }

  // ── What is on screen ──
  const BUTTONS = 'button, a[id], #tree li, #sList li, #anaList li, .CodeMirror-hint, .tw.open, #tree .tw';
  const INPUTS = 'input[type=text], input[type=password], #aiInput, select';
  const TEXTS = ['projName', 'nodeName', 'sCount', 'anaSum', 'findCount', 'sig', 'saveErr', 'phErr', 'phPath', 'noNode', 'sideEmpty', 'askMsg', 'jsonText', 'jsonSize', 'hintDoc', 'tip', 'toast', 'sCount', 'aiSrcTitle'];
  const squash = (s) => (s ?? '').replace(/\s+/g, ' ').trim();

  /** Every element with its name for scripts; the same list for [snapshot] and [act] */
  function scan() {
    const d = doc(), out = [];
    if (!d?.body || !editor()) return out;
    const top = [...d.querySelectorAll('dialog[open]')].pop() ?? d.body;
    const seen = new Map();
    const add = (el, id, kind, o = {}) => {
      const r = el.getBoundingClientRect(), x = r.left + r.width / 2, y = r.top + r.height / 2;
      if (r.width < 2 || r.height < 2) return;
      // Covered or scrolled away: a user can't reach it. A text (toast) lets clicks through
      const hit = d.elementFromPoint(x, y);
      if (kind !== 'text' && !(hit && (el === hit || el.contains(hit) || hit.contains(el)))) return;
      const n = seen.get(id) ?? 0; seen.set(id, n + 1);
      out.push({ el, id: n ? `${id}~${n + 1}` : id, kind, x: r.left, y: r.top, w: r.width, h: r.height, enabled: !el.disabled, selected: el.classList.contains('on'), texts: [], ...o });
    };
    for (const el of top.querySelectorAll(BUTTONS)) {
      const li = el.closest('li'), name = li && (li.querySelector('.nm')?.textContent ?? '');
      const full = squash(el.textContent), texts = [...new Set([full, el.title].filter(Boolean))];
      if (el.matches('#tree li, #sList li.sh')) add(el, `row:${name}`, 'button', { texts: [...new Set([name, ...texts])] });
      else if (el.matches('#sList li.sr')) add(el, `hit:${el.hit.file.split('/').pop()}:${el.hit.line}`, 'button', { texts });
      else if (el.matches('#anaList li')) add(el, `problem:${[...li.parentNode.children].indexOf(li) + 1}`, 'button', { texts: [...new Set([squash(li.lastElementChild.textContent), ...texts])] });
      else if (el.matches('.CodeMirror-hint')) add(el, `hint:${el.children[1]?.textContent}`, 'button', { texts: [el.children[1]?.textContent, ...texts], selected: el.classList.contains('CodeMirror-hint-active') });
      else if (el.matches('.tw')) { if (el.firstChild && el.closest('#tree')) add(el, `fold:${name}`, 'button', { texts: [], selected: el.classList.contains('open') }); }
      else if (li && li.classList.contains('sr')) add(el, `${el.title === 'Replace' || el.title.startsWith('Delete') ? 'replace' : 'drop'}:${li.hit.file.split('/').pop()}:${li.hit.line}`, 'button', { texts });
      else if (li && li.classList.contains('sh')) add(el, `${el.title.startsWith('Replace') ? 'replace' : 'drop'}:${name}`, 'button', { texts });
      else if (li && el.matches('.run')) add(el, `run:${name}`, 'button', { texts });
      else if (li && el.matches('.more')) add(el, `more:${name}`, 'button', { texts });
      else if (el.closest('#menu')) add(el, `menu:${el.children[1].textContent}`, 'button', { texts: [el.children[1].textContent], selected: el.getAttribute('aria-checked') === 'true' });
      else add(el, el.id || `button:${full || el.title}`, 'button', { texts });
    }
    for (const el of top.querySelectorAll(INPUTS)) add(el, el.id, 'input', { value: el.value, hint: el.placeholder ?? '', obscured: el.type === 'password', focused: d.activeElement === el });
    const cm = d.querySelector('.CodeMirror');
    if (cm && top === d.body && cm.CodeMirror.getOption('readOnly') !== 'nocursor') {
      add(cm, 'code', 'code', { value: cm.CodeMirror.getValue(), enabled: !cm.CodeMirror.getOption('readOnly'), focused: cm.CodeMirror.hasFocus() || d.activeElement === cm.CodeMirror.getInputField() });
    }
    for (const id of TEXTS) {
      const el = top.querySelector('#' + id);
      if (el && el.textContent && !(id === 'toast' && !el.classList.contains('on'))) add(el, id, /^(hintDoc|tip)$/.test(id) ? 'doc' : 'text', { texts: [squash(el.textContent)] });
    }
    // Later = on top: the code is under everything, an open menu or the suggestions are over everything, a button in a field is over the field
    const rank = (i) => (i.id === 'code' ? 0 : i.kind === 'doc' || /^(menu|hint):/.test(i.id) ? 3 : i.el.matches('.trail button') ? 2 : 1);
    return out.sort((a, b) => rank(a) - rank(b));
  }
  /** What a screen reader would call it; '' = only "button" or "edit text" */
  const nameOf = (el) => (el.matches('.tw') ? el.closest('li').getAttribute('aria-expanded') /* the row says it */ : squash(el.getAttribute('aria-label') || [...(el.labels ?? [])].map((l) => l.textContent).join(' ') || el.ownerDocument.getElementById(el.getAttribute('aria-labelledby'))?.textContent || (el.matches('input, select, textarea') ? '' : el.textContent) || el.title));
  /** Text selected in an open help box */
  const docText = () => { const s = doc()?.getSelection(), n = s?.anchorNode; return (n?.nodeType === 1 ? n : n?.parentElement)?.closest('#tip, #hintDoc') ? squash(String(s)) : ''; };
  const focusOf = (el) => (!el || el.tagName === 'BODY' ? '' : el.closest('.CodeMirror') ? 'code' : el.id || el.tagName.toLowerCase());
  function snapshot() {
    const items = scan(), d = doc(), cm = d?.querySelector('.CodeMirror')?.CodeMirror, c = cm?.getCursor();
    return JSON.stringify({
      items: items.map(({ el, ...o }) => o),
      state: {
        texts: [...(d?.querySelectorAll('.CodeMirror .arb-says') ?? [])].map((x) => x.textContent + (x.classList.contains('miss') ? '!' : '')).join(' | ') || 'none',
        sent: sent.join(' | ') || 'none', page: d?.body?.classList.contains('phone') ? d.body.dataset.page : 'wide',
        title: d?.title ?? '', theme: d?.documentElement?.dataset.theme ?? 'system', selection: cm?.getSelection() || docText(), link: [...(d?.querySelectorAll('#tip a, #hintDoc a') ?? [])].find((a) => a.offsetWidth)?.href ?? '', cursor: c ? `${c.line + 1}:${c.ch + 1}` : '',
        marks: String(d?.querySelectorAll('.cm-err-mark').length ?? 0), folded: String(cm?.getAllMarks().filter((m) => m.__isFold).length ?? 0), clipboard: clip,
        focus: focusOf(d?.activeElement), dialogs: String(dialogs), hacked: String(win()?.hacked ?? 'no'),
        unnamed: items.filter((i) => i.kind !== 'text' && i.kind !== 'code' && !nameOf(i.el)).map((i) => i.id).join(' ') || 'none',
      },
      // ␍ shows a Windows line ending
      disk: Object.fromEntries([...disk].sort().map(([p, t]) => [p, t.replace(/\r/g, '␍')])),
    });
  }

  // ── Acting like a user ──
  const isMac = /Mac/.test(navigator.platform);
  let last = { id: '', at: 0 };
  function act(id, kind, value) {
    const it = scan().find((x) => x.id === id), d = doc(), w = win();
    if (!it) return;
    const { el } = it;
    if (kind === 'set') {
      if (id === 'code') { const cm = el.CodeMirror; cm.focus(); cm.setValue(value); return; }
      el.focus(); el.value = value;
      el.dispatchEvent(new w.Event(el.tagName === 'SELECT' ? 'change' : 'input', { bubbles: true }));
      return;
    }
    const at = { bubbles: true, cancelable: true, view: w, clientX: it.x + it.w / 2, clientY: it.y + it.h / 2 };
    // The innermost element at that point gets the event, as with a mouse
    const hit = el.contains(d.elementFromPoint(at.clientX, at.clientY)) ? d.elementFromPoint(at.clientX, at.clientY) : el;
    const send = (type, o = {}) => hit.dispatchEvent(new w.MouseEvent(type, { ...at, ...o }));
    if (kind === 'menu') { send('mousedown', { button: 2 }); send('contextmenu', { button: 2 }); return; }
    if (id === 'code') { el.CodeMirror.focus(); return; }
    send('mousedown');
    const f = el.closest('button, input, select, textarea, [tabindex]'); (f ?? d.body).focus?.();
    send('mouseup'); send('click');
    if (last.id === id && Date.now() - last.at < 300) send('dblclick');
    last = { id, at: Date.now() };
  }
  /** `Ctrl+Shift+F` (⌘ on a Mac), `F2`, `Enter`… where the focus is */
  function key(combo) {
    const d = doc(), w = win(), parts = combo.split('+'), k = parts.pop(), ctrl = parts.includes('Ctrl');
    const codes = { Enter: 13, Esc: 27, Delete: 46, Up: 38, Down: 40, Left: 37, Right: 39, Space: 32, Tab: 9, '/': 191 };
    const names = { Esc: 'Escape', Up: 'ArrowUp', Down: 'ArrowDown', Left: 'ArrowLeft', Right: 'ArrowRight', Space: ' ' };
    const keyCode = codes[k] ?? (/^F\d+$/.test(k) ? 111 + +k.slice(1) : k.charCodeAt(0));
    const o = { key: names[k] ?? (k.length === 1 && !parts.includes('Shift') ? k.toLowerCase() : k), keyCode, which: keyCode, ctrlKey: ctrl && !isMac, metaKey: ctrl && isMac, shiftKey: parts.includes('Shift'), altKey: parts.includes('Alt'), bubbles: true, cancelable: true };
    const at = d.activeElement && d.activeElement !== d.body ? d.activeElement : focused?.isConnected ? focused : d.body;
    const go = at.dispatchEvent(new w.KeyboardEvent('keydown', o));
    at.dispatchEvent(new w.KeyboardEvent('keyup', o));
    // What the browser itself does with a key no one handled
    if (go && k === 'Esc') { const dlg = d.querySelector('dialog[open]'); if (dlg) dlg.close(); }
    if (go && k === 'Enter' && at.tagName === 'BUTTON') at.click();
  }
  /** Types [text] at the cursor, letter by letter (suggestions open as they do for a user) */
  async function type(text) {
    const d = doc(), at = focused?.isConnected ? focused : d.activeElement;
    const wait = (ms) => new Promise((r) => setTimeout(r, ms));
    // The Flutter field has the focus: give it back, then let the code editor empty its hidden field (20 ms after a focus)
    await wait(100); win().focus(); at?.focus?.(); await wait(100);
    for (const c of text) { d.execCommand('insertText', false, c); await new Promise((r) => setTimeout(r, 25)); }
  }
  /** Puts the cursor after the first [text] in the code */
  function cursor(text) {
    const cm = doc().querySelector('.CodeMirror').CodeMirror, i = cm.getValue().indexOf(text);
    if (i < 0) throw new Error(`"${text}" is not in the code`);
    cm.focus(); cm.setCursor(cm.posFromIndex(i + text.length));
  }

  /** The mouse over the first [text] in the code (its first letter), like a user looking for help */
  function hover(text) {
    const cm = doc().querySelector('.CodeMirror').CodeMirror, i = cm.getValue().indexOf(text);
    if (i < 0) throw new Error(`"${text}" is not in the code`);
    const pos = cm.posFromIndex(i); cm.scrollIntoView(pos, 60);
    const c = cm.charCoords(pos, 'window'), x = c.left + 3, y = (c.top + c.bottom) / 2, hit = doc().elementFromPoint(x, y);
    hit.dispatchEvent(new (win().MouseEvent)('mousemove', { bubbles: true, view: win(), clientX: x, clientY: y }));
  }

  window.bistBridge = {
    attach: (el) => { box = el; },
    reset, embed, snapshot, act, key, type, cursor, hover,
    pick: (p) => { if (LARGE[p]) disk.set(p, LARGE[p]()); if (/^store(\/|$)/.test(p)) for (const [f, t] of Object.entries(APP)) if (!disk.has(f)) disk.set(f, t); if (p === 'loose') for (const [f, t] of Object.entries(LOOSE)) if (!disk.has(f)) disk.set(f, t); if (p && !['app', 'store', 'loose'].includes(p) && !p.includes('/') && !disk.has(p)) throw new Error(`No file ${p} on the test disk`); queue.push(p); },
    left: () => { const n = queue.length; queue = []; return n; },
    /** What another program, or the page around the editor (`tell {message}`, `width 420px`) does meanwhile: `one.bist=text` writes, `delete one.bist`, `lock one.bist` (can't be written), `unlock one.bist` */
    other: (what) => {
      const [, verb, file] = /^(delete|lock|unlock|tell|width) (.+)$/.exec(what) ?? [];
      if (verb === 'tell') { tell(JSON.parse(file)); return; }
      if (verb === 'width') { frame.style.width = file; return; }
      if (verb === 'delete') disk.delete(file); else if (verb === 'lock') locked.add(file); else if (verb === 'unlock') locked.delete(file);
      else disk.set(what.slice(0, what.indexOf('=')), what.slice(what.indexOf('=') + 1));
    },
  };
})();
