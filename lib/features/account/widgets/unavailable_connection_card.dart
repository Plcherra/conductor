import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";
import "../../../l10n/strings.dart";
import "../../../plugins/connectable_catalog.dart";
import "connection_card_shell.dart";

class UnavailableConnectionCard extends StatelessWidget {
  const UnavailableConnectionCard({
    super.key,
    required this.account,
    required this.language,
    required this.statusLabel,
  });

  final ConnectableAccount account;
  final String language;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    return ConnectionCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            account.title,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            account.body(language),
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          Text(
            statusLabel,
            style: TextStyle(color: ElpisColors.muted),
          ),
        ],
      ),
    );
  }
}

class ComingSoonConnectionCard extends StatelessWidget {
  const ComingSoonConnectionCard({
    super.key,
    required this.account,
    required this.language,
  });

  final ConnectableAccount account;
  final String language;

  @override
  Widget build(BuildContext context) {
    return UnavailableConnectionCard(
      account: account,
      language: language,
      statusLabel: l10nFor(language).comingSoon,
    );
  }
}
