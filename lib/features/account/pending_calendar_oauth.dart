import "dart:async";

import "package:material_ui/material_ui.dart";

import "../../services/app_deep_links.dart";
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
  StreamSubscription<Uri>? _links;

  @override
  void initState() {
    super.initState();
    _complete();
    _links = AppDeepLinks.instance.stream.listen((_) {
      _complete(showSpinner: false);
    });
  }

  @override
  void dispose() {
    _links?.cancel();
    super.dispose();
  }

  Future<void> _complete({bool showSpinner = true}) async {
    final params = {
      ...Uri.base.queryParameters,
      ...AppDeepLinks.instance.query,
    };
    final flag = params["calendar"];
    final ticket = params["ticket"];
    if (flag == "pending" && ticket != null && ticket.isNotEmpty) {
      try {
        await widget.calendarService.completeConnect(ticket);
      } catch (_) {
        // ConnectionsScreen still shows the localized connect error.
      }
    }
    if (flag == "pending" || flag == "error" || flag == "connected") {
      AppDeepLinks.instance.notifyCalendarReturn();
    }
    if (mounted && (showSpinner || !_ready)) {
      setState(() => _ready = true);
    }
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
