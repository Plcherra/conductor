import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/service_session_screen.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../l10n/strings.dart";
import "../../plugins/connectable_catalog.dart";
import "../../services/linked_account_store.dart";
import "../../services/service_session_store.dart";
import "../../services/sync_failure.dart";

class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.language,
    required this.stateCode,
    this.inShell = false,
    this.linkedAccountStore = const LinkedAccountStore(),
  });

  final String language;
  final String stateCode;
  final bool inShell;
  final LinkedAccountStore linkedAccountStore;

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen> {
  final _store = ServiceSessionStore();
  LinkedAccountStore get _linkedStore => widget.linkedAccountStore;
  Map<String, ServiceSession> _sessions = {};
  Set<String> _linked = {};
  bool _ready = false;
  String? _syncError;
  Future<void> Function()? _retrySync;
  final _pendingLinked = <String, bool>{};

  AppLocalizations get _l10n => l10nFor(widget.language);

  @override
  void initState() {
    super.initState();
    _restore();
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
    if (!mounted) return;
    setState(() {
      _sessions = sessions;
      _linked = linked.ids;
      _ready = true;
      if (linked.syncFailed) {
        _syncError = _l10n.accountsSyncFailed;
        _retrySync = _restore;
      } else if (_pendingLinked.isEmpty) {
        _syncError = null;
        _retrySync = null;
      }
    });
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
    final l10n = _l10n;
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.inShell,
        title: Text(l10n.accountsAndConnections),
      ),
      body: !_ready
          ? const Center(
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
                          style: const TextStyle(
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
                  style: const TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 18),
                Text(
                  l10n.canConnect,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ElpisColors.sage,
                  ),
                ),
                const SizedBox(height: 10),
                ...ConnectableCatalog.all.map(_connectCard),
                const SizedBox(height: 12),
                Text(
                  l10n.officialSites,
                  style: const TextStyle(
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
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              linked ? l10n.sampleConnected : account.body(widget.language),
              style: const TextStyle(color: ElpisColors.muted, height: 1.4),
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
                style: const TextStyle(color: ElpisColors.muted),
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
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              _statusLabel(status, service),
              style: const TextStyle(color: ElpisColors.muted, height: 1.4),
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
