import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../core/theme.dart";
import "../../state/chat_controller.dart";
import "../guide/guide_copy.dart";
import "../guide/phone_helper_screen.dart";
import "../guide/task_guide_screen.dart";
import "../rmv/link_opener.dart";

class TaskActions extends ConsumerWidget {
  const TaskActions({
    super.key,
    required this.language,
    required this.intent,
    this.englishScript,
    this.stateCode,
    this.goal,
    this.conversationId,
  });

  final String language;
  final String intent;
  final String? englishScript;
  final String? stateCode;
  final String? goal;
  final String? conversationId;

  bool get _paperwork =>
      intent == "plate_renewal" ||
      intent == "uscis_case" ||
      intent == "rmv_renewal" ||
      intent == "rmv_appointment" ||
      intent == "mychart" ||
      intent == "masshealth" ||
      intent == "dmv_other" ||
      intent == "form_help" ||
      intent == "government_office" ||
      intent == "clinic_appointment";

  bool get _call =>
      intent == "clinic_appointment" ||
      intent == "masshealth" ||
      intent == "rmv_renewal" ||
      intent == "rmv_appointment" ||
      intent == "mychart" ||
      intent == "dmv_other" ||
      (englishScript != null && englishScript!.trim().isNotEmpty);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ElpisColors.depend(context);
    if (!_paperwork && !_call && intent != "uscis_case") {
      return const SizedBox.shrink();
    }
    final copy = GuideCopy.of(language);
    final taskGoal = (goal ?? "").trim().isNotEmpty
        ? goal!.trim()
        : _defaultGoal();
    final activeConversationId =
        conversationId ?? ref.watch(chatControllerProvider).activeId;

    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (_paperwork)
            FilledButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TaskGuideScreen(
                      language: language,
                      goal: taskGoal,
                      conversationId: activeConversationId,
                    ),
                  ),
                );
              },
              style: FilledButton.styleFrom(backgroundColor: ElpisColors.sage),
              child: Text(copy.openChecklist),
            ),
          if (_call)
            OutlinedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PhoneHelperScreen(
                      language: language,
                      initialDescription: taskGoal,
                    ),
                  ),
                );
              },
              child: Text(copy.phoneTitle),
            ),
          if (intent == "uscis_case")
            TextButton(
              onPressed: () => const LinkOpener().open(
                "https://egov.uscis.gov/casestatus/landing.do",
              ),
              child: Text(copy.officialLinks),
            ),
        ],
      ),
    );
  }

  String _defaultGoal() {
    switch (intent) {
      case "plate_renewal":
        return "Renew my car plate.";
      case "rmv_renewal":
        return "Renew my driver's license.";
      case "rmv_appointment":
        return "Book an RMV appointment.";
      case "uscis_case":
        return "Check my USCIS case status.";
      case "masshealth":
        return "Get help with MassHealth.";
      case "mychart":
        return "Get help with MyChart.";
      case "dmv_other":
        return "Renew my driver's license in ${stateCode ?? "my state"}.";
      case "clinic_appointment":
        return "Book a clinic appointment.";
      default:
        return "Help me with this paperwork.";
    }
  }
}
