import 'package:flutter/material.dart';

import '../call/incoming_call_screen.dart';
import '../../shared/widgets/dial_pad.dart';
import '../../shared/widgets/keypad_listener.dart';
import '../../shared/sip_service.dart';

class DialpadScreen extends StatefulWidget {
  const DialpadScreen({super.key, required this.isActive});

  /// False while another tab is showing.
  final bool isActive;

  @override
  State<DialpadScreen> createState() => _DialpadScreenState();
}

class _DialpadScreenState extends State<DialpadScreen> {
  String _number = '';

  void _addDigit(String digit) {
    setState(() => _number += digit);
  }

  void _deleteDigit() {
    if (_number.isEmpty) return;
    setState(() => _number = _number.substring(0, _number.length - 1));
  }

  void _startCall() {
    if (_number.isEmpty) return;
    if (sipService.status != SipStatus.registered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Connect to the PBX in Settings first')),
      );
      return;
    }
    final number = _number;
    sipService.call(number);
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => InCallScreen(number: number)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return KeypadListener(
      enabled: widget.isActive,
      onDigit: _addDigit,
      onBackspace: _deleteDigit,
      onEnter: _startCall,
      child: Center(
          // Shrinks the keypad on short windows instead of overflowing.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: SizedBox(
              width: 300,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Placeholder until the app can register with the PBX.
                  ListenableBuilder(
                    listenable: sipService,
                    builder: (context, _) => Text(sipService.statusLabel),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 56,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(_number, style: const TextStyle(fontSize: 36)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DialPad(onDigit: _addDigit),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Expanded(child: SizedBox()),
                      Expanded(
                        child: Center(
                          child: FloatingActionButton.large(
                            shape: const CircleBorder(),
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            tooltip: 'Call',
                            onPressed: _startCall,
                            child: const Icon(Icons.call),
                          ),
                        ),
                      ),
                      Expanded(
                        child: IconButton(
                          tooltip: 'Delete',
                          onPressed: _number.isEmpty ? null : _deleteDigit,
                          icon: const Icon(Icons.backspace_outlined),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
    );
  }
}