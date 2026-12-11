import 'package:flutter/material.dart';

/// Placeholder for the Dialosaur logo.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    // Swap this Container for Image.asset once the artwork is ready.
    return Container(
      width: 48,
      height: 48,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.outline),
        borderRadius: BorderRadius.circular(8),
      ),
      child: const Text('Logo', style: TextStyle(fontSize: 12)),
    );
  }
}