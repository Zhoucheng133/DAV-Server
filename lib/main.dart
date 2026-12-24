import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'language.dart';
import 'server/controller.dart';
import 'server/native_server.dart';
import 'ui/dashboard.dart';
import 'ui/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final controller = ServerController(prefs, NativeServer());
  await controller.refreshAddress();
  Size windowSize = Platform.isMacOS ? Size(620, 550) : Size(620, 560);
  await windowManager.waitUntilReadyToShow(WindowOptions(
    title: 'DAV Server',
    size: windowSize,
    minimumSize: windowSize,
    maximumSize: windowSize,
    center: true,
    titleBarStyle: TitleBarStyle.hidden,
  ));
  await windowManager.setResizable(false);
  await windowManager.setMaximizable(false);
  await windowManager.setPreventClose(true);
  runApp(DavApp(prefs: prefs, controller: controller));
  await WidgetsBinding.instance.endOfFrame;
  await windowManager.show();
  await windowManager.focus();
}

class DavApp extends StatefulWidget {
  const DavApp({super.key, required this.prefs, required this.controller});

  final SharedPreferences prefs;
  final ServerController controller;

  @override
  State<DavApp> createState() => _DavAppState();
}

class _DavAppState extends State<DavApp> {
  late Language _language = Language.resolve(
    WidgetsBinding.instance.platformDispatcher.locale,
    widget.prefs.getInt('langIndex'),
  );

  void _changeLanguage(Language language) {
    setState(() => _language = language);
    widget.prefs.setInt('langIndex', language.index);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DAV Server',
      debugShowCheckedModeBanner: false,
      theme: davTheme(Brightness.light),
      darkTheme: davTheme(Brightness.dark),
      locale: _language.locale,
      supportedLocales: Language.values.map((lang) => lang.locale),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: Dashboard(
          controller: widget.controller, onLanguageChanged: _changeLanguage),
    );
  }
}
