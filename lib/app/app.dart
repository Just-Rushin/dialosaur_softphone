import 'package:flutter/material.dart';

import '../shared/theme_controller.dart';
import '../shared/widgets/app_logo.dart';
import 'home_shell.dart';

class SoftphoneApp extends StatelessWidget {
  const SoftphoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeMode,
      builder: (context, mode, _) => MaterialApp(
          title: 'Dialosaur',
          theme: ThemeData(colorSchemeSeed: Colors.teal),
          themeMode: mode,
          darkTheme: ThemeData(
            colorSchemeSeed: Colors.teal,
            brightness: Brightness.dark,
          ),
          // Wraps every screen, so the logo only needs adding here.
          builder: (context, child) => Material(
            child: SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(padding: EdgeInsets.all(8), child: AppLogo()),
                  Expanded(
                    // The top inset is already handled above.
                    child: MediaQuery.removePadding(
                      context: context,
                      removeTop: true,
                      child: child!,
                    ),
                  ),
                ],
              ),
            ),
          ),
          home: const HomeShell(),
        ),
    );
  }
}