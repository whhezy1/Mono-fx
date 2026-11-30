import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MonoTokens {
  const MonoTokens({
    required this.bg,
    required this.panel,
    required this.line,
    required this.fg,
    required this.z300,
    required this.z400,
    required this.z500,
    required this.z600,
    required this.z700,
    required this.z800,
    required this.z900,
    required this.glow,
  });

  final Color bg;
  final Color panel;
  final Color line;
  final Color fg;
  final Color z300;
  final Color z400;
  final Color z500;
  final Color z600;
  final Color z700;
  final Color z800;
  final Color z900;
  final Color glow;

  static const dark = MonoTokens(
    bg: Color(0xFF000000),
    panel: Color(0xFF09090B),
    line: Color(0xFF27272A),
    fg: Color(0xFFFFFFFF),
    z300: Color(0xFFD4D4D8),
    z400: Color(0xFFA1A1AA),
    z500: Color(0xFF71717A),
    z600: Color(0xFF52525B),
    z700: Color(0xFF3F3F46),
    z800: Color(0xFF27272A),
    z900: Color(0xFF18181B),
    glow: Color(0x0FFFFFFF),
  );

  static const light = MonoTokens(
    bg: Color(0xFFFFFFFF),
    panel: Color(0xFFF4F4F5),
    line: Color(0xFFE4E4E7),
    fg: Color(0xFF000000),
    z300: Color(0xFF3F3F46),
    z400: Color(0xFF52525B),
    z500: Color(0xFF71717A),
    z600: Color(0xFFA1A1AA),
    z700: Color(0xFFD4D4D8),
    z800: Color(0xFFE4E4E7),
    z900: Color(0xFFF4F4F5),
    glow: Color(0x24000000),
  );
}

class MonoTheme {
  static ThemeData dark() => _build(MonoTokens.dark, Brightness.dark);
  static ThemeData light() => _build(MonoTokens.light, Brightness.light);

  static ThemeData _build(MonoTokens t, Brightness brightness) {
    final base = ThemeData(brightness: brightness, useMaterial3: true);
    final textTheme = GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
      bodyColor: t.fg,
      displayColor: t.fg,
    );
    final mono = GoogleFonts.ibmPlexMonoTextTheme(base.textTheme).apply(
      bodyColor: t.z400,
      displayColor: t.fg,
    );

    final scheme = ColorScheme(
      brightness: brightness,
      primary: t.fg,
      onPrimary: t.bg,
      secondary: t.z300,
      onSecondary: t.bg,
      error: t.fg,
      onError: t.bg,
      surface: t.bg,
      onSurface: t.fg,
      surfaceContainerLowest: t.bg,
      surfaceContainerLow: t.panel,
      surfaceContainer: t.panel,
      surfaceContainerHigh: t.z900,
      surfaceContainerHighest: t.z800,
      outline: t.line,
      outlineVariant: t.z800,
    );

    return base.copyWith(
      scaffoldBackgroundColor: t.bg,
      colorScheme: scheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: t.bg,
        foregroundColor: t.fg,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: t.line,
      dialogTheme: DialogThemeData(
        backgroundColor: t.bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: BorderSide(color: t.line),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: t.bg,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          side: BorderSide(color: t.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: t.panel,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: t.fg, width: 1.5),
        ),
        labelStyle: TextStyle(color: t.z500),
        hintStyle: TextStyle(color: t.z600),
      ),
      extensions: [MonoThemeExt(tokens: t, monoText: mono)],
    );
  }
}

class MonoThemeExt extends ThemeExtension<MonoThemeExt> {
  const MonoThemeExt({required this.tokens, required this.monoText});

  final MonoTokens tokens;
  final TextTheme monoText;

  @override
  MonoThemeExt copyWith({MonoTokens? tokens, TextTheme? monoText}) {
    return MonoThemeExt(tokens: tokens ?? this.tokens, monoText: monoText ?? this.monoText);
  }

  @override
  MonoThemeExt lerp(ThemeExtension<MonoThemeExt>? other, double t) {
    if (other is! MonoThemeExt) return this;
    return t < 0.5 ? this : other;
  }
}

extension MonoContext on BuildContext {
  MonoTokens get mono => Theme.of(this).extension<MonoThemeExt>()!.tokens;
  TextTheme get monoText => Theme.of(this).extension<MonoThemeExt>()!.monoText;
}
