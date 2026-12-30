import "package:flutter_riverpod/flutter_riverpod.dart";
import "package:material_ui/material_ui.dart";

import "../../state/profile_controller.dart";
import "phone_helper_screen.dart";
import "task_guide_screen.dart";

Future<void> openTaskGuide(
  BuildContext context, {
  required String goal,
  String? conversationId,
}) async {
  final container = ProviderScope.containerOf(context);
  final language = container.read(profileControllerProvider).profile.language;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => TaskGuideScreen(
        language: language,
        goal: goal,
        conversationId: conversationId,
      ),
    ),
  );
}

Future<void> openPhoneHelper(
  BuildContext context, {
  String description = "",
}) async {
  final container = ProviderScope.containerOf(context);
  final language = container.read(profileControllerProvider).profile.language;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PhoneHelperScreen(
        language: language,
        initialDescription: description,
      ),
    ),
  );
}

bool skillOpensPhoneHelper(String skillId) => skillId == "call-script";

bool skillOpensTaskGuide(String skillId) =>
    skillId == "plate" ||
    skillId == "appointment" ||
    skillId == "uscis" ||
    skillId == "forms";
