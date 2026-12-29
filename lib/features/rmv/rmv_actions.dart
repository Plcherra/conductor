import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "appointment_prep_screen.dart";
import "call_screen.dart";
import "form_prep_screen.dart";
import "link_opener.dart";
import "rmv_copy.dart";
import "rmv_directory.dart";

class RmvActions extends StatelessWidget {
  const RmvActions({
    super.key,
    required this.language,
    required this.intent,
    this.englishScript,
  });

  final String language;
  final String intent;
  final String? englishScript;

  bool get _isRmv => intent == "rmv_renewal" || intent == "rmv_appointment";

  @override
  Widget build(BuildContext context) {
    if (!_isRmv) return const SizedBox.shrink();
    final copy = RmvCopy.of(language);
    final script = englishScript?.trim().isNotEmpty == true
        ? englishScript!
        : "Hello, I need help with my Massachusetts driver's license. Thank you.";

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          FilledButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => intent == "rmv_appointment"
                      ? AppointmentPrepScreen(language: language)
                      : FormPrepScreen(language: language),
                ),
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: ConductorColors.sage,
            ),
            child: Text(
              intent == "rmv_appointment"
                  ? (language == "es"
                        ? "Preparar la cita"
                        : "Preparar o horário")
                  : copy.prepareRenewal,
            ),
          ),
          OutlinedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      CallScreen(language: language, englishScript: script),
                ),
              );
            },
            child: Text(copy.callRmv),
          ),
          TextButton(
            onPressed: () async {
              final opened = await const LinkOpener().open(
                RmvDirectory.myRmvUrl,
              );
              if (!opened && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      "${copy.cannotOpen} ${RmvDirectory.myRmvUrl}",
                    ),
                    behavior: SnackBarBehavior.floating,
                    margin: const EdgeInsets.fromLTRB(16, 0, 16, 108),
                  ),
                );
              }
            },
            child: Text(copy.openMyRmv),
          ),
        ],
      ),
    );
  }
}
