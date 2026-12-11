import 'package:flutter/material.dart';

class CallToggle extends StatelessWidget {
  const CallToggle({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          IconButton.filledTonal(
            iconSize: 32,
            padding: const EdgeInsets.all(16),
            isSelected: selected,
            tooltip: label,
            onPressed: onPressed,
            icon: Icon(icon),
          ),
          const SizedBox(height: 8),
          Text(label),
        ],
      ),
    );
  }
}