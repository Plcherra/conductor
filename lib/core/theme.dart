import "package:material_ui/material_ui.dart";

enum ElpisAppearance { system, light, dark, elpis }

enum ElpisLogoStyle { black, white, twoTone }

class ElpisPalette {
  const ElpisPalette({
    required this.ivory,
    required this.paper,
    required this.ink,
    required this.muted,
    required this.sage,
    required this.deep,
    required this.clay,
    required this.line,
    required this.userBubble,
    required this.onUserBubble,
    required this.glow,
    required this.logoStyle,
    required this.brightness,
  });

  final Color ivory;
  final Color paper;
  final Color ink;
  final Color muted;
  final Color sage;
  final Color deep;
  final Color clay;
  final Color line;
  final Color userBubble;
  final Color onUserBubble;
  final Color glow;
  final ElpisLogoStyle logoStyle;
  final Brightness brightness;

  static const light = ElpisPalette(
    ivory: Color(0xFFFFFFFF),
    paper: Color(0xFFF7F7F8),
    ink: Color(0xFF111111),
    muted: Color(0xFF5C5C5C),
    sage: Color(0xFF111111),
    deep: Color(0xFF111111),
    clay: Color(0xFF8A3B2A),
    line: Color(0xFFE5E5E7),
    userBubble: Color(0xFF111111),
    onUserBubble: Color(0xFFFFFFFF),
    glow: Color(0xFFCFE0DA),
    logoStyle: ElpisLogoStyle.black,
    brightness: Brightness.light,
  );

  static const dark = ElpisPalette(
    ivory: Color(0xFF111111),
    paper: Color(0xFF1C1C1E),
    ink: Color(0xFFF5F5F7),
    muted: Color(0xFFA1A1A6),
    sage: Color(0xFFF5F5F7),
    deep: Color(0xFFF5F5F7),
    clay: Color(0xFFFF8A7A),
    line: Color(0xFF2C2C2E),
    userBubble: Color(0xFF2C2C2E),
    onUserBubble: Color(0xFFF5F5F7),
    glow: Color(0xFF125E50),
    logoStyle: ElpisLogoStyle.white,
    brightness: Brightness.dark,
  );

  static const elpis = ElpisPalette(
    ivory: Color(0xFFFFFFFF),
    paper: Color(0xFFF4F7F6),
    ink: Color(0xFF111111),
    muted: Color(0xFF4F5F5A),
    sage: Color(0xFF125E50),
    deep: Color(0xFF111111),
    clay: Color(0xFF8A3B2A),
    line: Color(0xFFD7E3DF),
    userBubble: Color(0xFF125E50),
    onUserBubble: Color(0xFFFFFFFF),
    glow: Color(0xFFCFE0DA),
    logoStyle: ElpisLogoStyle.twoTone,
    brightness: Brightness.light,
  );
}

class ElpisPaletteScope extends InheritedWidget {
  const ElpisPaletteScope({
    super.key,
    required this.palette,
    required super.child,
  });

  final ElpisPalette palette;

  static ElpisPalette of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<ElpisPaletteScope>();
    return scope?.palette ?? ElpisColors.palette;
  }

  @override
  bool updateShouldNotify(covariant ElpisPaletteScope oldWidget) =>
      oldWidget.palette != palette;
}

class ElpisColors {
  const ElpisColors._();

  static ElpisPalette _palette = ElpisPalette.light;

  static void apply(ElpisPalette palette) => _palette = palette;

  /// Subscribe the current widget to appearance changes.
  static ElpisPalette depend(BuildContext context) {
    final palette = ElpisPaletteScope.of(context);
    apply(palette);
    return palette;
  }

  static ElpisPalette get palette => _palette;
  static Color get ivory => _palette.ivory;
  static Color get paper => _palette.paper;
  static Color get ink => _palette.ink;
  static Color get muted => _palette.muted;
  static Color get sage => _palette.sage;
  static Color get deep => _palette.deep;
  static Color get clay => _palette.clay;
  static Color get line => _palette.line;
  static Color get userBubble => _palette.userBubble;
  static Color get onUserBubble => _palette.onUserBubble;
  static Color get onAccent => _palette.brightness == Brightness.dark
      ? const Color(0xFF111111)
      : const Color(0xFFFFFFFF);
  static Color get glow => _palette.glow;
  static ElpisLogoStyle get logoStyle => _palette.logoStyle;
}

class ElpisTheme {
  const ElpisTheme._();

  static const radius = 12.0;
  static const fontFamily = "Inter";

  static ElpisAppearance parse(String? raw) {
    switch (raw) {
      case "light":
        return ElpisAppearance.light;
      case "dark":
        return ElpisAppearance.dark;
      case "elpis":
        return ElpisAppearance.elpis;
      default:
        return ElpisAppearance.system;
    }
  }

  static String encode(ElpisAppearance appearance) {
    switch (appearance) {
      case ElpisAppearance.light:
        return "light";
      case ElpisAppearance.dark:
        return "dark";
      case ElpisAppearance.elpis:
        return "elpis";
      case ElpisAppearance.system:
        return "system";
    }
  }

  static ElpisPalette resolve(ElpisAppearance appearance, Brightness platform) {
    switch (appearance) {
      case ElpisAppearance.light:
        return ElpisPalette.light;
      case ElpisAppearance.dark:
        return ElpisPalette.dark;
      case ElpisAppearance.elpis:
        return ElpisPalette.elpis;
      case ElpisAppearance.system:
        return platform == Brightness.dark
            ? ElpisPalette.dark
            : ElpisPalette.light;
    }
  }

  static ThemeMode themeMode(ElpisAppearance appearance) {
    switch (appearance) {
      case ElpisAppearance.dark:
        return ThemeMode.dark;
      case ElpisAppearance.system:
        return ThemeMode.system;
      case ElpisAppearance.light:
      case ElpisAppearance.elpis:
        return ThemeMode.light;
    }
  }

  static ThemeData light() => _build(ElpisPalette.light);

  static ThemeData dark() => _build(ElpisPalette.dark);

  static ThemeData elpis() => _build(ElpisPalette.elpis);

  static ThemeData forPalette(ElpisPalette palette) => _build(palette);

  static ThemeData _build(ElpisPalette palette) {
    final scheme = ColorScheme(
      brightness: palette.brightness,
      primary: palette.sage,
      onPrimary: palette.brightness == Brightness.dark
          ? const Color(0xFF111111)
          : const Color(0xFFFFFFFF),
      secondary: palette.sage,
      onSecondary: palette.brightness == Brightness.dark
          ? const Color(0xFF111111)
          : const Color(0xFFFFFFFF),
      error: palette.clay,
      onError: const Color(0xFFFFFFFF),
      surface: palette.ivory,
      onSurface: palette.ink,
    );

    final radius = BorderRadius.circular(ElpisTheme.radius);
    final base = ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.ivory,
      fontFamily: fontFamily,
      splashFactory: InkRipple.splashFactory,
    );

    final text = base.textTheme.apply(
      fontFamily: fontFamily,
      bodyColor: palette.ink,
      displayColor: palette.ink,
    );

    return base.copyWith(
      textTheme: text.copyWith(
        headlineLarge: text.headlineLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.15,
        ),
        headlineMedium: text.headlineMedium?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.4,
        ),
        titleLarge: text.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          letterSpacing: -0.3,
        ),
        bodyLarge: text.bodyLarge?.copyWith(height: 1.45, fontSize: 16),
        bodyMedium: text.bodyMedium?.copyWith(height: 1.45, fontSize: 15),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.ivory,
        foregroundColor: palette.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          color: palette.ink,
        ),
      ),
      dividerColor: palette.line,
      cardTheme: CardThemeData(
        color: palette.paper,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: palette.line),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.paper,
        border: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: palette.sage, width: 1.4),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: palette.sage,
          foregroundColor: scheme.onPrimary,
          minimumSize: const Size(44, 44),
          shape: RoundedRectangleBorder(borderRadius: radius),
          textStyle: const TextStyle(
            fontFamily: fontFamily,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: palette.ink,
          minimumSize: const Size(44, 44),
          side: BorderSide(color: palette.line),
          shape: RoundedRectangleBorder(borderRadius: radius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.sage,
          minimumSize: const Size(44, 44),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        backgroundColor: palette.ivory,
        indicatorColor: palette.sage.withValues(alpha: 0.12),
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: fontFamily,
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? palette.ink : palette.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? palette.ink : palette.muted,
          );
        }),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.ink,
        contentTextStyle: TextStyle(
          fontFamily: fontFamily,
          color: palette.ivory,
        ),
      ),
    );
  }
}
