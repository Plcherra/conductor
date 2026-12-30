import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../l10n/strings.dart";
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

  AppLocalizations get _l10n => l10nFor(widget.language);
  bool get _ready => _city.text.trim().isNotEmpty;

  @override
  void dispose() {
    _city.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ElpisColors.depend(context);
    final l10n = _l10n;
    return Scaffold(
      backgroundColor: ElpisColors.ivory,
      appBar: AppBar(title: Text(l10n.prepareAppointment)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          Text(
            l10n.appointmentIntro,
            style: const TextStyle(height: 1.45, fontSize: 16),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _city,
            decoration: InputDecoration(
              labelText: l10n.cityOrAreaMa,
              filled: true,
              fillColor: ElpisColors.paper,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Text(
            l10n.whatYouNeedToDo,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _choice("license", l10n.licenseOrId),
              _choice("first", l10n.firstLicense),
              _choice("registration", l10n.registrationOrTitle),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            l10n.appointmentPrivacy,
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

  Widget _choice(String value, String label) {
    final selected = _service == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _service = value),
      selectedColor: ElpisColors.sage.withValues(alpha: 0.18),
    );
  }

  List<String> _steps() {
    final l10n = _l10n;
    final city = _city.text.trim();
    final service = switch (_service) {
      "first" =>
        "First Time Driver’s License, ID Card or Learner’s Permit",
      "registration" => l10n.appointmentServiceRegistration,
      _ =>
        "Driver’s Licenses and ID Services for Existing MA Driver’s License and ID Holders",
    };
    return [
      l10n.appointmentStepOpen,
      l10n.appointmentStepCaptcha,
      l10n.appointmentStepChoose(service),
      l10n.appointmentStepCity(city),
      l10n.appointmentStepSubmit,
      l10n.appointmentStepEmail,
      if (_service == "registration") l10n.appointmentWalkIn,
    ];
  }
}
