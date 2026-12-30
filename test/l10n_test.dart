import "dart:convert";
import "dart:io";

import "package:elpis/core/locale_config.dart";
import "package:elpis/l10n/assistant_packs.dart";
import "package:elpis/l10n/strings.dart";
import "package:elpis/plugins/connectable_catalog.dart";
import "package:elpis/plugins/plugin_catalog.dart";
import "package:elpis/plugins/skill_catalog.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  test("every ARB key exists in every supported language", () {
    final files = {
      for (final language in LocaleConfig.languageCodes)
        language: File("lib/l10n/app_$language.arb"),
    };
    final maps = {
      for (final entry in files.entries)
        entry.key: jsonDecode(entry.value.readAsStringSync()) as Map,
    };
    final templateKeys = maps["en"]!.keys
        .where((key) => !key.toString().startsWith("@"))
        .toSet();
    expect(templateKeys, isNotEmpty);

    for (final language in LocaleConfig.languageCodes) {
      final keys = maps[language]!.keys
          .where((key) => !key.toString().startsWith("@"))
          .toSet();
      expect(
        keys,
        templateKeys,
        reason: "ARB keys for $language must match English",
      );
      for (final key in templateKeys) {
        final value = maps[language]![key];
        expect(value, isA<String>(), reason: "$language.$key");
        expect(
          (value as String).trim(),
          isNotEmpty,
          reason: "$language.$key is empty",
        );
      }
    }
  });

  test("assistant packs cover every language and intent", () {
    final intents = assistantPacks["en"]!.keys.toSet();
    expect(intents, isNotEmpty);
    for (final language in LocaleConfig.languageCodes) {
      expect(assistantPacks.containsKey(language), isTrue);
      expect(assistantPacks[language]!.keys.toSet(), intents);
      for (final intent in intents) {
        final pack = assistantPacks[language]![intent]!;
        expect(pack.reply.trim(), isNotEmpty);
        expect(pack.nextSteps, isNotEmpty);
        expect(pack.suggestions, isNotEmpty);
      }
    }
  });

  test("catalogs resolve in every language without falling back", () {
    for (final language in LocaleConfig.languageCodes) {
      final l10n = l10nFor(language);
      for (final skill in SkillCatalog.all) {
        expect(skill.title(language), isNotEmpty);
        expect(skill.body(language), isNotEmpty);
        expect(skill.prompt(language), isNotEmpty);
      }
      for (final plugin in PluginCatalog.forProfile(
        language: language,
        stateCode: "MA",
      )) {
        expect(plugin.title(language), isNotEmpty);
        expect(plugin.body(language), isNotEmpty);
        expect(plugin.prompt(language), isNotEmpty);
      }
      for (final account in ConnectableCatalog.all) {
        expect(account.body(language), isNotEmpty);
      }
      expect(
        ConnectableCatalog.all.map((account) => account.id),
        isNot(contains("outlook")),
      );
      expect(
        ConnectableCatalog.all.map((account) => account.id),
        isNot(contains("yahoo")),
      );
      expect(l10n.emptyTitle, isNotEmpty);
      expect(l10n.navAccounts, isNotEmpty);
      expect(l10n.letterTitle, isNotEmpty);
      expect(l10n.letterCaution, isNotEmpty);
    }

    expect(l10nFor("pt").emptyTitle, isNot(l10nFor("en").emptyTitle));
    expect(l10nFor("es").emptyTitle, isNot(l10nFor("en").emptyTitle));
    expect(l10nFor("pt").navServices, "Serviços");
    expect(l10nFor("es").navServices, "Servicios");
    expect(l10nFor("en").navServices, "Services");
  });
}
