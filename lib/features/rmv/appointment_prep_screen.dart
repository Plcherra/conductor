import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "link_opener.dart";
import "rmv_directory.dart";

class AppointmentPrepScreen extends StatefulWidget {
  const AppointmentPrepScreen({super.key, required this.language});

  final String language;

  @override
  State<AppointmentPrepScreen> createState() => _AppointmentPrepScreenState();
}

class _AppointmentPrepScreenState extends State<AppointmentPrepScreen> {
  final _city = TextEditingController();
  String _service = "license";

  bool get _es => widget.language == "es";
  bool get _ready => _city.text.trim().isNotEmpty;

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(
        title: Text(_es ? "Preparar la cita" : "Preparar o horário"),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            _es
                ? "En Massachusetts, la cita del RMV empieza en myRMV. El sitio pide nombre, correo y teléfono, y después envía un enlace personal que vence en 24 horas. Conductor prepara el pedido. Tú completas el captcha, eliges el horario y confirmas."
                : "Em Massachusetts, o horário do RMV começa no myRMV. O site pede nome, e-mail e telefone, e depois envia um link pessoal que vence em 24 horas. O Conductor prepara o pedido. Você completa o captcha, escolhe o horário e confirma.",
            style: const TextStyle(height: 1.45, fontSize: 16),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _city,
            decoration: InputDecoration(
              labelText: _es
                  ? "Ciudad o zona en Massachusetts"
                  : "Cidade ou região em Massachusetts",
              filled: true,
              fillColor: ConductorColors.paper,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            _es ? "Qué necesitas hacer" : "O que você precisa fazer",
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _choice("license", _es ? "Licencia o ID" : "Carteira ou ID"),
              _choice("first", _es ? "Primera licencia" : "Primeira carteira"),
              _choice(
                "registration",
                _es ? "Registro o título" : "Registro ou título",
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _es
                ? "No escribas aquí la licencia completa, el SSN ni la contraseña. Eso queda en el sitio oficial."
                : "Não escreva aqui a carteira completa, o SSN nem a senha. Isso fica no site oficial.",
            style: const TextStyle(color: ConductorColors.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          if (_ready) ...[
            Text(
              _es ? "Cuando abras myRMV:" : "Quando abrir o myRMV:",
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            ..._steps().map(
              (step) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text("• $step", style: const TextStyle(height: 1.4)),
              ),
            ),
            const SizedBox(height: 12),
          ],
          FilledButton(
            onPressed: _ready
                ? () => const LinkOpener().open(RmvDirectory.myRmvUrl)
                : null,
            style: FilledButton.styleFrom(
              backgroundColor: ConductorColors.sage,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text("Abrir myRMV"),
          ),
        ],
      ),
    );
  }

  Widget _choice(String value, String label) {
    final selected = _service == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _service = value),
      selectedColor: ConductorColors.sage.withValues(alpha: 0.18),
    );
  }

  List<String> _steps() {
    final city = _city.text.trim();
    final service = switch (_service) {
      "first" =>
        _es
            ? "First Time Driver’s License, ID Card or Learner’s Permit"
            : "First Time Driver’s License, ID Card or Learner’s Permit",
      "registration" =>
        _es
            ? "el servicio de registro o título, si el sitio lo pide para una visita"
            : "o serviço de registro ou título, se o site pedir para uma visita",
      _ =>
        _es
            ? "Driver’s Licenses and ID Services for Existing MA Driver’s License and ID Holders"
            : "Driver’s Licenses and ID Services for Existing MA Driver’s License and ID Holders",
    };
    if (_es) {
      return [
        "Abre mass.gov/myRMV y elige Schedule a Service Center Appointment.",
        "Completa el captcha y escribe tu nombre, correo y teléfono en el sitio oficial.",
        "Elige $service.",
        "Prefiere oficinas cerca de $city. Tres opciones suelen dar más horarios.",
        "Revisa y toca Submit. Sin eso, el pedido no entra.",
        "Revisa el correo. El enlace personal vence en 24 horas.",
        if (_service == "registration") "Para muchos trámites de registro, el RMV también atiende sin cita. Quien tiene cita pasa primero.",
      ];
    }
    return [
      "Abra mass.gov/myRMV e escolha Schedule a Service Center Appointment.",
      "Complete o captcha e escreva nome, e-mail e telefone no site oficial.",
      "Escolha $service.",
      "Prefira agências perto de $city. Três opções costumam abrir mais horários.",
      "Revise e toque em Submit. Sem isso, o pedido não entra.",
      "Olhe o e-mail. O link pessoal vence em 24 horas.",
      if (_service == "registration") "Em muitos serviços de registro, o RMV também atende sem horário. Quem tem horário passa na frente.",
    ];
  }
}
