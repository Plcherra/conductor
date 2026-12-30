import "package:web/web.dart" as web;

bool openOnWeb(String url, {bool sameTab = false}) {
  if (url.startsWith("tel:") || sameTab) {
    web.window.location.href = url;
    return true;
  }
  web.window.open(url, "_blank");
  return true;
}
