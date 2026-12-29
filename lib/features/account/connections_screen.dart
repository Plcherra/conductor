import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/rmv/link_opener.dart";
import "../../features/tasks/state_dmvs.dart";
import "../../services/connection_store.dart";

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
  final _store = ConnectionStore();
  Set<String> _connected = {};
  bool _ready = false;

  bool get _es => widget.language == "es";

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final connected = await _store.load();
    setState(() {
      _connected = connected;
      _ready = true;
    });
  }

  List<_AccountLink> get _links {
    final state = StateDmvs.byCode(widget.stateCode);
    return [
      _AccountLink(
        id: "license",
        title: widget.stateCode == "MA" ? "myRMV" : (state?.agency ?? "DMV"),
        url: widget.stateCode == "MA"
            ? "https://www.mass.gov/myrmv"
            : (state?.url ?? StateDmvs.usaGovDirectory),
      ),
      if (widget.stateCode == "MA")
        const _AccountLink(
          id: "masshealth",
          title: "MassHealth",
          url: "https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan",
        ),
      const _AccountLink(
        id: "mychart",
        title: "MyChart",
        url: "https://www.mychart.org/l/en-us/login/",
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(
        title: Text(_es ? "Cuentas conectadas" : "Contas conectadas"),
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
                      ? "Conductor puede abrir el sitio oficial para que tú entres. No guarda la contraseña y no actúa dentro de esas cuentas."
                      : "O Conductor pode abrir o site oficial para você entrar. Ele não guarda a senha e não age dentro dessas contas.",
                  style: const TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 16),
                ..._links.map(_card),
              ],
            ),
    );
  }

  Widget _card(_AccountLink link) {
    final connected = _connected.contains(link.id);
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
              link.title,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
            const SizedBox(height: 4),
            Text(
              connected
                  ? (_es
                        ? "Marcaste que ya tienes cuenta. El inicio de sesión sigue en el sitio oficial."
                        : "Você marcou que já tem conta. O login continua no site oficial.")
                  : (_es
                        ? "Todavía no marcada. Abre el sitio oficial para entrar."
                        : "Ainda não marcada. Abra o site oficial para entrar."),
              style: const TextStyle(color: ConductorColors.muted, height: 1.4),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: () => const LinkOpener().open(link.url),
                  style: FilledButton.styleFrom(
                    backgroundColor: ConductorColors.sage,
                  ),
                  child: Text(
                    _es ? "Abrir sitio oficial" : "Abrir site oficial",
                  ),
                ),
                OutlinedButton(
                  onPressed: () async {
                    await _store.setConnected(link.id, !connected);
                    await _restore();
                  },
                  child: Text(
                    connected
                        ? (_es ? "Desmarcar" : "Desmarcar")
                        : (_es ? "Ya tengo cuenta" : "Já tenho conta"),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountLink {
  const _AccountLink({
    required this.id,
    required this.title,
    required this.url,
  });

  final String id;
  final String title;
  final String url;
}
