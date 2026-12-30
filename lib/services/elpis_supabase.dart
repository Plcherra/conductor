import "package:shared_preferences/shared_preferences.dart";
import "package:supabase_flutter/supabase_flutter.dart";

import "../core/config.dart";

class ElpisSupabase {
  const ElpisSupabase._();

  static bool _started = false;
  static bool _initialized = false;
  static bool passwordRecoveryRedirect = false;

  static bool get initialized => _initialized;

  static bool get ready => _initialized && userId != null;

  static SupabaseClient? get client {
    if (!_initialized) return null;
    return Supabase.instance.client;
  }

  static User? get user => client?.auth.currentUser;

  static String? get userId => user?.id;

  static String? get email => user?.email;

  static Future<void> start() async {
    if (_started || !AppConfig.hasSupabase) return;
    _started = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      final verifier = prefs.getString("supabase.auth.token-code-verifier");
      passwordRecoveryRedirect =
          verifier != null && verifier.endsWith("/PASSWORD_RECOVERY");
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabasePublishableKey,
      );
      _initialized = true;
    } catch (_) {
      _initialized = false;
    }
  }

  static String localKey(String base) {
    final id = userId;
    if (id == null || id.isEmpty) return base;
    return "$base.$id";
  }

  static Future<void> claimLocalKeys(List<String> bases) async {
    final id = userId;
    if (id == null || id.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    for (final base in bases) {
      final scoped = "$base.$id";
      if (prefs.containsKey(scoped) || !prefs.containsKey(base)) continue;
      final value = prefs.get(base);
      if (value is String) {
        await prefs.setString(scoped, value);
      } else if (value is List<String>) {
        await prefs.setStringList(scoped, value);
      }
      await prefs.remove(base);
    }
  }
}
