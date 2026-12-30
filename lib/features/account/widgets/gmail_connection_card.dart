import "package:material_ui/material_ui.dart";

import "../../../core/theme.dart";
import "../../../l10n/strings.dart";
import "../../../services/gmail_service.dart";
import "connection_card_shell.dart";

class GmailConnectionCard extends StatelessWidget {
  const GmailConnectionCard({
    super.key,
    required this.language,
    required this.gmail,
    required this.calendarConnected,
    required this.gmailGranted,
    required this.busy,
    required this.error,
    required this.queryController,
    required this.onRetry,
    required this.onSearch,
    required this.onExplain,
    required this.onConnect,
    required this.onDisconnect,
  });

  final String language;
  final GmailSnapshot gmail;
  final bool calendarConnected;
  final bool gmailGranted;
  final bool busy;
  final String? error;
  final TextEditingController queryController;
  final VoidCallback onRetry;
  final VoidCallback onSearch;
  final void Function(GmailMessage message) onExplain;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = l10nFor(language);
    final granted = gmailGranted || gmail.granted;
    return ConnectionCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Gmail",
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            granted
                ? l10n.gmailConnected
                : (gmail.connected || calendarConnected)
                    ? l10n.gmailNeedsScope
                    : l10n.gmailBody,
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          if (error != null) ...[
            const SizedBox(height: 8),
            Text(
              error!,
              style: TextStyle(color: ElpisColors.clay, height: 1.4),
            ),
            TextButton(
              onPressed: busy ? null : onRetry,
              child: Text(l10n.retry),
            ),
          ],
          if (granted) ...[
            const SizedBox(height: 12),
            TextField(
              controller: queryController,
              enabled: !busy,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => onSearch(),
              decoration: InputDecoration(
                hintText: l10n.gmailSearchHint,
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: busy ? null : onSearch,
                child: Text(l10n.gmailSearch),
              ),
            ),
            Text(
              l10n.gmailRecent,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: ElpisColors.sage,
              ),
            ),
            const SizedBox(height: 6),
            if (gmail.failed)
              const SizedBox.shrink()
            else if (gmail.messages.isEmpty)
              Text(l10n.gmailEmpty, style: const TextStyle(height: 1.4))
            else
              ...gmail.messages.map((message) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        message.subject,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                      Text(
                        message.from,
                        style: TextStyle(
                          color: ElpisColors.muted,
                          height: 1.35,
                        ),
                      ),
                      if (message.snippet.isNotEmpty)
                        Text(
                          message.snippet,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(height: 1.35),
                        ),
                      TextButton(
                        onPressed: () => onExplain(message),
                        child: Text(l10n.gmailExplain),
                      ),
                    ],
                  ),
                );
              }),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: busy ? null : (granted ? onDisconnect : onConnect),
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
            ),
            child: Text(
              granted
                  ? l10n.gmailDisconnect
                  : (gmail.connected || calendarConnected)
                      ? l10n.gmailAllow
                      : l10n.gmailConnect,
            ),
          ),
        ],
      ),
    );
  }
}
