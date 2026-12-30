import "package:material_ui/material_ui.dart";

import "../../../core/locale_formats.dart";
import "../../../core/theme.dart";
import "../../../l10n/strings.dart";
import "../../../services/calendar_service.dart";
import "connection_card_shell.dart";

class CalendarConnectionCard extends StatelessWidget {
  const CalendarConnectionCard({
    super.key,
    required this.language,
    required this.calendar,
    required this.busy,
    required this.notice,
    required this.error,
    required this.onRetry,
    required this.onConnect,
    required this.onDisconnect,
  });

  final String language;
  final CalendarSnapshot calendar;
  final bool busy;
  final String? notice;
  final String? error;
  final VoidCallback onRetry;
  final VoidCallback onConnect;
  final VoidCallback onDisconnect;

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = l10nFor(language);
    return ConnectionCardShell(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Google Calendar",
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: 4),
          Text(
            calendar.connected ? l10n.calendarConnected : l10n.calendarBody,
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          if (notice != null) ...[
            const SizedBox(height: 8),
            Text(notice!, style: TextStyle(height: 1.4)),
          ],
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
          if (calendar.connected) ...[
            const SizedBox(height: 8),
            Text(
              l10n.calendarUpcoming,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: ElpisColors.sage,
              ),
            ),
            const SizedBox(height: 6),
            if (calendar.failed)
              const SizedBox.shrink()
            else if (calendar.events.isEmpty)
              Text(l10n.calendarEmpty, style: const TextStyle(height: 1.4))
            else
              ...calendar.events.map((event) {
                final when = event.start == null
                    ? ""
                    : "${LocaleFormats.date(event.start!.toLocal(), language)} ${LocaleFormats.time(event.start!.toLocal(), language)}";
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    when.isEmpty ? event.summary : "$when · ${event.summary}",
                    style: const TextStyle(height: 1.4),
                  ),
                );
              }),
          ],
          const SizedBox(height: 12),
          FilledButton(
            onPressed: busy
                ? null
                : (calendar.connected ? onDisconnect : onConnect),
            style: FilledButton.styleFrom(
              backgroundColor: ElpisColors.sage,
            ),
            child: Text(
              calendar.connected
                  ? l10n.calendarDisconnect
                  : l10n.calendarConnect,
            ),
          ),
        ],
      ),
    );
  }
}
