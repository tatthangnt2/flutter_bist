import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart';

/// BIST tests BIST Editor: the scripts in `bist/` click and type in the real editor (`bin/editor.html`) and look for mistakes.
///
/// BIST only drives what Flutter draws, and the editor is an HTML page. So this page (web only) shows the editor in an iframe
/// and puts an invisible widget over each of its buttons, inputs, rows and texts ([_Mirror], read by `web/bist_editor_bridge.js`).
/// A tap on the widget becomes a real click in the editor. The strip at the top presses keys and types at the cursor;
/// the panel on the right shows the files on the (in-memory) disk and what the editor does not show as text.
///
/// Run it: `npm run example` in `tools/editor`, then `flutter run -d chrome -t lib/bist_editor.dart` here.
/// All the tests without a window: `npm run test:ui` in `tools/editor`.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _loadScript('bist_editor_bridge.js');
  await Bist.init(provider: _EditorProvider(), scriptAssets: 'assets/bist_editor/');
  runApp(const _App());
}

// ── JavaScript ──

@JS('document.createElement')
external _Element _createElement(String tag);
@JS('document.head.append')
external void _appendToHead(_Element e);

extension type _Element(JSObject _) implements JSObject {
  external set src(String v);
  external set onload(JSFunction f);
}

Future<void> _loadScript(String src) {
  final done = Completer<void>();
  _appendToHead(
    _createElement('script')
      ..src = src
      ..onload = (() => done.complete()).toJS,
  );
  return done.future;
}

@JS('bistBridge')
external _Bridge get _bridge;

extension type _Bridge(JSObject _) implements JSObject {
  external void attach(JSObject element);
  external JSPromise<JSAny?> reset([bool again, bool inPage]);
  external String snapshot();
  external void act(String id, String kind, String? value);
  external void key(String combo);
  external JSPromise<JSAny?> type(String text);
  external void cursor(String text);
  external void hover(String text);
  external void pick(String file);
  external int left();
  external void other(String what);
}

// ── What BIST sees ──

class _EditorProvider extends BistProvider {
  String _route = '/';

  @override
  String? get appName => 'BIST Editor';

  @override
  String? get appPackage => 'bist_editor';

  @override
  String? get currentLocale => 'en';

  @override
  String? get currentRoute => _route;

  /// `nav('/editor')`: the editor as on a first visit, with the test files on the disk; `nav('/editor/again')`: loaded again,
  /// what was saved stays; `nav('/editor/host')`: inside a page that hands it the folder `app` (see `embed` of the bridge)
  @override
  Future<void> go(String path) async {
    if (!const {'/editor', '/editor/again', '/editor/host'}.contains(path)) return;
    await _bridge.reset(path == '/editor/again', path == '/editor/host').toDart;
    _route = path;
  }

  /// `pickFile('https://disk/one.bist')`: what the next file dialog of the editor gives; `https://cancel/`: Cancel
  @override
  Future<String> addPickFile(String url, {String? name}) async {
    final u = Uri.parse(url);
    final file = u.host == 'cancel' ? '' : u.path.substring(1);
    _bridge.pick(file);
    return file.isEmpty ? 'Cancel' : file;
  }

  @override
  int closePickFiles() => _bridge.left();

  @override
  WidgetType? widgetOf(Widget w) => w is _Mirror ? (w.item.kind == 'button' ? WidgetType.button : null) : super.widgetOf(w);

  @override
  List<String?>? textsOf(Widget w) => w is _Mirror && w.item.kind != 'input' && w.item.kind != 'code' ? w.item.texts : null;

  @override
  bool? isEnabled(Widget w) => w is _Mirror ? w.item.enabled : null;

  @override
  bool? selectedOf(Widget w) => w is _Mirror ? w.item.selected : null;
}

/// One element of the editor
class _Item {
  final String id, kind, value, hint;
  final Rect rect;
  final bool enabled, selected, focused, obscured;
  final List<String> texts;

  _Item(Map<String, Object?> j)
    : id = j['id']! as String,
      kind = j['kind']! as String,
      value = j['value'] as String? ?? '',
      hint = j['hint'] as String? ?? '',
      rect = Rect.fromLTWH((j['x']! as num).toDouble(), (j['y']! as num).toDouble(), (j['w']! as num).toDouble(), (j['h']! as num).toDouble()),
      enabled = j['enabled']! as bool,
      selected = j['selected']! as bool,
      focused = j['focused'] as bool? ?? false,
      obscured = j['obscured'] as bool? ?? false,
      texts = [for (final t in j['texts']! as List) '$t'];
}

/// Invisible widget over an element of the editor; its `Key` is the element's name for `id:`
class _Mirror extends StatelessWidget {
  final _Item item;

  _Mirror(this.item) : super(key: ValueKey(item.id));

  @override
  Widget build(BuildContext context) => switch (item.kind) {
    'input' || 'code' => _MirrorInput(item),
    'text' => IgnorePointer(child: SizedBox.fromSize(size: item.rect.size)),
    _ => GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: item.enabled ? () => _bridge.act(item.id, 'tap', null) : null,
      onLongPress: item.enabled ? () => _bridge.act(item.id, 'menu', null) : null,
    ),
  };
}

class _MirrorInput extends StatefulWidget {
  final _Item item;
  const _MirrorInput(this.item);

  @override
  State<_MirrorInput> createState() => _MirrorInputState();
}

class _MirrorInputState extends State<_MirrorInput> {
  late final _text = TextEditingController(text: widget.item.value);
  Timer? _hold;

  @override
  void didUpdateWidget(_MirrorInput old) {
    super.didUpdateWidget(old);
    if (_text.text != widget.item.value) _text.text = widget.item.value;
  }

  @override
  void dispose() {
    _hold?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.item, code = it.kind == 'code';
    // The text field keeps the long press for itself
    return Listener(
      onPointerDown: (_) => _hold = Timer(kLongPressTimeout, () => _bridge.act(it.id, 'menu', null)),
      onPointerUp: (_) => _hold?.cancel(),
      onPointerCancel: (_) => _hold?.cancel(),
      child: TextField(
        controller: _text,
        readOnly: !it.enabled,
        enabled: it.enabled,
        obscureText: it.obscured,
        expands: code,
        maxLines: code ? null : 1,
        showCursor: false,
        enableInteractiveSelection: false,
        style: const TextStyle(color: Colors.transparent, fontSize: 10),
        decoration: InputDecoration.collapsed(
          hintText: it.hint,
          hintStyle: const TextStyle(color: Colors.transparent, fontSize: 10),
        ),
        onTap: () => _bridge.act(it.id, 'tap', null),
        onChanged: (v) => _bridge.act(it.id, 'set', v),
      ),
    );
  }
}

// ── The page ──

class _App extends StatelessWidget {
  const _App();

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BIST tests BIST Editor',
    theme: ThemeData(visualDensity: VisualDensity.compact),
    navigatorObservers: [Bist.navigatorObserver],
    builder: BistView.overlay,
    home: const _Page(),
  );
}

class _Page extends StatefulWidget {
  const _Page();

  @override
  State<_Page> createState() => _PageState();
}

class _PageState extends State<_Page> {
  static const _keys = [
    'Enter', 'Esc', 'Delete', 'F2', 'Up', 'Down', 'Left', 'Right', 'Alt+Up', 'Alt+Down', 'Alt+Left', 'Alt+Right', //
    'Ctrl+S',
    'Ctrl+Z',
    'Ctrl+Shift+Z',
    'Ctrl+F',
    'Ctrl+R',
    'Ctrl+Shift+F',
    'Ctrl+Alt+Enter',
    'Ctrl+Alt+L',
    'Ctrl+D',
    'Ctrl+/',
    'Ctrl+Space',
    'Ctrl+A',
    'Shift+Enter',
  ];

  List<_Item> _items = const [];
  Map<String, Object?> _state = const {}, _disk = const {};
  String _last = '';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 80), (_) => _read());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _read() {
    final s = _bridge.snapshot();
    if (s == _last) return;
    _last = s;
    final j = jsonDecode(s) as Map<String, Object?>;
    setState(() {
      _items = [for (final i in j['items']! as List) _Item(i as Map<String, Object?>)];
      _state = j['state']! as Map<String, Object?>;
      _disk = j['disk']! as Map<String, Object?>;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        _tools(),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: HtmlElementView.fromTagName(
                        tagName: 'div',
                        onElementCreated: (e) {
                          _bridge.attach(e as JSObject);
                          _bridge.reset();
                        },
                      ),
                    ),
                    for (final i in _items) Positioned.fromRect(key: ValueKey('at ${i.kind} ${i.id}'), rect: i.rect, child: _Mirror(i)),
                  ],
                ),
              ),
              SizedBox(width: 320, child: _panel()),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _tools() => Padding(
    padding: const EdgeInsets.all(4),
    child: Row(
      children: [
        Expanded(
          child: Wrap(
            children: [
              for (final k in _keys)
                // No focus: the key goes where the editor's focus is
                TextButton(
                  key: ValueKey('key:$k'),
                  focusNode: FocusNode(skipTraversal: true, canRequestFocus: false),
                  onPressed: () => _bridge.key(k),
                  child: Text(k),
                ),
            ],
          ),
        ),
        SizedBox(
          width: 300,
          child: Column(
            children: [
              _Send('cursor-after', 'Cursor after…', (v) => _bridge.cursor(v)),
              _Send('mouse-over', 'Mouse over…', (v) => _bridge.hover(v)),
              _Send('type', 'Type at the cursor…', (v) => _bridge.type(v)),
              _Send(
                'other-program',
                'Another program: file=text, delete / lock / unlock file; page around: tell {message}, width 420px',
                (v) => _bridge.other(v),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _panel() {
    const small = TextStyle(fontSize: 10, height: 1.2);
    return ListView(
      padding: const EdgeInsets.all(8),
      children: [
        const Text('State', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final e in _state.entries)
          Row(
            children: [
              Text('${e.key}: ', style: small),
              Expanded(
                child: Text('${e.value}', key: ValueKey('state:${e.key}'), style: small, maxLines: 1),
              ),
            ],
          ),
        const SizedBox(height: 8),
        const Text('Disk', style: TextStyle(fontWeight: FontWeight.bold)),
        for (final e in _disk.entries) ...[
          Text(e.key, style: small.copyWith(color: Colors.indigo)),
          Text('${e.value}', key: ValueKey('disk:${e.key}'), style: small, maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ],
    );
  }
}

/// A field that hands over what was typed, then is empty again
class _Send extends StatefulWidget {
  final String name, hint;
  final void Function(String text) send;
  const _Send(this.name, this.hint, this.send);

  @override
  State<_Send> createState() => _SendState();
}

class _SendState extends State<_Send> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    key: ValueKey(widget.name),
    controller: _text,
    decoration: InputDecoration(hintText: widget.hint, isDense: true),
    onChanged: (v) {
      if (v.isEmpty) return;
      _text.clear();
      widget.send(v);
    },
  );
}
