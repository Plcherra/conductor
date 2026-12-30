import "../l10n/strings.dart";

class ElpisPlugin {
  const ElpisPlugin({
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

class PluginCatalog {
  const PluginCatalog._();

  static List<ElpisPlugin> forProfile({
    required String language,
    required String stateCode,
  }) {
    final inMassachusetts = stateCode == "MA";
    return [
      if (inMassachusetts)
        ElpisPlugin(
          id: "plate",
          titleOf: (l10n) => l10n.pluginPlateTitle,
          bodyOf: (l10n) => l10n.pluginPlateBody,
          promptOf: (l10n) => l10n.skillPlatePrompt,
        ),
      if (inMassachusetts)
        ElpisPlugin(
          id: "rmv",
          titleOf: (l10n) => l10n.pluginRmvTitle,
          bodyOf: (l10n) => l10n.pluginRmvBody,
          promptOf: (l10n) => l10n.pluginRmvPrompt,
        )
      else
        ElpisPlugin(
          id: "dmv",
          titleOf: (l10n) => l10n.pluginDmvTitle,
          bodyOf: (l10n) => l10n.pluginDmvBody(stateCode),
          promptOf: (l10n) => l10n.pluginDmvPrompt,
        ),
      if (inMassachusetts)
        ElpisPlugin(
          id: "masshealth",
          titleOf: (l10n) => "MassHealth",
          bodyOf: (l10n) => l10n.pluginMasshealthBody,
          promptOf: (l10n) => l10n.pluginMasshealthPrompt,
        )
      else
        ElpisPlugin(
          id: "health",
          titleOf: (l10n) => l10n.pluginHealthTitle,
          bodyOf: (l10n) => l10n.pluginHealthBody,
          promptOf: (l10n) => l10n.pluginHealthPrompt,
        ),
      ElpisPlugin(
        id: "mychart",
        titleOf: (l10n) => "MyChart",
        bodyOf: (l10n) => l10n.pluginMychartBody,
        promptOf: (l10n) => l10n.pluginMychartPrompt,
      ),
      ElpisPlugin(
        id: "clinic",
        titleOf: (l10n) => l10n.pluginClinicTitle,
        bodyOf: (l10n) => l10n.pluginClinicBody,
        promptOf: (l10n) => l10n.pluginClinicPrompt,
      ),
      ElpisPlugin(
        id: "forms",
        titleOf: (l10n) => l10n.pluginFormsTitle,
        bodyOf: (l10n) => l10n.pluginFormsBody,
        promptOf: (l10n) => l10n.skillFormsPrompt,
      ),
    ];
  }
}
