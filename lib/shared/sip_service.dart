import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart' show MediaStream, navigator;
import 'package:sip_ua/sip_ua.dart';

enum SipStatus { disconnected, connecting, registered, failed }

enum CallStatus { idle, calling, ringing, active }

/// Owns the connection to Asterisk. Screens listen to it and call its
/// methods, so they never touch sip_ua directly.
class SipService extends ChangeNotifier implements SipUaHelperListener {
  SipService() {
    _helper.addSipUaHelperListener(this);
  }

  final SIPUAHelper _helper = SIPUAHelper();

  SipStatus _status = SipStatus.disconnected;
  String? _extension;
  String? _error;

  Call? _call;
  CallStatus _callStatus = CallStatus.idle;
  MediaStream? _localStream;
  MediaStream? _remoteStream;

  SipStatus get status => _status;
  String? get error => _error;
  CallStatus get callStatus => _callStatus;
  MediaStream? get remoteStream => _remoteStream;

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

  // ---- Calls ----

  Future<void> call(String number) async {
    _callStatus = CallStatus.calling;
    notifyListeners();

    try {
      // The browser asks for microphone permission here.
      final stream = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': false,
      });
      if (_callStatus == CallStatus.idle) {
        // Hung up while the permission prompt was open.
        for (final track in stream.getTracks()) {
          track.stop();
        }
        return;
      }
      _localStream = stream;
      await _helper.call(number, voiceOnly: true, mediaStream: stream);
    } catch (e, st) {
      debugPrint('SIP call failed: $e\n$st');
      _endCall();
    }
  }

  void hangup() {
    if (_call == null) {
      _endCall();
    } else {
      _call!.hangup();
    }
  }

  void setMuted(bool muted) {
    if (muted) {
      _call?.mute(true, false);
    } else {
      _call?.unmute(true, false);
    }
  }

  void setHeld(bool held) {
    if (held) {
      _call?.hold();
    } else {
      _call?.unhold();
    }
  }

  void sendDtmf(String digit) {
    _call?.sendDTMF(digit);
  }

  void _endCall() {
    final tracks = _localStream?.getTracks() ?? [];
    for (final track in tracks) {
      track.stop();
    }
    _localStream = null;
    _remoteStream = null;
    _call = null;
    _callStatus = CallStatus.idle;
    notifyListeners();
  }

  void _setCallStatus(CallStatus status) {
    _callStatus = status;
    notifyListeners();
  }

  void _setStatus(SipStatus status, [String? error]) {
    _status = status;
    _error = error;
    notifyListeners();
  }

  // ---- sip_ua events ----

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

  @override
  void callStateChanged(Call call, CallState state) {
    switch (state.state) {
      case CallStateEnum.CALL_INITIATION:
        _call = call;
        _setCallStatus(CallStatus.calling);
        break;
      case CallStateEnum.PROGRESS:
        _setCallStatus(CallStatus.ringing);
        break;
      case CallStateEnum.ACCEPTED:
      case CallStateEnum.CONFIRMED:
        _setCallStatus(CallStatus.active);
        break;
      case CallStateEnum.STREAM:
        if (state.originator == Originator.remote) {
          _remoteStream = state.stream;
          notifyListeners();
        }
        break;
      case CallStateEnum.ENDED:
      case CallStateEnum.FAILED:
        _endCall();
        break;
      default:
        break;
    }
  }

  @override
  void onNewMessage(SIPMessageRequest msg) {}

  @override
  void onNewNotify(Notify ntf) {}

  @override
  void onNewReinvite(ReInvite event) {}
}

final sipService = SipService(); 