/// Compile-time configuration.
///
/// Run against the local backend with:
/// `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8787`
///
/// Leave [apiBaseUrl] empty to use the in-app mock assistant.
class AppConfig {
  const AppConfig._();

  static const apiBaseUrl = String.fromEnvironment("API_BASE_URL");

  static bool get hasRemoteBackend => apiBaseUrl.trim().isNotEmpty;
}
