import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "link_opener.dart";
import "rmv_directory.dart";

class PlateRenewalScreen extends StatefulWidget {
  const PlateRenewalScreen({super.key, required this.language});

  final String language;

  @override
  State<PlateRenewalScreen> createState() => _PlateRenewalScreenState();
}

class _PlateRenewalScreenState extends State<PlateRenewalScreen> {
  final _plate = TextEditingController();
  bool _insured = false;
  bool _noBlocks = false;
  bool _hasPlate = false;

  bool get _es => widget.language == "es";
  bool get _ready => _insured && _noBlocks && _hasPlate;

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ConductorColors.ivory,
      appBar: AppBar(title: Text(_es ? "Renovar la placa" : "Renovar a placa")),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            _es
                ? "La renovación de placa en Massachusetts suele ser corta: entrar, confirmar el vehículo, revisar la tarifa y pagar. Conductor prepara esos pasos. El login, el pago y el envío quedan en myRMV."
                : "A renovação da placa em Massachusetts costuma ser curta: entrar, confirmar o veículo, ver a taxa e pagar. O Conductor prepara esses passos. O login, o pagamento e o envio ficam no myRMV.",
            style: const TextStyle(height: 1.45, fontSize: 16),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _plate,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: _es ? "Número de placa" : "Número da placa",
              filled: true,
              fillColor: ConductorColors.paper,
            ),
            onChanged: (value) =>
                setState(() => _hasPlate = value.trim().isNotEmpty),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _insured,
            onChanged: (value) => setState(() => _insured = value ?? false),
            title: Text(
              _es
                  ? "El seguro del vehículo está activo."
                  : "O seguro do veículo está ativo.",
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            value: _noBlocks,
            onChanged: (value) => setState(() => _noBlocks = value ?? false),
            title: Text(
              _es
                  ? "No hay tickets, excise tax ni EZ-Pass pendientes."
                  : "Não há tickets, excise tax nem EZ-Pass pendentes.",
            ),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Text(
            _es
                ? "No escribas aquí la licencia completa ni el SSN. Eso se pone solo en el sitio oficial. La tarifa depende del tipo de placa."
                : "Não escreva aqui a carteira completa nem o SSN. Isso vai só no site oficial. A taxa depende do tipo de placa.",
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
            child: Text(_es ? "Abrir myRMV" : "Abrir myRMV"),
          ),
        ],
      ),
    );
  }

  List<String> _steps() {
    final plate = _plate.text.trim().toUpperCase();
    if (_es) {
      return [
        "Elige Renew My Registration. Si no tienes licencia ni ID de Massachusetts, usa Continue as a guest individual.",
        "Usa la placa $plate y el tipo de placa.",
        "Confirma el vehículo y la dirección donde se guarda.",
        "Revisa la tarifa oficial y paga tú mismo.",
        "Guarda la confirmación. El registro y el sticker llegan por correo.",
      ];
    }
    return [
      "Escolha Renew My Registration. Se você não tem carteira nem ID de Massachusetts, use Continue as a guest individual.",
      "Use a placa $plate e o tipo da placa.",
      "Confirme o veículo e o endereço onde ele fica.",
      "Veja a taxa oficial e pague você mesmo.",
      "Guarde a confirmação. O registro e o adesivo chegam pelo correio.",
    ];
  }
}
