import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";
import "../../../l10n/strings.dart";
import "../../../services/service_session_store.dart";
import "../service_session_screen.dart";
import "connection_card_shell.dart";

class OfficialServiceCard extends StatelessWidget {
  const OfficialServiceCard({
    super.key,
    required this.language,
    required this.service,
    required this.status,
    required this.onStart,
  });

  final String language;
  final OfficialService service;
  final String status;
  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = l10nFor(language);
    return ConnectionCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            service.title,
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            officialServiceStatusLabel(language, status, service),
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: onStart,
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
            ),
            child: Text(l10n.start),
          ),
        ],
      ),
    );
  }
}

String officialServiceStatusLabel(
  String language,
  String status,
  OfficialService service,
) {
  final l10n = l10nFor(language);
  if (service.kind == "uscis") {
    switch (status) {
      case ServiceSession.opened:
        return l10n.uscisOpened;
      case ServiceSession.signedIn:
        return l10n.uscisChecked;
      case ServiceSession.blocked:
        return l10n.uscisBlocked;
      default:
        return l10n.uscisIdle;
    }
  }
  switch (status) {
    case ServiceSession.opened:
      return l10n.loginOpened;
    case ServiceSession.signedIn:
      return l10n.loginSignedIn;
    case ServiceSession.blocked:
      return l10n.loginBlocked;
    case ServiceSession.noAccount:
      return l10n.loginNoAccount;
    default:
      return l10n.loginIdle;
  }
}
