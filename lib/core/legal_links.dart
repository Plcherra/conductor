import "package:material_ui/material_ui.dart";

import "../features/rmv/link_opener.dart";
import "theme.dart";

/// Opens the static marketing-site legal pages that live outside the Flutter app.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, required this.language});

  final String language;

  String _path(String page) {
    if (language == "es") return "/es/$page";
    if (language == "en") return "/$page";
    return "/pt/$page";
  }

  String get _privacyLabel {
    if (language == "es") return "Privacidad";
    if (language == "en") return "Privacy";
    return "Privacidade";
  }

  String get _termsLabel {
    if (language == "es") return "Términos";
    if (language == "en") return "Terms";
    return "Termos";
  }

  Future<void> _open(String page) async {
    await const LinkOpener().open(_path(page));
  }

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        TextButton(
          onPressed: () => _open("privacy"),
          child: Text(
            _privacyLabel,
            style: const TextStyle(color: ElpisColors.sage),
          ),
        ),
        TextButton(
          onPressed: () => _open("terms"),
          child: Text(
            _termsLabel,
            style: const TextStyle(color: ElpisColors.sage),
          ),
        ),
      ],
    );
  }
}
