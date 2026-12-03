import 'package:material_ui/material_ui.dart';

import 'data/mqtt_service.dart';
import 'data/user_store.dart';
import 'ui/auth_screens.dart';
import 'ui/home_shell.dart';
import 'ui/theme.dart';

void main() => runApp(const MonitoringApp());

class MonitoringApp extends StatelessWidget {
  const MonitoringApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Monitoring Daya',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: kPrimary),
        scaffoldBackgroundColor: kPageBg,
      ),
      home: const AppRoot(),
    );
  }
}

/// Memilih halaman login atau dashboard, dan memiliki layanan MQTT.
class AppRoot extends StatefulWidget {
  const AppRoot({super.key});

  @override
  State<AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<AppRoot> {
  UserStore? _store;
  MqttService? _mqtt;
  UserAccount? _user;

  @override
  void initState() {
    super.initState();
    _boot();
  }

  Future<void> _boot() async {
    final store = await UserStore.open();
    final mqtt = MqttService()..start();
    if (!mounted) {
      mqtt.dispose();
      return;
    }
    setState(() {
      _store = store;
      _mqtt = mqtt;
      _user = store.currentUser();
    });
  }

  Future<void> _logout() async {
    await _store!.logout();
    setState(() => _user = null);
  }

  @override
  void dispose() {
    _mqtt?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = _store;
    final mqtt = _mqtt;
    if (store == null || mqtt == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final user = _user;
    if (user == null) {
      return LoginScreen(
        store: store,
        onLoggedIn: (u) => setState(() => _user = u),
      );
    }
    return HomeShell(user: user, mqtt: mqtt, onLogout: _logout);
  }
}
