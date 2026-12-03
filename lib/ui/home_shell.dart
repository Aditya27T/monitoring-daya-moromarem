import 'package:material_ui/material_ui.dart';

import '../data/mqtt_service.dart';
import '../data/user_store.dart';
import 'dashboard_page.dart';
import 'theme.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.user,
    required this.mqtt,
    required this.onLogout,
  });

  final UserAccount user;
  final MqttService mqtt;
  final Future<void> Function() onLogout;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _index,
          children: [
            DashboardPage(user: widget.user, mqtt: widget.mqtt),
            InfoPage(mqtt: widget.mqtt),
            ProfilePage(user: widget.user, onLogout: widget.onLogout),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        color: kNavBg,
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              _NavItem(
                icon: Icons.grid_view_rounded,
                label: 'Dashboard',
                selected: _index == 0,
                onTap: () => _select(0),
              ),
              _NavItem(
                icon: Icons.info_outline,
                label: 'Informasi',
                selected: _index == 1,
                onTap: () => _select(1),
              ),
              _NavItem(
                icon: Icons.person_outline,
                label: 'Profil',
                selected: _index == 2,
                onTap: () => _select(2),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? kPrimary : Colors.transparent,
                ),
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class InfoPage extends StatelessWidget {
  const InfoPage({super.key, required this.mqtt});

  final MqttService mqtt;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: mqtt,
      builder: (context, _) {
        final latest = mqtt.latest;
        final device = latest == null || latest.isFallback ? '-' : latest.device;
        final source = latest == null
            ? 'Menunggu data'
            : (latest.isFallback ? 'Fallback (tanpa data MQTT)' : 'Live dari ESP8266');

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          children: [
            const Text('Informasi', style: kTitleStyle),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: cardDecoration(),
              child: Column(
                children: [
                  _InfoRow(label: 'Broker', value: '$mqttBroker:$mqttPort'),
                  _InfoRow(label: 'Topic', value: mqttTopic),
                  _InfoRow(label: 'Client ID', value: mqtt.clientId),
                  _InfoRow(label: 'Status MQTT', value: mqtt.status.label),
                  _InfoRow(label: 'Perangkat', value: device),
                  _InfoRow(label: 'Sumber data', value: source),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: cardDecoration(),
              child: const Text(
                'Aplikasi ini memantau tegangan, arus, dan daya dari perangkat '
                'NodeMCU ESP8266 melalui MQTT.',
                style: TextStyle(color: kMuted, height: 1.5),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: kMuted)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user, required this.onLogout});

  final UserAccount user;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) {
    final initial = user.name.isEmpty ? '?' : user.name[0].toUpperCase();
    final role = user.email == UserStore.adminEmail ? 'Administrator' : 'Pengguna';

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Profil', style: kTitleStyle),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: cardDecoration(),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundColor: kPrimary,
                  child: Text(
                    initial,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  user.name,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(user.email, style: const TextStyle(color: kMuted)),
                const SizedBox(height: 8),
                Text(
                  role,
                  style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const Spacer(),
          PrimaryButton(label: 'Keluar', onPressed: onLogout),
        ],
      ),
    );
  }
}
