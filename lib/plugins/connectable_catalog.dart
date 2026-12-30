import "../l10n/strings.dart";

class ConnectableAccount {
  const ConnectableAccount({
    required this.id,
    required this.title,
    required this.bodyOf,
    required this.canSampleConnect,
  });

  final String id;
  final String title;
  final String Function(AppLocalizations l10n) bodyOf;
  final bool canSampleConnect;

  String body(String language) => bodyOf(l10nFor(language));
}

class ConnectableCatalog {
  const ConnectableCatalog._();

  static final all = <ConnectableAccount>[
    ConnectableAccount(
      id: "gmail",
      title: "Gmail",
      bodyOf: (l10n) => l10n.gmailBody,
      canSampleConnect: false,
    ),
    ConnectableAccount(
      id: "outlook",
      title: "Outlook",
      bodyOf: (l10n) => l10n.outlookBody,
      canSampleConnect: true,
    ),
    ConnectableAccount(
      id: "yahoo",
      title: "Yahoo Mail",
      bodyOf: (l10n) => l10n.yahooBody,
      canSampleConnect: true,
    ),
    ConnectableAccount(
      id: "google-calendar",
      title: "Google Calendar",
      bodyOf: (l10n) => l10n.calendarBody,
      canSampleConnect: false,
    ),
    ConnectableAccount(
      id: "mychart-records",
      title: "MyChart",
      bodyOf: (l10n) => l10n.mychartRecordsBody,
      canSampleConnect: false,
    ),
    ConnectableAccount(
      id: "masshealth-records",
      title: "MassHealth",
      bodyOf: (l10n) => l10n.masshealthRecordsBody,
      canSampleConnect: false,
    ),
    ConnectableAccount(
      id: "icloud",
      title: "iCloud Mail",
      bodyOf: (l10n) => l10n.icloudBody,
      canSampleConnect: false,
    ),
  ];
}
