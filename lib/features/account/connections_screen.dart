import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/account/service_session_screen.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../services/service_session_store.dart";

class ConnectionsScreen extends StatefulWidget {
  const ConnectionsScreen({
    super.key,
    required this.language,
    required this.stateCode,
  });

  final String language;
  final String stateCode;

  @override
  State<ConnectionsScreen> createState() => _ConnectionsScreenState();
}

class _ConnectionsScreenState extends State<ConnectionsScreen> {
  final _store = ServiceSessionStore();
  Map<String, ServiceSession> _sessions = {};
  bool _ready = false;

  bool get _es => widget.language == "es";

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final sessions = await _store.load();
    setState(() {
      _sessions = sessions;
      _ready = true;
    });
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
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(
        title: Text(_es ? "Cuentas oficiales" : "Contas oficiais"),
      ),
      body: !_ready
          ? const Center(
              child: CircularProgressIndicator(color: ConductorColors.sage),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                Text(
                  _es
                      ? "Estas cuentas no se vinculan con una contraseña dentro de Conductor. Tú entras en el sitio oficial. Cuando vuelves, Conductor sigue la tarea contigo."
                      : "Essas contas não se ligam com uma senha dentro do Conductor. Você entra no site oficial. Quando volta, o Conductor continua a tarefa com você.",
                  style: const TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 16),
                ..._services.map(_card),
              ],
            ),
    );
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
              _statusLabel(status),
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

  String _statusLabel(String status) {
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
