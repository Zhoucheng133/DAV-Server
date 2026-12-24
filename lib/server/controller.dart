import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'access.dart';
import 'native_server.dart';

class ServerController extends ChangeNotifier {
  ServerController(this._prefs, this._server)
      : directory = _prefs.getString('path') ?? '',
        port = _prefs.getString('port') ?? '8080',
        access = Access.load(_prefs);

  final SharedPreferences _prefs;
  final DavServer _server;

  String host = '127.0.0.1';
  String directory;
  String port;
  Access access;
  bool _running = false;
  bool _busy = false;
  bool get editable => !running && !busy;
  bool get running => _running;
  bool get busy => _busy;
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
    _busy = true;
    notifyListeners();
    try {
      await _server.start(directory, number, access);
      _running = true;
      _prefs.setString('port', port);
    } finally {
      _busy = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    if (!running || busy) return;
    _busy = true;
    notifyListeners();
    try {
      await _server.stop();
      _running = false;
    } finally {
      _busy = false;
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
