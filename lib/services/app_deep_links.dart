import "dart:async";

import "package:app_links/app_links.dart";
import "package:flutter/foundation.dart";

import "auth_callback.dart";

/// Incoming auth and calendar URLs on iOS and Android.
class AppDeepLinks {
  AppDeepLinks._();

  static final AppDeepLinks instance = AppDeepLinks._();

  final _controller = StreamController<Uri>.broadcast();
  final _calendarReturns = StreamController<void>.broadcast();
  StreamSubscription<Uri>? _subscription;
  Uri? latest;
  var _started = false;

  Stream<Uri> get stream => _controller.stream;

  Stream<void> get calendarReturns => _calendarReturns.stream;

  void notifyCalendarReturn() {
    if (!_calendarReturns.isClosed) _calendarReturns.add(null);
  }

  Future<void> start() async {
    if (_started || kIsWeb) return;
    _started = true;
    final links = AppLinks();
    try {
      final initial = await links.getInitialLink();
      if (initial != null) handle(initial);
    } catch (_) {}
    _subscription = links.uriLinkStream.listen(handle, onError: (_) {});
  }

  void handle(Uri uri) {
    latest = uri;
    AuthCallback.capture(uri);
    if (!_controller.isClosed) _controller.add(uri);
  }

  Map<String, String> get query {
    final uri = latest;
    if (uri == null) return const {};
    return {
      ...uri.queryParameters,
      ..._fragmentParameters(uri.fragment),
    };
  }

  void dispose() {
    _subscription?.cancel();
  }

  static Map<String, String> _fragmentParameters(String fragment) {
    if (fragment.isEmpty) return const {};
    try {
      return Uri.splitQueryString(fragment);
    } catch (_) {
      return const {};
    }
  }
}
