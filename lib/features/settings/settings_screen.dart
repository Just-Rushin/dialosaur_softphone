import 'package:flutter/material.dart';

import '../../shared/theme_controller.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return ListView(
      children: [
        SwitchListTile(
          secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
          title: const Text('Dark mode'),
          value: isDark,
          onChanged: (value) {
            themeMode.value = value ? ThemeMode.dark : ThemeMode.light;
          },
        ),
      ],
    );
  }
}