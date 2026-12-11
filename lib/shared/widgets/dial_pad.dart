import 'package:flutter/material.dart';

import 'dial_key.dart';

class DialPad extends StatelessWidget {
  const DialPad({super.key, required this.onDigit});

  final ValueChanged<String> onDigit;

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['*', '0', '#'],
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in _rows)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final digit in row)
                DialKey(digit: digit, onPressed: () => onDigit(digit)),
            ],
          ),
      ],
    );
  }
}