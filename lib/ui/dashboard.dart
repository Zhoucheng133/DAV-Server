import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:window_manager/window_manager.dart';

import '../language.dart';
import '../server/access.dart';
import '../server/controller.dart';
import 'access_dialog.dart';
import 'server_card.dart';
import 'settings.dart';
import 'theme.dart';

class Dashboard extends StatefulWidget {
  const Dashboard(
      {super.key, required this.controller, required this.onLanguageChanged});

  final ServerController controller;
  final ValueChanged<Language> onLanguageChanged;

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> with WindowListener {
  ServerController get server => widget.controller;
  Language get t => Language.of(context);
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  void onWindowFocus() => server.refreshAddress();

  @override
  Future<void> onWindowClose() async {
    if (_closing || server.busy) return;
    _closing = true;
    try {
      if (server.running) {
        final quit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(t.status(server.running)),
            content: Text(t.quitHint),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: Text(t.cancel)),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: Text(t.quit)),
            ],
          ),
        );
        if (quit != true) return;
        await server.stop();
      }
      await windowManager.setPreventClose(false);
      await windowManager.close();
    } catch (error) {
      if (mounted) _showError(error);
    } finally {
      _closing = false;
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
          content: Text(message), duration: const Duration(seconds: 2)));
  }

  void _showError(Object error) {
    final message = error.toString().replaceFirst('Exception: ', '');
    final detail = switch (message) {
      _ when message.endsWith('is already in use') => t.portInUse,
      _
          when message.startsWith('cannot access directory') ||
              message.endsWith('is not a directory') =>
        t.folderError,
      _ => message,
    };
    showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
              title: Text(t.error),
              content: SelectableText(detail),
              actions: [
                FilledButton(
                    onPressed: () => Navigator.pop(context), child: Text(t.ok))
              ],
            ));
  }

  Future<void> _browse() async {
    try {
      final path =
          await FilePicker.platform.getDirectoryPath(dialogTitle: t.choose);
      if (mounted && path != null) server.selectDirectory(path);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _manage() async {
    final result = await showDialog<Access>(
      context: context,
      builder: (_) => AccessDialog(access: server.access),
    );
    if (mounted && result != null) await server.changeAccess(result);
  }

  Future<void> _copy() async {
    if (!server.validPort) return _message(t.badPort);
    await Clipboard.setData(ClipboardData(text: 'http://${server.address}'));
    if (mounted) _message(t.copied);
  }

  Future<void> _toggle() async {
    FocusScope.of(context).unfocus();
    try {
      if (server.running) return await server.stop();
      if (server.directory.isEmpty) return _message(t.choose);
      if (!server.validPort) return _message(t.badPort);
      if (!server.access.valid) {
        await _manage();
        if (!mounted || !server.access.valid) return;
      }
      await server.start();
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ListenableBuilder(
        listenable: server,
        builder: (context, _) => Column(
          children: [
            const _WindowBar(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(30, 18, 30, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ServerCard(
                        controller: server, onToggle: _toggle, onCopy: _copy),
                    const SizedBox(height: 18),
                    Settings(
                        controller: server,
                        onBrowse: _browse,
                        onManage: _manage),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(30, 0, 30, 18),
              child: _Footer(
                message: server.host == '127.0.0.1' ? t.localOnly : t.footer,
                onChange: widget.onLanguageChanged,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WindowBar extends StatelessWidget {
  const _WindowBar();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SizedBox(
      height: 36,
      child: Row(children: [
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanStart: (_) => windowManager.startDragging(),
            child: const SizedBox.expand(),
          ),
        ),
        if (!Platform.isMacOS) ...[
          WindowCaptionButton.minimize(
              brightness: colors.brightness, onPressed: windowManager.minimize),
          WindowCaptionButton.close(
              brightness: colors.brightness, onPressed: windowManager.close),
        ],
      ]),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.message, required this.onChange});

  final String message;
  final ValueChanged<Language> onChange;

  Future<void> _showAbout(BuildContext context) async {
    final info = await PackageInfo.fromPlatform();
    if (!context.mounted) return;
    showAboutDialog(
      context: context,
      applicationName: 'DAV Server',
      applicationVersion: info.version,
      applicationIcon: Image.asset('assets/icon.png', width: 64, height: 64),
      applicationLegalese: '© ${DateTime.now().year} 周诚 · MIT License',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Language.of(context);
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      children: [
        Icon(Icons.devices_rounded, size: 17, color: color),
        const SizedBox(width: 7),
        Expanded(
          child: Text(message,
              style: TextStyle(
                  color: color,
                  fontSize: 11.5,
                  height: 1.4,
                  letterSpacing: .15)),
        ),
        const SizedBox(width: 10),
        Theme(
          data: theme.copyWith(
            listTileTheme:
                theme.listTileTheme.copyWith(minTileHeight: menuItemHeight),
          ),
          child: PopupMenuButton<Language>(
            tooltip: t.language,
            icon: Icon(Icons.language_rounded, size: 20, color: color),
            onSelected: onChange,
            itemBuilder: (context) => [
              for (final lang in Language.values)
                CheckedPopupMenuItem(
                  height: menuItemHeight,
                  value: lang,
                  checked: t == lang,
                  child: Text(lang.label),
                ),
            ],
          ),
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: t.about,
          icon: Icon(Icons.info_outline_rounded, size: 20, color: color),
          onPressed: () => _showAbout(context),
        ),
      ],
    );
  }
}
