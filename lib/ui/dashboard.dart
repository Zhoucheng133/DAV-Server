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
            title: Text(t.status(server.phase)),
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
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      body: Column(
        children: [
          SizedBox(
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
                    brightness: colors.brightness,
                    onPressed: windowManager.minimize),
                WindowCaptionButton.close(
                    brightness: colors.brightness,
                    onPressed: windowManager.close),
              ],
            ]),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(30, 18, 30, 24),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 740),
                  child: ListenableBuilder(
                    listenable: server,
                    builder: (context, _) => Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(onChange: widget.onLanguageChanged),
                        const SizedBox(height: 24),
                        ServerCard(
                            controller: server,
                            onToggle: _toggle,
                            onCopy: _copy),
                        const SizedBox(height: 18),
                        Settings(
                            controller: server,
                            onBrowse: _browse,
                            onManage: _manage),
                        const SizedBox(height: 18),
                        Row(children: [
                          Icon(Icons.info_outline_rounded,
                              size: 15, color: colors.onSurfaceVariant),
                          const SizedBox(width: 7),
                          Expanded(
                              child: Text(
                                  server.host == '127.0.0.1'
                                      ? t.localOnly
                                      : t.footer,
                                  style: TextStyle(
                                      color: colors.onSurfaceVariant,
                                      fontSize: 11.5,
                                      height: 1.4,
                                      letterSpacing: .15))),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onChange});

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
    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        Transform.scale(
            scale: 1.23,
            child: Image.asset('assets/icon.png',
                width: 46, height: 46, filterQuality: FilterQuality.high)),
        const SizedBox(width: 13),
        const Expanded(
          child: Text('DAV Server',
              style: TextStyle(
                  fontSize: 21, height: 1.23, fontWeight: FontWeight.bold)),
        ),
        PopupMenuButton<Language>(
          position: PopupMenuPosition.under,
          tooltip: t.language,
          icon: Icon(Icons.language_rounded, size: 23, color: colors.onSurface),
          onSelected: onChange,
          itemBuilder: (context) => [
            for (final lang in Language.values)
              CheckedPopupMenuItem(
                  value: lang, checked: t == lang, child: Text(lang.label)),
          ],
        ),
        const SizedBox(width: 4),
        IconButton(
          tooltip: t.about,
          icon: Icon(Icons.info_outline_rounded,
              size: 23, color: colors.onSurface),
          onPressed: () => _showAbout(context),
        ),
      ],
    );
  }
}
