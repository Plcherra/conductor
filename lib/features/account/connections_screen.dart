import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/service_session_screen.dart";
import "../../features/rmv/link_opener.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../plugins/connectable_catalog.dart";
import "../../services/app_deep_links.dart";
import "../../services/calendar_service.dart";
import "../../services/gmail_service.dart";
import "../../services/service_session_store.dart";
import "../../state/chat_controller.dart";
import "../../state/shell_controller.dart";
import "widgets/calendar_connection_card.dart";
import "widgets/gmail_connection_card.dart";
import "widgets/official_service_card.dart";
import "widgets/unavailable_connection_card.dart";

class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.language,
    required this.stateCode,
    this.inShell = false,
    this.calendarService = const CalendarService(),
    this.gmailService = const GmailService(),
  });

  final String language;
  final String stateCode;
  final bool inShell;
  final CalendarService calendarService;
  final GmailService gmailService;

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  final _store = ServiceSessionStore();
  final _gmailQuery = TextEditingController();
  Map<String, ServiceSession> _sessions = {};
  CalendarSnapshot _calendar = const CalendarSnapshot(connected: false);
  GmailSnapshot _gmail = const GmailSnapshot(connected: false, granted: false);
  bool _ready = false;
  bool _calendarBusy = false;
  bool _gmailBusy = false;
  String? _calendarError;
  String? _calendarNotice;
  String? _gmailError;
  StreamSubscription<void>? _calendarReturns;

  AppLocalizations get _l10n => l10nFor(widget.language);

  @override
  void initState() {
    super.initState();
    _restore();
    _calendarReturns = AppDeepLinks.instance.calendarReturns.listen((_) {
      _restore();
    });
  }

  @override
  void dispose() {
    _calendarReturns?.cancel();
    _gmailQuery.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant ConnectionsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.language != widget.language) {
      _restore();
    }
  }

  Future<void> _restore() async {
    final sessions = await _store.load();
    final flag = Uri.base.queryParameters["calendar"] ??
        AppDeepLinks.instance.query["calendar"];
    final calendar = await widget.calendarService.load();
    final gmail = await widget.gmailService.load(query: _gmailQuery.text);
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _calendar = calendar;
      _gmail = gmail;
      _ready = true;
      if (gmail.failed) {
        _gmailError = _l10n.gmailLoadFailed;
      } else {
        _gmailError = null;
      }
      if (flag == "connected" || (flag == "pending" && calendar.connected)) {
        _calendarNotice = _l10n.calendarConnected;
        _calendarError = null;
      } else if (flag == "error" || (flag == "pending" && !calendar.connected)) {
        _calendarError = _l10n.calendarConnectFailed;
      } else if (calendar.failed) {
        _calendarError = _l10n.calendarLoadFailed;
      } else {
        _calendarError = null;
      }
    });
  }

  Future<void> _connectCalendar() async {
    setState(() {
      _calendarBusy = true;
      _calendarError = null;
    });
    try {
      final url = await widget.calendarService.startConnect();
      final opened = await const LinkOpener().open(url, sameTab: true);
      if (!opened && mounted) {
        setState(() => _calendarError = _l10n.calendarConnectFailed);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _calendarError = _l10n.calendarConnectFailed);
      }
    } finally {
      if (mounted) setState(() => _calendarBusy = false);
    }
  }

  Future<void> _disconnectCalendar() async {
    setState(() {
      _calendarBusy = true;
      _calendarError = null;
    });
    try {
      await widget.calendarService.disconnect();
      if (!mounted) return;
      setState(() {
        _calendar = const CalendarSnapshot(connected: false);
        _gmail = const GmailSnapshot(connected: false, granted: false);
        _calendarNotice = _l10n.calendarDisconnected;
        _gmailError = null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _calendarError = _l10n.calendarConnectFailed);
      }
    } finally {
      if (mounted) setState(() => _calendarBusy = false);
    }
  }

  Future<void> _connectGoogle() => _connectCalendar();

  Future<void> _searchGmail() async {
    setState(() {
      _gmailBusy = true;
      _gmailError = null;
    });
    try {
      final gmail = await widget.gmailService.load(query: _gmailQuery.text);
      if (!mounted) return;
      setState(() {
        _gmail = gmail;
        _gmailError = gmail.failed ? _l10n.gmailLoadFailed : null;
      });
    } catch (_) {
      if (mounted) setState(() => _gmailError = _l10n.gmailLoadFailed);
    } finally {
      if (mounted) setState(() => _gmailBusy = false);
    }
  }

  Future<void> _explainEmail(GmailMessage message) async {
    final prompt = _l10n.gmailExplainPrompt(message.subject);
    try {
      final chat = ref.read(chatControllerProvider.notifier);
      await chat.startNewChat();
      if (!mounted) return;
      if (widget.inShell) {
        ref.read(shellTabProvider.notifier).open(ShellTabController.chat);
      } else if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
      await chat.send(prompt, gmailMessageId: message.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_l10n.errorRetry)),
      );
    }
  }

  List<OfficialService> get _services {
    final state = StateDmvs.byCode(widget.stateCode);
    return [
      OfficialService(
        id: "license",
        title: widget.stateCode == "MA" ? "myRMV" : (state?.agency ?? "DMV"),
        url: widget.stateCode == "MA"
            ? "https://www.mass.gov/myrmv"
            : (state?.url ?? StateDmvs.usaGovDirectory),
        kind: widget.stateCode == "MA" ? "rmv" : "dmv",
        stateCode: widget.stateCode,
      ),
      if (widget.stateCode == "MA")
        const OfficialService(
          id: "masshealth",
          title: "MassHealth",
          url: "https://www.mahix.org",
          kind: "masshealth",
        ),
      const OfficialService(
        id: "mychart",
        title: "MyChart",
        url: "https://www.mychart.org/l/en-us/login/",
        kind: "mychart",
      ),
      const OfficialService(
        id: "uscis",
        title: "USCIS Case Status",
        url: "https://egov.uscis.gov/casestatus/landing.do",
        kind: "uscis",
      ),
      const OfficialService(
        id: "ssa",
        title: "my Social Security",
        url: "https://www.ssa.gov/myaccount/",
        kind: "ssa",
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = _l10n;
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.inShell,
        title: Text(l10n.accountsAndConnections),
      ),
      body: !_ready
          ? Center(
              child: CircularProgressIndicator(color: ElpisColors.sage),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text(
                  l10n.connectionsIntro,
                  style: TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.canConnect,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ElpisColors.sage,
                  ),
                ),
                const SizedBox(height: 10),
                ...ConnectableCatalog.all.map(_connectCard),
                const SizedBox(height: 12),
                Text(
                  l10n.officialSites,
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ElpisColors.sage,
                  ),
                ),
                const SizedBox(height: 10),
                ..._services.map(_card),
              ],
            ),
    );
  }

  Widget _connectCard(ConnectableAccount account) {
    if (account.id == "google-calendar") {
      return CalendarConnectionCard(
        language: widget.language,
        calendar: _calendar,
        busy: _calendarBusy,
        notice: _calendarNotice,
        error: _calendarError,
        onRetry: _restore,
        onConnect: _connectCalendar,
        onDisconnect: _disconnectCalendar,
      );
    }
    if (account.id == "gmail") {
      return GmailConnectionCard(
        language: widget.language,
        gmail: _gmail,
        calendarConnected: _calendar.connected,
        gmailGranted: _gmail.granted || _calendar.gmailGranted,
        busy: _calendarBusy || _gmailBusy,
        error: _gmailError,
        queryController: _gmailQuery,
        onRetry: _restore,
        onSearch: _searchGmail,
        onExplain: _explainEmail,
        onConnect: _connectGoogle,
        onDisconnect: _disconnectCalendar,
      );
    }
    return UnavailableConnectionCard(
      account: account,
      language: widget.language,
      statusLabel: _l10n.noRealConnectionYet,
    );
  }

  Widget _card(OfficialService service) {
    final status = _sessions[service.id]?.status ?? ServiceSession.idle;
    return OfficialServiceCard(
      language: widget.language,
      service: service,
      status: status,
      onStart: () async {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => ServiceSessionScreen(
              language: widget.language,
              service: service,
            ),
          ),
        );
        await _restore();
      },
    );
  }
}
