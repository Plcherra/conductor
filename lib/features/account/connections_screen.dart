import "dart:async";

import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/locale_formats.dart";
import "../../core/theme.dart";
import "../../features/account/service_session_screen.dart";
import "../../features/rmv/link_opener.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../plugins/connectable_catalog.dart";
import "../../services/app_deep_links.dart";
import "../../services/calendar_service.dart";
import "../../services/gmail_service.dart";
import "../../services/linked_account_store.dart";
import "../../services/service_session_store.dart";
import "../../services/sync_failure.dart";
import "../../state/chat_controller.dart";
import "../../state/shell_controller.dart";

class ConnectionsScreen extends ConsumerStatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.language,
    required this.stateCode,
    this.inShell = false,
    this.linkedAccountStore = const LinkedAccountStore(),
    this.calendarService = const CalendarService(),
    this.gmailService = const GmailService(),
  });

  final String language;
  final String stateCode;
  final bool inShell;
  final LinkedAccountStore linkedAccountStore;
  final CalendarService calendarService;
  final GmailService gmailService;

  @override
  ConsumerState<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends ConsumerState<ConnectionsScreen> {
  final _store = ServiceSessionStore();
  final _gmailQuery = TextEditingController();
  LinkedAccountStore get _linkedStore => widget.linkedAccountStore;
  Map<String, ServiceSession> _sessions = {};
  Set<String> _linked = {};
  CalendarSnapshot _calendar = const CalendarSnapshot(connected: false);
  GmailSnapshot _gmail = const GmailSnapshot(connected: false, granted: false);
  bool _ready = false;
  bool _calendarBusy = false;
  bool _gmailBusy = false;
  String? _syncError;
  String? _calendarError;
  String? _calendarNotice;
  String? _gmailError;
  Future<void> Function()? _retrySync;
  final _pendingLinked = <String, bool>{};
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
    if (oldWidget.language != widget.language && _syncError != null) {
      _restore();
    }
  }

  Future<void> _restore() async {
    final sessions = await _store.load();
    final linked = await _linkedStore.load();
    final flag = Uri.base.queryParameters["calendar"] ??
        AppDeepLinks.instance.query["calendar"];
    final calendar = await widget.calendarService.load();
    final gmail = await widget.gmailService.load(query: _gmailQuery.text);
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _linked = linked.ids;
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
      if (linked.syncFailed) {
        _syncError = _l10n.accountsSyncFailed;
        _retrySync = _restore;
      } else if (_pendingLinked.isEmpty) {
        _syncError = null;
        _retrySync = null;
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

  void _showLinkedSaveError() {
    setState(() {
      _syncError = _l10n.linkedSaveFailed;
      _retrySync = _retryPendingLinked;
    });
  }

  Future<void> _retryPendingLinked() async {
    final pending = Map<String, bool>.from(_pendingLinked);
    for (final entry in pending.entries) {
      await _setLinked(entry.key, entry.value);
    }
  }

  Future<void> _setLinked(String id, bool linked) async {
    try {
      await _linkedStore.setLinked(id, linked);
      if (!mounted) return;
      setState(() {
        if (linked) {
          _linked.add(id);
        } else {
          _linked.remove(id);
        }
        _pendingLinked.remove(id);
        if (_pendingLinked.isEmpty) {
          _syncError = null;
          _retrySync = null;
        }
      });
    } on SyncFailure {
      if (!mounted) return;
      setState(() {
        if (linked) {
          _linked.add(id);
        } else {
          _linked.remove(id);
        }
        _pendingLinked[id] = linked;
      });
      _showLinkedSaveError();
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
                if (_syncError != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _syncError!,
                          style: TextStyle(
                            color: ElpisColors.clay,
                            height: 1.4,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _retrySync == null
                            ? null
                            : () => _retrySync!(),
                        child: Text(l10n.retry),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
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
    if (account.id == "google-calendar") return _calendarCard();
    if (account.id == "gmail") return _gmailCard();
    final l10n = _l10n;
    final linked = _linked.contains(account.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ElpisColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ElpisColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              account.title,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              linked ? l10n.sampleConnected : account.body(widget.language),
              style: TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            if (linked) ...[
              const SizedBox(height: 8),
              Text(
                _sampleLine(account.id),
                style: const TextStyle(height: 1.4),
              ),
            ],
            const SizedBox(height: 12),
            if (account.canSampleConnect)
              FilledButton(
                onPressed: () => _setLinked(account.id, !linked),
                style: FilledButton.styleFrom(
                  backgroundColor: ElpisColors.sage,
                ),
                child: Text(linked ? l10n.removeSample : l10n.connectSample),
              )
            else
              Text(
                l10n.noRealConnectionYet,
                style: TextStyle(color: ElpisColors.muted),
              ),
          ],
        ),
      ),
    );
  }

  Widget _gmailCard() {
    final l10n = _l10n;
    final granted = _gmail.granted || _calendar.gmailGranted;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ElpisColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ElpisColors.line),
        ),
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
                  : (_gmail.connected || _calendar.connected)
                      ? l10n.gmailNeedsScope
                      : l10n.gmailBody,
              style: TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            if (_gmailError != null) ...[
              const SizedBox(height: 8),
              Text(
                _gmailError!,
                style: TextStyle(color: ElpisColors.clay, height: 1.4),
              ),
              TextButton(
                onPressed: _gmailBusy ? null : _restore,
                child: Text(l10n.retry),
              ),
            ],
            if (granted) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _gmailQuery,
                enabled: !_gmailBusy,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _searchGmail(),
                decoration: InputDecoration(
                  hintText: l10n.gmailSearchHint,
                  isDense: true,
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: _gmailBusy ? null : _searchGmail,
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
              if (_gmail.failed)
                const SizedBox.shrink()
              else if (_gmail.messages.isEmpty)
                Text(l10n.gmailEmpty, style: const TextStyle(height: 1.4))
              else
                ..._gmail.messages.map((message) {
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
                          onPressed: () => _explainEmail(message),
                          child: Text(l10n.gmailExplain),
                        ),
                      ],
                    ),
                  );
                }),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _calendarBusy || _gmailBusy
                  ? null
                  : (granted ? _disconnectCalendar : _connectGoogle),
              style: FilledButton.styleFrom(
                backgroundColor: ElpisColors.sage,
              ),
              child: Text(
                granted
                    ? l10n.gmailDisconnect
                    : (_gmail.connected || _calendar.connected)
                        ? l10n.gmailAllow
                        : l10n.gmailConnect,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _calendarCard() {
    final l10n = _l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ElpisColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ElpisColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Google Calendar",
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              _calendar.connected
                  ? l10n.calendarConnected
                  : l10n.calendarBody,
              style: TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            if (_calendarNotice != null) ...[
              const SizedBox(height: 8),
              Text(_calendarNotice!, style: TextStyle(height: 1.4)),
            ],
            if (_calendarError != null) ...[
              const SizedBox(height: 8),
              Text(
                _calendarError!,
                style: TextStyle(color: ElpisColors.clay, height: 1.4),
              ),
              TextButton(
                onPressed: _calendarBusy ? null : _restore,
                child: Text(l10n.retry),
              ),
            ],
            if (_calendar.connected) ...[
              const SizedBox(height: 8),
              Text(
                l10n.calendarUpcoming,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: ElpisColors.sage,
                ),
              ),
              const SizedBox(height: 6),
              if (_calendar.failed)
                const SizedBox.shrink()
              else if (_calendar.events.isEmpty)
                Text(l10n.calendarEmpty, style: const TextStyle(height: 1.4))
              else
                ..._calendar.events.map((event) {
                  final when = event.start == null
                      ? ""
                      : "${LocaleFormats.date(event.start!.toLocal(), widget.language)} ${LocaleFormats.time(event.start!.toLocal(), widget.language)}";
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
              onPressed: _calendarBusy
                  ? null
                  : (_calendar.connected
                        ? _disconnectCalendar
                        : _connectCalendar),
              style: FilledButton.styleFrom(
                backgroundColor: ElpisColors.sage,
              ),
              child: Text(
                _calendar.connected
                    ? l10n.calendarDisconnect
                    : l10n.calendarConnect,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _sampleLine(String id) {
    if (id == "google-calendar") return _l10n.sampleCalendar;
    return _l10n.sampleMail;
  }

  Widget _card(OfficialService service) {
    final l10n = _l10n;
    final status = _sessions[service.id]?.status ?? ServiceSession.idle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ElpisColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ElpisColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              service.title,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              _statusLabel(status, service),
              style: TextStyle(color: ElpisColors.muted, height: 1.4),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () async {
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
              style: FilledButton.styleFrom(
                backgroundColor: ElpisColors.sage,
              ),
              child: Text(l10n.start),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status, OfficialService service) {
    final l10n = _l10n;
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
}
