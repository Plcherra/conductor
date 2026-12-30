import "../l10n/strings.dart";

class ConnectableAccount {
  const ConnectableAccount({
    required this.id,
    required this.title,
    required this.bodyOf,
  });

  final String id;
  final String title;
  final String Function(AppLocalizations l10n) bodyOf;

  String body(String language) => bodyOf(l10nFor(language));
}

class ConnectableCatalog {
  const ConnectableCatalog._();

  static final all = <ConnectableAccount>[
    ConnectableAccount(
      id: "gmail",
      title: "Gmail",
      bodyOf: (l10n) => l10n.gmailBody,
    ),
    ConnectableAccount(
      id: "google-calendar",
      title: "Google Calendar",
      bodyOf: (l10n) => l10n.calendarBody,
    ),
    ConnectableAccount(
      id: "mychart-records",
      title: "MyChart",
      bodyOf: (l10n) => l10n.mychartRecordsBody,
    ),
    ConnectableAccount(
      id: "masshealth-records",
      title: "MassHealth",
      bodyOf: (l10n) => l10n.masshealthRecordsBody,
    ),
    ConnectableAccount(
      id: "icloud",
      title: "iCloud Mail",
      bodyOf: (l10n) => l10n.icloudBody,
    ),
  ];
}
