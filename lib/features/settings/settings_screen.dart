import 'package:flutter/material.dart';

import '../../shared/sip_service.dart';
import '../../shared/theme_controller.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _url = TextEditingController(text: 'ws://');
  final _extension = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _url.dispose();
    _extension.dispose();
    _password.dispose();
    super.dispose();
  }

  void _connect() {
    sipService.connect(
      webSocketUrl: _url.text.trim(),
      extension: _extension.text.trim(),
      password: _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
          title: const Text('Dark mode'),
          value: isDark,
          onChanged: (value) {
            themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
          },
        ),
        const Divider(height: 32),
        Text('Account', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 16),
        TextField(
          controller: _url,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'WebSocket URL',
            hintText: 'ws://192.168.1.10:8088/ws',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _extension,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Extension',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Password',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),
        ListenableBuilder(
          listenable: sipService,
          builder: (context, _) {
            final connected = sipService.status != SipStatus.disconnected;
            return Row(
              children: [
                FilledButton(
                  onPressed: connected ? sipService.disconnect : _connect,
                  child: Text(connected ? 'Disconnect' : 'Connect'),
                ),
                const SizedBox(width: 16),
                Expanded(child: Text(sipService.statusLabel)),
              ],
            );
          },
        ),
      ],
    );
  }
}