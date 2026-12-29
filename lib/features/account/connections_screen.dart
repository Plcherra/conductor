import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/service_session_screen.dart";
import "../../features/tasks/state_dmvs.dart";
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

  bool get _es => widget.language == "es";

  @override
  void initState() {
    super.initState();
    _restore();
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
        _syncError = _es
            ? "No se pudieron sincronizar las cuentas. Inténtalo de nuevo."
            : "Não foi possível sincronizar as contas. Tente de novo.";
        _retrySync = _restore;
      } else if (_pendingLinked.isEmpty) {
        _syncError = null;
        _retrySync = null;
      }
    });
  }

  void _showLinkedSaveError() {
    setState(() {
      _syncError = _es
          ? "No se pudo guardar la cuenta conectada. Inténtalo de nuevo."
          : "Não foi possível salvar a conta conectada. Tente de novo.";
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
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(
        automaticallyImplyLeading: !widget.inShell,
        title: Text(_es ? "Cuentas y conexiones" : "Contas e conexões"),
      ),
      body: !_ready
          ? const Center(
              child: CircularProgressIndicator(color: ConductorColors.sage),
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
                            color: ConductorColors.clay,
                            height: 1.4,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _retrySync == null
                            ? null
                            : () => _retrySync!(),
                        child: Text(_es ? "Reintentar" : "Tentar de novo"),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  _es
                      ? "Algunas cuentas se pueden conectar con permiso oficial. El RMV y el DMV no. Para esas, tú entras en el sitio oficial y Conductor sigue la tarea cuando vuelves."
                      : "Algumas contas podem ser conectadas com permissão oficial. O RMV e o DMV não. Nessas, você entra no site oficial e o Conductor continua a tarefa quando você volta.",
                  style: const TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 18),
                Text(
                  _es ? "Se pueden conectar" : "Podem ser conectadas",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ConductorColors.sage,
                  ),
                ),
                const SizedBox(height: 10),
                ...ConnectableCatalog.all.map(_connectCard),
                const SizedBox(height: 12),
                Text(
                  _es ? "Sitios oficiales" : "Sites oficiais",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: ConductorColors.sage,
                  ),
                ),
                const SizedBox(height: 10),
                ..._services.map(_card),
              ],
            ),
    );
  }

  Widget _connectCard(ConnectableAccount account) {
    final linked = _linked.contains(account.id);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ConductorColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ConductorColors.line),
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
              linked
                  ? (_es
                        ? "Ejemplo conectado. Los datos reales llegan cuando exista la autorización oficial."
                        : "Exemplo conectado. Os dados reais chegam quando existir a autorização oficial.")
                  : account.body(widget.language),
              style: const TextStyle(color: ConductorColors.muted, height: 1.4),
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
                  backgroundColor: ConductorColors.sage,
                ),
                child: Text(
                  linked
                      ? (_es ? "Quitar ejemplo" : "Tirar exemplo")
                      : (_es ? "Conectar ejemplo" : "Conectar exemplo"),
                ),
              )
            else
              Text(
                _es
                    ? "Todavía no hay conexión real en este prototipo."
                    : "Ainda não há conexão real neste protótipo.",
                style: const TextStyle(color: ConductorColors.muted),
              ),
          ],
        ),
      ),
    );
  }

  String _sampleLine(String id) {
    if (id == "google-calendar") {
      return _es
          ? "Ejemplo: cita del RMV el martes a las 10:00."
          : "Exemplo: horário do RMV na terça às 10:00.";
    }
    return _es
        ? "Ejemplo: el RMV envió el enlace para elegir fecha y hora. Ese enlace vence en 24 horas."
        : "Exemplo: o RMV enviou o link para escolher data e hora. Esse link vence em 24 horas.";
  }

  Widget _card(OfficialService service) {
    final status = _sessions[service.id]?.status ?? ServiceSession.idle;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ConductorColors.paper,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ConductorColors.line),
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
              style: const TextStyle(color: ConductorColors.muted, height: 1.4),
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
                backgroundColor: ConductorColors.sage,
              ),
              child: Text(_es ? "Empezar" : "Começar"),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(String status, OfficialService service) {
    if (service.kind == "uscis") {
      switch (status) {
        case ServiceSession.opened:
          return _es
              ? "Abriste el Case Status oficial. Vuelve y di qué pasó."
              : "Você abriu o Case Status oficial. Volte e diga o que aconteceu.";
        case ServiceSession.signedIn:
          return _es
              ? "Consultaste el status en el sitio oficial."
              : "Você consultou o status no site oficial.";
        case ServiceSession.blocked:
          return _es
              ? "No pudiste consultar. Conductor puede preparar la llamada."
              : "Você não conseguiu consultar. O Conductor pode preparar a ligação.";
        default:
          return _es
              ? "Todavía no empezó. Case Status es público y no pide cuenta."
              : "Ainda não começou. O Case Status é público e não pede conta.";
      }
    }
    switch (status) {
      case ServiceSession.opened:
        return _es
            ? "Abriste el login oficial. Vuelve y di qué pasó."
            : "Você abriu o login oficial. Volte e diga o que aconteceu.";
      case ServiceSession.signedIn:
        return _es
            ? "Entraste en el sitio oficial. El envío sigue allí."
            : "Você entrou no site oficial. O envio continua lá.";
      case ServiceSession.blocked:
        return _es
            ? "No pudiste entrar. Conductor puede preparar la llamada."
            : "Você não conseguiu entrar. O Conductor pode preparar a ligação.";
      case ServiceSession.noAccount:
        return _es
            ? "Todavía no hay cuenta. Créala en el sitio oficial."
            : "Ainda não há conta. Crie no site oficial.";
      default:
        return _es
            ? "Todavía no empezó. El login queda en el sitio oficial."
            : "Ainda não começou. O login fica no site oficial.";
    }
  }
}
