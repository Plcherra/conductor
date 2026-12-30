import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../core/theme.dart";
import "../services/local_keys.dart";

final themeControllerProvider =
    NotifierProvider<ThemeController, ElpisAppearance>(ThemeController.new);

class ThemeController extends Notifier<ElpisAppearance> {
  @override
  ElpisAppearance build() {
    Future<void>.microtask(_restore);
    return ElpisAppearance.system;
  }

  Future<void> _restore() async {
    final prefs = await SharedPreferences.getInstance();
    state = ElpisTheme.parse(prefs.getString(LocalKeys.theme));
  }

  Future<void> setAppearance(ElpisAppearance appearance) async {
    state = appearance;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(LocalKeys.theme, ElpisTheme.encode(appearance));
  }
}
