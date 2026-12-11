import 'package:flutter/material.dart';

class DialKey extends StatelessWidget {
  const DialKey({super.key, required this.digit, required this.onPressed});

  final String digit;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: SizedBox.square(
        dimension: 76,
        child: FilledButton.tonal(
          style: FilledButton.styleFrom(
            shape: const CircleBorder(),
            padding: EdgeInsets.zero,
          ),
          onPressed: onPressed,
          child: Text(digit, style: const TextStyle(fontSize: 28)),
        ),
      ),
    );
  }
}