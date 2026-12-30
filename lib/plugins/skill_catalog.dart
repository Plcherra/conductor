import "../l10n/strings.dart";

class ElpisSkill {
  const ElpisSkill({
    required this.id,
    required this.titleOf,
    required this.bodyOf,
    required this.promptOf,
  });

  final String id;
  final String Function(AppLocalizations l10n) titleOf;
  final String Function(AppLocalizations l10n) bodyOf;
  final String Function(AppLocalizations l10n) promptOf;

  String title(String language) => titleOf(l10nFor(language));
  String body(String language) => bodyOf(l10nFor(language));
  String prompt(String language) => promptOf(l10nFor(language));
}

class SkillCatalog {
  const SkillCatalog._();

  static final all = <ElpisSkill>[
    ElpisSkill(
      id: "call-script",
      titleOf: (l10n) => l10n.skillCallTitle,
      bodyOf: (l10n) => l10n.skillCallBody,
      promptOf: (l10n) => l10n.skillCallPrompt,
    ),
    ElpisSkill(
      id: "interpreter",
      titleOf: (l10n) => l10n.skillInterpreterTitle,
      bodyOf: (l10n) => l10n.skillInterpreterBody,
      promptOf: (l10n) => l10n.skillInterpreterPrompt,
    ),
    ElpisSkill(
      id: "plate",
      titleOf: (l10n) => l10n.skillPlateTitle,
      bodyOf: (l10n) => l10n.skillPlateBody,
      promptOf: (l10n) => l10n.skillPlatePrompt,
    ),
    ElpisSkill(
      id: "appointment",
      titleOf: (l10n) => l10n.skillAppointmentTitle,
      bodyOf: (l10n) => l10n.skillAppointmentBody,
      promptOf: (l10n) => l10n.skillAppointmentPrompt,
    ),
    ElpisSkill(
      id: "uscis",
      titleOf: (l10n) => l10n.skillUscisTitle,
      bodyOf: (l10n) => l10n.skillUscisBody,
      promptOf: (l10n) => l10n.skillUscisPrompt,
    ),
    ElpisSkill(
      id: "forms",
      titleOf: (l10n) => l10n.skillFormsTitle,
      bodyOf: (l10n) => l10n.skillFormsBody,
      promptOf: (l10n) => l10n.skillFormsPrompt,
    ),
  ];
}
