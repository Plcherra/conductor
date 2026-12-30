import "package:material_ui/material_ui.dart";

import "../../services/calendar_service.dart";

/// Finishes a pending Google Calendar OAuth return on every layout.
/// Desktop AppShell shows only ChatScreen, so ConnectionsScreen may not mount.
class PendingCalendarOauth extends StatefulWidget {
  const PendingCalendarOauth({
    super.key,
    required this.child,
    this.calendarService = const CalendarService(),
  });

  final Widget child;
  final CalendarService calendarService;

  @override
  State<PendingCalendarOauth> createState() => _PendingCalendarOauthState();
}

class _PendingCalendarOauthState extends State<PendingCalendarOauth> {
  var _ready = false;

  @override
  void initState() {
    super.initState();
    _complete();
  }

  Future<void> _complete() async {
    final flag = Uri.base.queryParameters["calendar"];
    final ticket = Uri.base.queryParameters["ticket"];
    if (flag == "pending" && ticket != null && ticket.isNotEmpty) {
      try {
        await widget.calendarService.completeConnect(ticket);
      } catch (_) {
        // ConnectionsScreen still shows the localized connect error.
      }
    }
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    if (!_ready) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return widget.child;
  }
}
