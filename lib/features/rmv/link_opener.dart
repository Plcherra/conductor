import "package:flutter/foundation.dart";
import "package:url_launcher/url_launcher.dart";

import "link_opener_stub.dart"
    if (dart.library.js_interop) "link_opener_web.dart";

class LinkOpener {
  const LinkOpener();

  Future<bool> open(String url) async {
    if (kIsWeb) {
      return openOnWeb(url);
    }
    final uri = Uri.parse(url);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
