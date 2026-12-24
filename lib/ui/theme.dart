import 'package:flutter/material.dart';

const teal = Color(0xff006b61);
const menuItemHeight = 45.0;
const titleStyle = TextStyle(
    fontFamily: 'PuHui',
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 1.4,
    letterSpacing: 0.1);

ThemeData davTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  final scheme =
      ColorScheme.fromSeed(seedColor: teal, brightness: brightness).copyWith(
    primary: dark ? const Color(0xff83e3d4) : teal,
    onPrimary: dark ? const Color(0xff07342e) : Colors.white,
    surface: dark ? const Color(0xff1e302f) : const Color(0xfff5fbf9),
    onSurface: dark ? const Color(0xfff0f6f4) : const Color(0xff1d1b20),
    onSurfaceVariant: dark ? const Color(0xffbfcfcb) : const Color(0xff404b48),
    outlineVariant: dark ? const Color(0xff354b47) : const Color(0xffd5ddda),
    surfaceContainerHighest:
        dark ? const Color(0xff112321) : const Color(0xffe7eeeb),
  );
  OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(12), borderSide: side);

  return ThemeData(
    useMaterial3: true,
    visualDensity: VisualDensity.standard,
    colorScheme: scheme,
    fontFamily: 'PuHui',
    scaffoldBackgroundColor:
        dark ? const Color(0xff112220) : const Color(0xffeaf5f2),
    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    listTileTheme: const ListTileThemeData(
      mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.basic),
    ),
    switchTheme: const SwitchThemeData(
      mouseCursor: WidgetStatePropertyAll(SystemMouseCursors.basic),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: scheme.surfaceContainerHighest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
      isDense: true,
      hintStyle: TextStyle(
          fontFamily: 'PuHui',
          color: scheme.onSurfaceVariant.withAlpha(180),
          fontSize: 13),
      border: border(BorderSide.none),
      focusedBorder: border(BorderSide(color: scheme.primary, width: 1.5)),
      errorBorder: border(BorderSide(color: scheme.error)),
    ),
    textButtonTheme: const TextButtonThemeData(
        style: ButtonStyle(textStyle: WidgetStatePropertyAll(titleStyle))),
    filledButtonTheme: const FilledButtonThemeData(
        style: ButtonStyle(textStyle: WidgetStatePropertyAll(titleStyle))),
    snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating, width: 320),
  );
}
