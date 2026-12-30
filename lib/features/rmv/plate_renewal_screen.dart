import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../l10n/strings.dart";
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

  AppLocalizations get _l10n => l10nFor(widget.language);
  bool get _ready => _insured && _noBlocks && _hasPlate;

  @override
  void dispose() {
    _plate.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = _l10n;
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(title: Text(l10n.renewPlateTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            l10n.plateIntro,
            style: const TextStyle(height: 1.45, fontSize: 16),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _plate,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: l10n.plateNumber,
              filled: true,
              fillColor: ElpisColors.paper,
            ),
            onChanged: (value) =>
                setState(() => _hasPlate = value.trim().isNotEmpty),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _insured,
            onChanged: (value) => setState(() => _insured = value ?? false),
            title: Text(l10n.insuranceActive),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          CheckboxListTile(
            value: _noBlocks,
            onChanged: (value) => setState(() => _noBlocks = value ?? false),
            title: Text(l10n.noPendingBlocks),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.platePrivacy,
            style: TextStyle(color: ElpisColors.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          if (_ready) ...[
            Text(
              l10n.whenYouOpenMyRmv,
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
              backgroundColor: ElpisColors.sage,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: Text(l10n.openMyRmv),
          ),
        ],
      ),
    );
  }

  List<String> _steps() {
    final l10n = _l10n;
    final plate = _plate.text.trim().toUpperCase();
    return [
      l10n.plateStepRenew,
      l10n.plateStepUse(plate),
      l10n.plateStepConfirm,
      l10n.plateStepPay,
      l10n.plateStepConfirmMail,
    ];
  }
}
