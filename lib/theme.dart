import 'package:flutter/material.dart';

/// Safety amber, the colour of rack labels. The only accent in the app.
const amber = Color(0xFFF2B233);
const onAmber = Color(0xFF1F1A0F);

const tabular = [FontFeature.tabularFigures()];

ThemeData appTheme(Brightness brightness) {
  final dark = brightness == Brightness.dark;
  Color pick(int light, int darkValue) => Color(dark ? darkValue : light);

  final ink = pick(0xFF17191C, 0xFFECEDEF);
  final muted = pick(0xFF5C626A, 0xFF9BA1A9);
  final page = pick(0xFFF3F4F5, 0xFF121315);
  final card = pick(0xFFFFFFFF, 0xFF1B1D20);
  final sunk = pick(0xFFE9EAEC, 0xFF26292D);
  final line = ink.withValues(alpha: 0.10);

  final scheme = ColorScheme.fromSeed(seedColor: amber, brightness: brightness)
      .copyWith(
        // Amber on white is too faint for text, so light mode inks in graphite.
        primary: dark ? amber : ink,
        onPrimary: dark ? onAmber : Colors.white,
        primaryContainer: amber,
        onPrimaryContainer: onAmber,
        secondaryContainer: sunk,
        onSecondaryContainer: ink,
        surface: page,
        onSurface: ink,
        onSurfaceVariant: muted,
        surfaceContainerLowest: card,
        surfaceContainerLow: card,
        surfaceContainer: card,
        surfaceContainerHigh: card,
        surfaceContainerHighest: sunk,
        outline: pick(0xFF8A9099, 0xFF6C727A),
        outlineVariant: line,
        surfaceTint: Colors.transparent,
      );

  final control = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(10),
  );
  const buttonSize = Size(64, 48);
  OutlineInputBorder field(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );

  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: page,
    appBarTheme: AppBarTheme(
      backgroundColor: page,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: card,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: line),
      ),
    ),
    dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: card,
      border: field(line),
      enabledBorder: field(line),
      focusedBorder: field(scheme.primary, 2),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: amber,
        foregroundColor: onAmber,
        minimumSize: buttonSize,
        shape: control,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: buttonSize,
        side: BorderSide(color: line),
        shape: control,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: amber,
      foregroundColor: onAmber,
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: card,
      indicatorColor: sunk,
      height: 68,
    ),
  );
}
