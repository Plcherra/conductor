import "package:material_ui/material_ui.dart";

import "../features/rmv/link_opener.dart";
import "../l10n/strings.dart";
import "locale_config.dart";
import "theme.dart";

/// Opens the static marketing-site legal pages that live outside the Flutter app.
/// Paths are site-root absolute so they keep working when the app is served at /app/.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, required this.language});

  final String language;

  String _path(String page) {
    final code = LocaleConfig.normalize(language);
    if (code == "en") return "/$page";
    return "/$code/$page";
  }

  Future<void> _open(String page) async {
    await const LinkOpener().open(_path(page));
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = l10nFor(language);
    return Wrap(
      spacing: 8,
      children: [
        TextButton(
          onPressed: () => _open("privacy"),
          child: Text(
            l10n.privacy,
            style: TextStyle(color: ElpisColors.sage),
          ),
        ),
        TextButton(
          onPressed: () => _open("terms"),
          child: Text(
            l10n.terms,
            style: TextStyle(color: ElpisColors.sage),
          ),
        ),
      ],
    );
  }
}
