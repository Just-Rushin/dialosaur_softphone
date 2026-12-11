import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Turns physical keyboard presses into keypad actions.
class KeypadListener extends StatefulWidget {
  const KeypadListener({
    super.key,
    required this.onDigit,
    this.onBackspace,
    this.onEnter,
    this.enabled = true,
    required this.child,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback? onBackspace;
  final VoidCallback? onEnter;
  final bool enabled;
  final Widget child;

  @override
  State<KeypadListener> createState() => _KeypadListenerState();
}

class _KeypadListenerState extends State<KeypadListener> {
  static final _dialable = RegExp(r'^[0-9*#]$');

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKey);
    super.dispose();
  }

  bool _handleKey(KeyEvent event) {
    // Ignore key releases, hidden screens and browser shortcuts.
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        !widget.enabled ||
        !(ModalRoute.of(context)?.isCurrent ?? true) ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed) {
      return false;
    }

    final character = event.character;
    if (character != null && _dialable.hasMatch(character)) {
      widget.onDigit(character);
      return true;
    }
    if (event.logicalKey == LogicalKeyboardKey.backspace &&
        widget.onBackspace != null) {
      widget.onBackspace!();
      return true;
    }
    final isEnter = event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter;
    if (isEnter && event is KeyDownEvent && widget.onEnter != null) {
      widget.onEnter!();
      return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}