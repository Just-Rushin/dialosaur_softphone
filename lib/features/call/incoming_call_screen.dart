import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart'
    show RTCVideoRenderer, RTCVideoView;

import '../../shared/sip_service.dart';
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
  // Plays the other person's audio (needed on web).
  final _renderer = RTCVideoRenderer();
  Timer? _timer;
  int _seconds = 0;
  bool _closing = false;
  bool _muted = false;
  bool _keypad = false;
  bool _speaker = false;
  bool _held = false;
  String _tones = '';

  @override
  void initState() {
    super.initState();
    _renderer.initialize();
    sipService.addListener(_onCallChanged);
  }

  @override
  void dispose() {
    sipService.removeListener(_onCallChanged);
    _timer?.cancel();
    _renderer.srcObject = null;
    _renderer.dispose();
    super.dispose();
  }

  void _onCallChanged() {
    _renderer.srcObject = sipService.remoteStream;

    // The timer starts when the other side answers.
    if (sipService.callStatus == CallStatus.active && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        setState(() => _seconds++);
      });
    }

    // The call ended (remote hung up, failed, etc.), so leave the screen.
    if (sipService.callStatus == CallStatus.idle && !_closing) {
      _closing = true;
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {});
  }

  void _sendTone(String digit) {
    sipService.sendDtmf(digit);
    setState(() => _tones += digit);
  }

  void _hangUp() {
    _closing = true;
    sipService.hangup();
    Navigator.of(context).maybePop();
  }

  String get _duration {
    final minutes = (_seconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (_seconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  String get _statusText {
    if (_held) return 'On hold  $_duration';
    switch (sipService.callStatus) {
      case CallStatus.calling:
        return 'Calling...';
      case CallStatus.ringing:
        return 'Ringing...';
      case CallStatus.active:
        return _duration;
      case CallStatus.idle:
        return 'Call ended';
    }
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
                  // Tiny and invisible, but it has to be in the tree to play audio.
                  SizedBox(
                    width: 1,
                    height: 1,
                    child: RTCVideoView(_renderer),
                  ),
                  Text(widget.number, style: const TextStyle(fontSize: 36)),
                  const SizedBox(height: 8),
                  Text(_statusText),
                  const SizedBox(height: 16),
                  SizedBox(height: 32, child: Text(_tones)),
                  if (_keypad) ...[
                    DialPad(onDigit: _sendTone),
                    TextButton(
                      onPressed: () => setState(() => _keypad = false),
                      child: const Text('Hide keypad'),
                    ),
                  ] else ...[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CallToggle(
                          icon: Icons.mic_off,
                          label: 'Mute',
                          selected: _muted,
                          onPressed: () {
                            setState(() => _muted = !_muted);
                            sipService.setMuted(_muted);
                          },
                        ),
                        CallToggle(
                          icon: Icons.dialpad,
                          label: 'Keypad',
                          selected: _keypad,
                          onPressed: () => setState(() => _keypad = true),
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
                          onPressed: () =>
                              setState(() => _speaker = !_speaker),
                        ),
                        CallToggle(
                          icon: Icons.pause,
                          label: 'Hold',
                          selected: _held,
                          onPressed: () {
                            setState(() => _held = !_held);
                            sipService.setHeld(_held);
                          },
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 32),
                  FloatingActionButton.large(
                    shape: const CircleBorder(),
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    tooltip: 'Hang up',
                    onPressed: _hangUp,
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