/// Compile-time configuration.
///
/// Run against the local backend with:
/// `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8787`
///
/// Leave [apiBaseUrl] empty to use the in-app mock assistant.
class AppConfig {
  const AppConfig._();

  static const apiBaseUrl = String.fromEnvironment("API_BASE_URL");

  static const supabaseUrl = String.fromEnvironment(
    "SUPABASE_URL",
    defaultValue: "https://pkowdlmebkayaapdcrnn.supabase.co",
  );

  static const supabasePublishableKey = String.fromEnvironment(
    "SUPABASE_PUBLISHABLE_KEY",
    defaultValue: "sb_publishable_RYUA-jnxN5fxOH8I1eRGlQ__gP3swN8",
  );

  static bool get hasRemoteBackend => apiBaseUrl.trim().isNotEmpty;

  static bool get hasSupabase =>
      supabaseUrl.trim().isNotEmpty && supabasePublishableKey.trim().isNotEmpty;
}
