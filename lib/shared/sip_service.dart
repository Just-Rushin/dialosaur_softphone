import 'package:flutter/foundation.dart';
import 'package:sip_ua/sip_ua.dart';

enum SipStatus { disconnected, connecting, registered, failed }

/// Owns the connection to Asterisk. Screens listen to it and call
/// connect() / disconnect(), so they never touch sip_ua directly.
class SipService extends ChangeNotifier implements SipUaHelperListener {
  SipService() {
    _helper.addSipUaHelperListener(this);
  }

  final SIPUAHelper _helper = SIPUAHelper();

  SipStatus _status = SipStatus.disconnected;
  String? _extension;
  String? _error;

  SipStatus get status => _status;
  String? get error => _error;

  String get statusLabel {
    switch (_status) {
      case SipStatus.disconnected:
        return 'Not connected';
      case SipStatus.connecting:
        return 'Connecting...';
      case SipStatus.registered:
        return 'Registered ($_extension)';
      case SipStatus.failed:
        return _error ?? 'Connection failed';
    }
  }

  Future<void> connect({
    required String webSocketUrl,
    required String extension,
    required String password,
  }) async {
    // The SIP domain is the host from the WebSocket URL, e.g. the Pi's IP.
    final host = Uri.tryParse(webSocketUrl)?.host ?? '';
    if (host.isEmpty || extension.isEmpty) {
      _setStatus(SipStatus.failed, 'Enter a valid WebSocket URL and extension');
      return;
    }

    _extension = extension;
    final settings = UaSettings()
      ..transportType = TransportType.WS
      ..webSocketUrl = webSocketUrl
      ..uri = 'sip:$extension@$host'
      ..authorizationUser = extension
      ..password = password
      ..displayName = extension
      ..userAgent = 'Dialosaur'
      ..register = true
      ..dtmfMode = DtmfMode.RFC2833;

    _setStatus(SipStatus.connecting);
    try {
      await _helper.start(settings);
    } catch (e, st) {
      debugPrint('SIP start failed: $e\n$st');
      _setStatus(SipStatus.failed, 'Could not start: $e');
    }
  }

  void disconnect() {
    _helper.stop();
    _setStatus(SipStatus.disconnected);
  }

  void _setStatus(SipStatus status, [String? error]) {
    _status = status;
    _error = error;
    notifyListeners();
  }

  @override
  void registrationStateChanged(RegistrationState state) {
    switch (state.state) {
      case RegistrationStateEnum.REGISTERED:
        _setStatus(SipStatus.registered);
        break;
      case RegistrationStateEnum.REGISTRATION_FAILED:
        debugPrint('SIP registration failed: ${state.cause}');
        _setStatus(
          SipStatus.failed,
          'Registration failed - check extension and password',
        );
        break;
      default:
        break;
    }
  }

  @override
  void transportStateChanged(TransportState state) {
    if (state.state == TransportStateEnum.DISCONNECTED &&
        _status != SipStatus.disconnected) {
      _setStatus(SipStatus.failed, "Can't reach the server");
    }
  }

  // Not needed yet; calls come in a later step.
  @override
  void callStateChanged(Call call, CallState state) {}

  @override
  void onNewMessage(SIPMessageRequest msg) {}

  @override
  void onNewNotify(Notify ntf) {}

  @override
  void onNewReinvite(ReInvite event) {}
}

final sipService = SipService();

    