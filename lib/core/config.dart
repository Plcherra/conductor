import "package:flutter/foundation.dart";

/// Compile-time configuration.
///
/// Run against the local backend with:
/// `flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8787`
///
/// Leave [apiBaseUrl] empty to use the in-app mock assistant.
///
/// Auth emails redirect to [authRedirectTo]. Override the production URL with
/// `--dart-define=APP_URL=http://localhost:43191/app/`. When [appUrl] is empty
/// and the page is on localhost, the current origin is used so local sign-up
/// confirmation returns to the running app.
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

  /// Production app URL used in auth emails. Empty means "detect localhost,
  /// otherwise use https://helloelpis.com/app/".
  static const appUrl = String.fromEnvironment(
    "APP_URL",
    defaultValue: "https://helloelpis.com/app/",
  );

  static const mobileAuthScheme = "com.helloelpis.app";
  static const mobileAuthHost = "login-callback";
  static const mobileAuthRedirect = "com.helloelpis.app://login-callback/";
  static const mobileAuthBounce = "https://helloelpis.com/auth/callback";

  static bool get hasRemoteBackend => apiBaseUrl.trim().isNotEmpty;

  static bool get hasSupabase =>
      supabaseUrl.trim().isNotEmpty && supabasePublishableKey.trim().isNotEmpty;

  static bool get isMobileNative =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.android);

  /// Redirect target for sign-up confirmation, magic links, and password reset.
  ///
  /// Pass [current] in tests. On a phone, omit it so the app uses the custom
  /// scheme. Web keeps `https://helloelpis.com/app/` and localhost origins.
  static String authRedirectTo([Uri? current]) {
    if (current == null && isMobileNative) {
      return mobileAuthRedirect;
    }
    final uri = current ?? Uri.base;
    final host = uri.host.toLowerCase();
    final local =
        (uri.scheme == "http" || uri.scheme == "https") &&
        (host == "localhost" || host == "127.0.0.1");
    if (local) {
      final path = uri.path.startsWith("/app") ? "/app/" : "/";
      return Uri(
        scheme: uri.scheme,
        host: uri.host,
        port: uri.hasPort ? uri.port : null,
        path: path,
      ).toString();
    }
    final configured = appUrl.trim();
    if (configured.isEmpty) return "https://helloelpis.com/app/";
    return configured.endsWith("/") ? configured : "$configured/";
  }

  /// Google Calendar OAuth returns here after the Edge Function callback.
  static String calendarReturnTo() {
    if (isMobileNative) return mobileAuthRedirect;
    return authRedirectTo();
  }
}
