import "package:web/web.dart" as web;

bool openOnWeb(String url) {
  if (url.startsWith("tel:")) {
    web.window.location.href = url;
    return true;
  }
  web.window.open(url, "_blank");
  return true;
}
