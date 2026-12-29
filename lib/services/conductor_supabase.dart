import "package:supabase_flutter/supabase_flutter.dart";

import "../core/config.dart";

class ConductorSupabase {
  const ConductorSupabase._();

  static bool _started = false;
  static bool _ready = false;

  static bool get ready => _ready;

  static SupabaseClient? get client {
    if (!_ready) return null;
    return Supabase.instance.client;
  }

  static String? get userId => client?.auth.currentUser?.id;

  static Future<void> start() async {
    if (_started || !AppConfig.hasSupabase) return;
    _started = true;
    try {
      await Supabase.initialize(
        url: AppConfig.supabaseUrl,
        publishableKey: AppConfig.supabasePublishableKey,
      );
      final auth = Supabase.instance.client.auth;
      if (auth.currentSession == null) {
        await auth.signInAnonymously();
      }
      _ready = auth.currentUser != null;
    } catch (_) {
      _ready = false;
    }
  }
}
