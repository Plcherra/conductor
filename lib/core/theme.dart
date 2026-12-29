import "package:material_ui/material_ui.dart";

class ConductorColors {
  const ConductorColors._();

  static const ivory = Color(0xFFF6F1E8);
  static const paper = Color(0xFFFFFCF7);
  static const ink = Color(0xFF1C2B28);
  static const muted = Color(0xFF5C6B66);
  static const sage = Color(0xFF2F6F62);
  static const deep = Color(0xFF16352F);
  static const clay = Color(0xFFC46B4A);
  static const line = Color(0xFFE4D9C8);
  static const userBubble = Color(0xFF1F4A42);
  static const glow = Color(0xFF7BA89A);
}

class ConductorTheme {
  const ConductorTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ConductorColors.sage,
        brightness: Brightness.light,
        primary: ConductorColors.sage,
        surface: ConductorColors.ivory,
        onSurface: ConductorColors.ink,
      ),
      scaffoldBackgroundColor: ConductorColors.ivory,
    );

    return base.copyWith(
      textTheme: base.textTheme.apply(
        fontFamily: "Outfit",
        bodyColor: ConductorColors.ink,
        displayColor: ConductorColors.ink,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: ConductorColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? ConductorColors.deep : ConductorColors.muted,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? ConductorColors.sage : ConductorColors.muted,
          );
        }),
      ),
    );
  }
}
