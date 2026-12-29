import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "form_prep_store.dart";
import "link_opener.dart";
import "rmv_copy.dart";
import "rmv_directory.dart";

class FormPrepScreen extends StatefulWidget {
  const FormPrepScreen({super.key, required this.language});

  final String language;

  @override
  State<FormPrepScreen> createState() => _FormPrepScreenState();
}

class _FormPrepScreenState extends State<FormPrepScreen> {
  final _store = FormPrepStore();
  final _name = TextEditingController();
  final _city = TextEditingController();
  final _expires = TextEditingController();
  String _account = "unsure";
  bool _realId = false;
  bool _hasId = false;
  bool _hasAddress = false;
  bool _hasLicense = false;
  bool _ready = false;
  bool _showPacket = false;

  RmvCopy get copy => RmvCopy.of(widget.language);

  @override
  void initState() {
    super.initState();
    _restore();
  }

  Future<void> _restore() async {
    final draft = await _store.load();
    _name.text = draft.fullName;
    _city.text = draft.city;
    _expires.text = draft.expires;
    setState(() {
      _account = draft.account;
      _realId = draft.realId;
      _hasId = draft.hasId;
      _hasAddress = draft.hasAddress;
      _hasLicense = draft.hasLicense;
      _ready = true;
    });
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _expires.dispose();
    super.dispose();
  }

  Future<void> _saveAndShow() async {
    await _store.save(
      FormPrepDraft(
        fullName: _name.text.trim(),
        city: _city.text.trim(),
        expires: _expires.text.trim(),
        account: _account,
        realId: _realId,
        hasId: _hasId,
        hasAddress: _hasAddress,
        hasLicense: _hasLicense,
      ),
    );
    setState(() => _showPacket = true);
  }

  Future<void> _openOfficial() async {
    final opened = await const LinkOpener().open(RmvDirectory.myRmvUrl);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("${copy.cannotOpen} ${RmvDirectory.myRmvUrl}"),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(
        title: Text(copy.formTitle),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: !_ready
          ? const Center(
              child: CircularProgressIndicator(color: ConductorColors.sage),
            )
          : _showPacket
          ? _packet()
          : _form(),
    );
  }

  Widget _form() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          copy.formIntro,
          style: const TextStyle(height: 1.45, fontSize: 16),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFF3EBE0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(copy.privacyNote, style: const TextStyle(height: 1.4)),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _name,
          decoration: InputDecoration(
            labelText: copy.fullName,
            filled: true,
            fillColor: ConductorColors.paper,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _city,
          decoration: InputDecoration(
            labelText: copy.city,
            filled: true,
            fillColor: ConductorColors.paper,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _expires,
          decoration: InputDecoration(
            labelText: copy.expires,
            filled: true,
            fillColor: ConductorColors.paper,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          copy.hasAccount,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: Text(copy.yes),
              selected: _account == "yes",
              onSelected: (_) => setState(() => _account = "yes"),
            ),
            ChoiceChip(
              label: Text(copy.no),
              selected: _account == "no",
              onSelected: (_) => setState(() => _account = "no"),
            ),
            ChoiceChip(
              label: Text(copy.unsure),
              selected: _account == "unsure",
              onSelected: (_) => setState(() => _account = "unsure"),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(_realId ? copy.realId : copy.standard),
          value: _realId,
          onChanged: (value) => setState(() => _realId = value),
        ),
        const SizedBox(height: 8),
        Text(
          copy.documents,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(copy.docLicense),
          value: _hasLicense,
          onChanged: (value) => setState(() => _hasLicense = value ?? false),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(copy.docId),
          value: _hasId,
          onChanged: (value) => setState(() => _hasId = value ?? false),
        ),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(copy.docAddress),
          value: _hasAddress,
          onChanged: (value) => setState(() => _hasAddress = value ?? false),
        ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saveAndShow,
          style: FilledButton.styleFrom(
            backgroundColor: ConductorColors.sage,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(copy.savePacket),
        ),
      ],
    );
  }

  Widget _packet() {
    final accountLine = switch (_account) {
      "yes" =>
        widget.language == "es"
            ? "Ya tienes cuenta MyMassGov."
            : "Você já tem conta MyMassGov.",
      "no" =>
        widget.language == "es"
            ? "Crea una cuenta MyMassGov personal en el sitio oficial antes de renovar."
            : "Crie uma conta pessoal MyMassGov no site oficial antes de renovar.",
      _ =>
        widget.language == "es"
            ? "Confirma si ya tienes cuenta MyMassGov cuando abras el sitio."
            : "Confirme se você já tem conta MyMassGov quando abrir o site.",
    };

    final steps = widget.language == "es"
        ? [
            if (_name.text.trim().isNotEmpty) "Nombre: ${_name.text.trim()}",
            if (_city.text.trim().isNotEmpty) "Ciudad: ${_city.text.trim()}",
            if (_expires.text.trim().isNotEmpty)
              "Vencimiento: ${_expires.text.trim()}",
            accountLine,
            _realId
                ? "Vas a pedir REAL ID. Empieza en línea y termina en persona con los documentos."
                : "Renovación estándar o REAL ID ya existente, si el RMV lo permite en línea.",
            "Abre mass.gov/myRMV, inicia sesión tú mismo y elige Renew My Driver’s License.",
            "Escribe allí tu fecha de nacimiento, número de licencia y los últimos 4 dígitos del SSN. No los guardes en Conductor.",
            "Paga la tarifa en el sitio oficial y guarda la confirmación.",
          ]
        : [
            if (_name.text.trim().isNotEmpty) "Nome: ${_name.text.trim()}",
            if (_city.text.trim().isNotEmpty) "Cidade: ${_city.text.trim()}",
            if (_expires.text.trim().isNotEmpty)
              "Validade: ${_expires.text.trim()}",
            accountLine,
            _realId
                ? "Você vai pedir REAL ID. Comece online e termine pessoalmente com os documentos."
                : "Renovação padrão ou REAL ID já existente, se o RMV permitir online.",
            "Abra mass.gov/myRMV, entre você mesmo e escolha Renew My Driver’s License.",
            "Digite lá a data de nascimento, o número da carteira e os últimos 4 dígitos do SSN. Não guarde isso no Conductor.",
            "Pague a taxa no site oficial e guarde a confirmação.",
          ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
      children: [
        Text(
          copy.packetTitle,
          style: const TextStyle(
            fontFamily: "Fraunces",
            fontSize: 28,
            color: ConductorColors.deep,
          ),
        ),
        const SizedBox(height: 8),
        Text(copy.packetIntro, style: const TextStyle(height: 1.45)),
        const SizedBox(height: 16),
        ...steps.map(
          (step) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "•  ",
                  style: TextStyle(
                    color: ConductorColors.clay,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Expanded(
                  child: Text(step, style: const TextStyle(height: 1.4)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(
          onPressed: _openOfficial,
          style: FilledButton.styleFrom(
            backgroundColor: ConductorColors.sage,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
          child: Text(copy.openOfficial),
        ),
        TextButton(
          onPressed: () => setState(() => _showPacket = false),
          child: Text(copy.back),
        ),
      ],
    );
  }
}
