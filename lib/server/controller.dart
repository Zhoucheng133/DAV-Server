import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'access.dart';
import 'native_server.dart';

enum ServerPhase { stopped, starting, running, stopping }

class ServerController extends ChangeNotifier {
  ServerController(this._prefs, this._server)
      : directory = _prefs.getString('path') ?? '',
        port = _prefs.getString('port') ?? '8080',
        access = Access.load(_prefs);

  final SharedPreferences _prefs;
  final DavServer _server;

  ServerPhase phase = ServerPhase.stopped;
  String host = '127.0.0.1';
  String directory;
  String port;
  Access access;
  bool get editable => phase == ServerPhase.stopped;
  bool get running => phase == ServerPhase.running;
  bool get busy => !editable && !running;
  int? get portNumber {
    final value = int.tryParse(port, radix: 10);
    return value != null && value >= 1 && value <= 65535 ? value : null;
  }

  bool get validPort => portNumber != null;
  String get address => '$host:${portNumber ?? '—'}';

  Future<void> refreshAddress() async {
    host = await _lanAddress();
    notifyListeners();
  }

  void selectDirectory(String path) {
    if (!editable) return;
    directory = path;
    notifyListeners();
    _prefs.setString('path', directory);
  }

  void changePort(String value) {
    if (!editable) return;
    port = value;
    notifyListeners();
  }

  Future<void> changeAccess(Access value) async {
    if (!editable || !value.valid) return;
    access = value;
    notifyListeners();
    await access.save(_prefs);
  }

  Future<void> start() async {
    final number = portNumber;
    if (!editable || number == null || directory.isEmpty || !access.valid)
      return;
    phase = ServerPhase.starting;
    notifyListeners();
    try {
      await _server.start(directory, number, access);
      phase = ServerPhase.running;
      _prefs.setString('port', port);
    } finally {
      if (phase == ServerPhase.starting) phase = ServerPhase.stopped;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    if (!running) return;
    phase = ServerPhase.stopping;
    notifyListeners();
    try {
      await _server.stop();
      phase = ServerPhase.stopped;
    } finally {
      if (phase == ServerPhase.stopping) phase = ServerPhase.running;
      notifyListeners();
    }
  }
}

// Prefer physical interfaces over VPNs and local virtual networks.
Future<String> _lanAddress() async {
  try {
    final interfaces =
        await NetworkInterface.list(type: InternetAddressType.IPv4);
    String? fallback;
    for (final interface in interfaces) {
      for (final address in interface.addresses) {
        if (address.isLoopback || address.isLinkLocal) continue;
        if (RegExp(r'^(en|eth|wl|wi-fi)', caseSensitive: false)
            .hasMatch(interface.name)) {
          return address.address;
        }
        fallback ??= address.address;
      }
    }
    if (fallback != null) return fallback;
  } on SocketException {
    // A local share can still be started when disconnected.
  }
  return '127.0.0.1';
}
