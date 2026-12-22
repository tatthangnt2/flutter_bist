import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart';

/// A tiny app with a login screen and a list – and BIST scripts in assets/bist/ that test it.
/// Run it, tap the floating "BIST" button, then ▶ a script. Or run a script on start:
/// `flutter run --dart-define=BIST_RUN_IDS=demo`
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // A plain Flutter app needs no more than the default BistProvider; DemoProvider only adds a test toggle and the version.
  // showBistOverlay: true would show the BIST button in release builds too (or --dart-define=SHOW_BIST_OVERLAY=true).
  await Bist.init(provider: DemoProvider(), scriptAssets: 'assets/bist/');
  runApp(const DemoApp());
}

/// Shows the number of orders above the list – a feature still being tried, switched in BIST ⚙ Settings or by a script
/// step `{"cmd":"toggle","id":"order-count","on":true}`
final orderCount = ValueNotifier(false);

/// Who is signed in (`null`: nobody) – shown above the orders with the role, so that a script can check the account first
String? signedInUser;

/// `bob` is the admin, any other name is staff
String get signedInRole => signedInUser == 'bob' ? 'Admin' : 'Staff';

class DemoProvider extends BistProvider {
  /// Compared with the version in the scripts' appIds (another version: a warning). An app with package_info_plus also
  /// gives `appPackage` (then scripts for other apps are "Not applicable").
  @override
  String? get appVersion => '1.0.0+1';

  @override
  List<BistToggle> get toggles => [BistToggle('order-count', 'Order count above the list', read: () => orderCount.value, write: (on) => orderCount.value = on)];
}

class DemoApp extends StatelessWidget {
  const DemoApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'BIST demo',
    navigatorObservers: [Bist.navigatorObserver],
    builder: BistView.overlay,
    initialRoute: '/login',
    routes: {'/login': (_) => const LoginPage(), '/orders': (_) => const OrdersPage()},
  );
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _user = TextEditingController(), _pass = TextEditingController();
  String? _error;

  void _login() {
    if (_user.text.isEmpty || _pass.text.isEmpty) return setState(() => _error = 'Please enter your username and password.');
    if (_pass.text != 'secret') return setState(() => _error = 'Wrong password.');
    signedInUser = _user.text;
    Navigator.of(context).pushReplacementNamed('/orders');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Login')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        TextField(
          controller: _user,
          decoration: const InputDecoration(labelText: 'Username'),
        ),
        TextField(
          controller: _pass,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
        ),
        const SizedBox(height: 16),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.red)),
        FilledButton(onPressed: _login, child: const Text('SIGN IN')),
      ],
    ),
  );
}

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage> {
  final _orders = <String>['Order 1', 'Order 2'];

  void _logout() {
    signedInUser = null;
    Navigator.of(context).pushReplacementNamed('/login');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Orders'),
      actions: [IconButton(tooltip: 'Log out', icon: const Icon(Icons.logout), onPressed: _logout)],
    ),
    floatingActionButton: FloatingActionButton(onPressed: () => setState(() => _orders.add('Order ${_orders.length + 1}')), child: const Icon(Icons.add)),
    body: ValueListenableBuilder(
      valueListenable: orderCount,
      builder: (context, count, _) => ListView(
        children: [
          if (signedInUser != null) ListTile(leading: const Icon(Icons.person), title: Text('Signed in as $signedInUser ($signedInRole)')),
          if (count)
            ListTile(
              title: Text('${_orders.length} orders', style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          for (final o in _orders) ListTile(title: Text(o)),
        ],
      ),
    ),
  );
}
