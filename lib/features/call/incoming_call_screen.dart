import 'dart:async';

import 'package:flutter/material.dart';

import '../../shared/widgets/dial_pad.dart';
import '../../shared/widgets/keypad_listener.dart';
import 'widgets/call_toggle.dart';

class InCallScreen extends StatefulWidget {
  const InCallScreen({super.key, required this.number});

  final String number;

  @override
  State<InCallScreen> createState() => _InCallScreenState();
}

class _InCallScreenState extends State<InCallScreen> {
  late final Timer _timer;
  int _seconds = 0;
  bool _muted = false;
  bool _keypad = false;
  bool _speaker = false;
  bool _held = false;
  String _tones = '';

  void _sendTone(String digit) {
    // Will send DTMF to the PBX once connected.
    setState(() => _tones += digit);
  }

  @override
  void initState() {
    super.initState();
    // Starts straight away until real call events exist.
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  String get _duration {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return KeypadListener(
      onDigit: _sendTone,
      child: Scaffold(
      body: SafeArea(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.number, style: const TextStyle(fontSize: 36)),
                const SizedBox(height: 8),
                Text(_held ? 'On hold  $_duration' : _duration),
                const SizedBox(height: 16),
                SizedBox(height: 32, child: Text(_tones)),
                if (_keypad) ...[
                  DialPad(onDigit: _sendTone),
                  TextButton(
                    onPressed: () => setState(() => _keypad = false),
                    child: const Text('Hide keypad'),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CallToggle(
                        icon: Icons.mic_off,
                        label: 'Mute',
                        selected: _muted,
                        onPressed: () => setState(() => _muted = !_muted),
                      ),
                      CallToggle(
                        icon: Icons.dialpad,
                        label: 'Keypad',
                        selected: _keypad,
                        onPressed: () => setState(() => _keypad = !_keypad),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CallToggle(
                        icon: Icons.volume_up,
                        label: 'Speaker',
                        selected: _speaker,
                        onPressed: () => setState(() => _speaker = !_speaker),
                      ),
                      CallToggle(
                        icon: Icons.pause,
                        label: 'Hold',
                        selected: _held,
                        onPressed: () => setState(() => _held = !_held),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 64),
                FloatingActionButton.large(
                  shape: const CircleBorder(),
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  tooltip: 'Hang up',
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Icon(Icons.call_end),
                ),
              ],
            ),
          ),
        ),
      ),
      ),
    );
  }
}