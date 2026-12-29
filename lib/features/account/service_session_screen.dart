import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../features/rmv/call_screen.dart";
import "../../features/rmv/form_prep_screen.dart";
import "../../features/rmv/link_opener.dart";
import "../../features/tasks/task_call_screen.dart";
import "../../features/tasks/task_prep_screen.dart";
import "../../services/service_session_store.dart";

class OfficialService {
  const OfficialService({
    required this.id,
    required this.title,
    required this.url,
    required this.kind,
    this.stateCode,
  });

  final String id;
  final String title;
  final String url;
  final String kind;
  final String? stateCode;
}

class ServiceSessionScreen extends StatefulWidget {
  const ServiceSessionScreen({
    super.key,
    required this.language,
    required this.service,
  });

  final String language;
  final OfficialService service;

  @override
  State<ServiceSessionScreen> createState() => _ServiceSessionScreenState();
}

class _ServiceSessionScreenState extends State<ServiceSessionScreen>
    with WidgetsBindingObserver {
  final _store = ServiceSessionStore();
  String _status = ServiceSession.idle;
  bool _ready = false;
  bool _waitingForReturn = false;

  bool get _es => widget.language == "es";
  bool get _publicTool => widget.service.kind == "uscis";

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _restore();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _waitingForReturn && mounted) {
      setState(() {});
    }
  }

  Future<void> _restore() async {
    final sessions = await _store.load();
    setState(() {
      _status = sessions[widget.service.id]?.status ?? ServiceSession.idle;
      _waitingForReturn = _status == ServiceSession.opened;
      _ready = true;
    });
  }

  Future<void> _setStatus(String status) async {
    await _store.save(widget.service.id, status);
    if (!mounted) return;
    setState(() {
      _status = status;
      _waitingForReturn = status == ServiceSession.opened;
    });
  }

  Future<void> _openOfficial() async {
    if (_status == ServiceSession.idle || _status == ServiceSession.opened) {
      await _setStatus(ServiceSession.opened);
    }
    final opened = await const LinkOpener().open(widget.service.url);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _es
                ? "No se pudo abrir el sitio. Copia este enlace: ${widget.service.url}"
                : "Não deu para abrir o site. Copie este link: ${widget.service.url}",
          ),
        ),
      );
    }
  }

  Future<void> _continueAfterSignIn() async {
    await _setStatus(ServiceSession.signedIn);
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _prepScreen()));
  }

  Future<void> _helpSigningIn() async {
    await _setStatus(ServiceSession.blocked);
    if (!mounted) return;
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => _callScreen()));
  }

  Future<void> _noAccount() async {
    await _setStatus(ServiceSession.noAccount);
  }

  Widget _prepScreen() {
    final es = _es;
    switch (widget.service.kind) {
      case "rmv":
        return FormPrepScreen(language: widget.language);
      case "masshealth":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.masshealth",
          title: es ? "Preparar MassHealth" : "Preparar o MassHealth",
          intro: es
              ? "Ya entraste en el sitio oficial. Anota lo que vas a hacer. El envío sigue en MA Login."
              : "Você já entrou no site oficial. Anote o que vai fazer. O envio continua no MA Login.",
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => es
              ? [
                  if (name.isNotEmpty) "Nombre: $name",
                  if (city.isNotEmpty) "Ciudad: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Vuelve a MA Login y termina el pedido tú mismo.",
                  "No escribas el SSN ni la contraseña en Conductor.",
                ]
              : [
                  if (name.isNotEmpty) "Nome: $name",
                  if (city.isNotEmpty) "Cidade: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Volte ao MA Login e termine o pedido você mesmo.",
                  "Não escreva o SSN nem a senha no Conductor.",
                ],
        );
      case "mychart":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.mychart",
          title: es ? "Preparar MyChart" : "Preparar o MyChart",
          intro: es
              ? "Ya encontraste el portal. Anota el hospital y lo que necesitas. El envío sigue en MyChart."
              : "Você já achou o portal. Anote o hospital e o que precisa. O envio continua no MyChart.",
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => es
              ? [
                  if (name.isNotEmpty) "Nombre: $name",
                  if (city.isNotEmpty) "Ciudad: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Vuelve a MyChart y termina el pedido tú mismo.",
                ]
              : [
                  if (name.isNotEmpty) "Nome: $name",
                  if (city.isNotEmpty) "Cidade: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Volte ao MyChart e termine o pedido você mesmo.",
                ],
        );
      case "uscis":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.uscis",
          title: es ? "Preparar el caso USCIS" : "Preparar o caso USCIS",
          intro: es
              ? "Anota el tipo de recado. El número de recibo se pega solo en el sitio oficial."
              : "Anote o tipo de recado. O número do recibo vai só no site oficial.",
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => es
              ? [
                  if (name.isNotEmpty) "Nombre: $name",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Abre Case Status y pega el número de recibo.",
                  "Si el mensaje no está claro, tráelo a Conductor.",
                ]
              : [
                  if (name.isNotEmpty) "Nome: $name",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Abra o Case Status e cole o número do recibo.",
                  "Se o recado não estiver claro, traga o texto para o Conductor.",
                ],
        );
      case "ssa":
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.ssa",
          title: es ? "Preparar Social Security" : "Preparar o Social Security",
          intro: es
              ? "Ya entraste en my Social Security. Anota lo que vas a hacer. El envío sigue en el sitio oficial."
              : "Você já entrou no my Social Security. Anote o que vai fazer. O envio continua no site oficial.",
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => es
              ? [
                  if (name.isNotEmpty) "Nombre: $name",
                  if (city.isNotEmpty) "Ciudad: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Vuelve a my Social Security y termina el pedido tú mismo.",
                  "No escribas el SSN en Conductor.",
                ]
              : [
                  if (name.isNotEmpty) "Nome: $name",
                  if (city.isNotEmpty) "Cidade: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Volte ao my Social Security e termine o pedido você mesmo.",
                  "Não escreva o SSN no Conductor.",
                ],
        );
      default:
        return TaskPrepScreen(
          language: widget.language,
          storageKey: "conductor.dmv.${widget.service.stateCode ?? "other"}",
          title: es ? "Preparar el DMV" : "Preparar o DMV",
          intro: es
              ? "Ya entraste en el sitio oficial del DMV. Anota lo que vas a hacer. El envío sigue en ese sitio."
              : "Você já entrou no site oficial do DMV. Anote o que vai fazer. O envio continua nesse site.",
          officialUrl: widget.service.url,
          packetSteps: (name, city, detail) => es
              ? [
                  if (name.isNotEmpty) "Nombre: $name",
                  if (city.isNotEmpty) "Ciudad: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Vuelve al sitio del DMV y termina el pedido tú mismo.",
                ]
              : [
                  if (name.isNotEmpty) "Nome: $name",
                  if (city.isNotEmpty) "Cidade: $city",
                  if (detail.isNotEmpty) "Pedido: $detail",
                  "Volte ao site do DMV e termine o pedido você mesmo.",
                ],
        );
    }
  }

  Widget _callScreen() {
    if (widget.service.kind == "rmv") {
      return CallScreen(
        language: widget.language,
        englishScript: "Hello, my name is [your name]. I could not sign in to myRMV. Can you help me, or tell me how to reset my MyMassGov login? I would also like a Portuguese or Spanish interpreter if one is available. Thank you.",
      );
    }
    final es = _es;
    return TaskCallScreen(
      language: widget.language,
      title: es ? "Pedir ayuda para entrar" : "Pedir ajuda para entrar",
      intro: es
          ? "La llamada sale de tu teléfono. Conductor no habla por ti."
          : "A ligação sai do seu telefone. O Conductor não fala no seu lugar.",
      agencyLabel: widget.service.title,
      englishScript:
          "Hello, my name is [your name]. I could not sign in to ${widget.service.title}. Can you help me get back into my account? I would also like an interpreter if one is available. Thank you.",
      practiceTurns: const [
        "Thank you for calling. How can I help you?",
        "Can I have your full name, please?",
        "My name is [your name].",
        "Are you calling because you cannot sign in?",
        "Yes. I need help getting back into my account.",
      ],
      officialUrl: widget.service.url,
      phoneDisplay: widget.service.kind == "masshealth"
          ? "800-841-2900"
          : widget.service.kind == "ssa"
          ? "800-772-1213"
          : null,
      telDigits: widget.service.kind == "masshealth"
          ? "8008412900"
          : widget.service.kind == "ssa"
          ? "8007721213"
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(title: Text(widget.service.title)),
      body: !_ready
          ? const Center(
              child: CircularProgressIndicator(color: ConductorColors.sage),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Text(
                  _publicTool
                      ? (_es
                            ? "Case Status es público. Conductor no entra a tu cuenta de USCIS. Cuando vuelvas, seguimos la tarea aquí."
                            : "O Case Status é público. O Conductor não entra na sua conta do USCIS. Quando você voltar, a gente continua a tarefa aqui.")
                      : (_es
                            ? "El inicio de sesión ocurre en el sitio oficial. Conductor no recibe la contraseña. Cuando vuelvas, seguimos la tarea aquí."
                            : "O login acontece no site oficial. O Conductor não recebe a senha. Quando você voltar, a gente continua a tarefa aqui."),
                  style: const TextStyle(height: 1.45, fontSize: 16),
                ),
                const SizedBox(height: 16),
                _step(
                  "1",
                  _publicTool
                      ? (_es
                            ? "Abre el Case Status oficial."
                            : "Abra o Case Status oficial.")
                      : (_es
                            ? "Abre el login oficial."
                            : "Abra o login oficial."),
                ),
                _step(
                  "2",
                  _publicTool
                      ? (_es
                            ? "Pega el número de recibo tú mismo."
                            : "Cole o número do recibo você mesmo.")
                      : (_es ? "Entra tú mismo." : "Entre você mesmo."),
                ),
                _step(
                  "3",
                  _es
                      ? "Vuelve a Conductor y dime qué pasó."
                      : "Volte ao Conductor e diga o que aconteceu.",
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _openOfficial,
                  style: FilledButton.styleFrom(
                    backgroundColor: ConductorColors.sage,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: Text(
                    _publicTool
                        ? (_es
                              ? "Abrir Case Status oficial"
                              : "Abrir Case Status oficial")
                        : (_es ? "Abrir login oficial" : "Abrir login oficial"),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  _es ? "Cuando vuelvas del sitio oficial, elige lo que pasó." : "Quando voltar do site oficial, escolha o que aconteceu.",
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: _continueAfterSignIn,
                  style: FilledButton.styleFrom(
                    backgroundColor: ConductorColors.sage,
                  ),
                  child: Text(
                    _publicTool
                        ? (_es
                              ? "Ya consulté el status"
                              : "Já consultei o status")
                        : (_es ? "Conseguí entrar" : "Consegui entrar"),
                  ),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _helpSigningIn,
                  child: Text(
                    _publicTool
                        ? (_es ? "No pude consultar" : "Não consegui consultar")
                        : (_es ? "No pude entrar" : "Não consegui entrar"),
                  ),
                ),
                if (!_publicTool) ...[
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: _noAccount,
                    child: Text(
                      _es ? "Todavía no tengo cuenta" : "Ainda não tenho conta",
                    ),
                  ),
                ],
                if (_status == ServiceSession.noAccount) ...[
                  const SizedBox(height: 16),
                  Text(
                    _createAccountCopy(),
                    style: const TextStyle(height: 1.45),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _openOfficial,
                    child: Text(
                      _es
                          ? "Abrir página oficial de la cuenta"
                          : "Abrir página oficial da conta",
                    ),
                  ),
                ],
                if (_status == ServiceSession.signedIn) ...[
                  const SizedBox(height: 16),
                  Text(
                    _es
                        ? "Quedó registrado que entraste en el sitio oficial. El envío sigue allí."
                        : "Ficou registrado que você entrou no site oficial. O envio continua lá.",
                    style: const TextStyle(
                      color: ConductorColors.muted,
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
    );
  }

  Widget _step(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$number.",
            style: const TextStyle(
              fontWeight: FontWeight.w700,
              color: ConductorColors.sage,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(height: 1.4))),
        ],
      ),
    );
  }

  String _createAccountCopy() {
    if (widget.service.kind == "mychart") {
      return _es
          ? "Crea la cuenta en el sitio de tu hospital o usa el código de activación. Luego vuelve y toca Conseguí entrar."
          : "Crie a conta no site do seu hospital ou use o código de ativação. Depois volte e toque em Consegui entrar.";
    }
    if (widget.service.kind == "masshealth") {
      return _es
          ? "Si tienes menos de 65 años, crea una cuenta MA Login en mahix.org. Luego vuelve y toca Conseguí entrar."
          : "Se você tem menos de 65 anos, crie uma conta MA Login em mahix.org. Depois volte e toque em Consegui entrar.";
    }
    if (widget.service.kind == "rmv") {
      return _es
          ? "Crea una cuenta personal MyMassGov y vuelve a myRMV. Luego toca Conseguí entrar."
          : "Crie uma conta pessoal MyMassGov e volte ao myRMV. Depois toque em Consegui entrar.";
    }
    if (widget.service.kind == "uscis") {
      return _es
          ? "Case Status no pide cuenta. Abre el sitio oficial, pega el número de recibo y vuelve."
          : "O Case Status não pede conta. Abra o site oficial, cole o número do recibo e volte.";
    }
    if (widget.service.kind == "ssa") {
      return _es
          ? "Crea o entra en my Social Security con Login.gov o ID.me. Luego vuelve y toca Conseguí entrar."
          : "Crie ou entre no my Social Security com Login.gov ou ID.me. Depois volte e toque em Consegui entrar.";
    }
    return _es
        ? "Crea la cuenta en el sitio oficial del DMV. Luego vuelve y toca Conseguí entrar."
        : "Crie a conta no site oficial do DMV. Depois volte e toque em Consegui entrar.";
  }
}
