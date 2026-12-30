import "../core/locale_config.dart";
import "../l10n/strings.dart" as strings;

export "../core/locale_config.dart" show CountryOption, DialectOption, LocaleConfig;

class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.language,
    required this.countryCode,
    required this.dialect,
    required this.stateCode,
    required this.completed,
    this.languageChosen = false,
  });

  final String displayName;
  final String language;
  final String countryCode;
  final String dialect;
  final String stateCode;
  final bool completed;
  final bool languageChosen;

  static const empty = UserProfile(
    displayName: "",
    language: "pt",
    countryCode: "BR",
    dialect: "pt-BR",
    stateCode: "MA",
    completed: false,
    languageChosen: false,
  );

  UserProfile copyWith({
    String? displayName,
    String? language,
    String? countryCode,
    String? dialect,
    String? stateCode,
    bool? completed,
    bool? languageChosen,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      language: language ?? this.language,
      countryCode: countryCode ?? this.countryCode,
      dialect: dialect ?? this.dialect,
      stateCode: stateCode ?? this.stateCode,
      completed: completed ?? this.completed,
      languageChosen: languageChosen ?? this.languageChosen,
    );
  }

  Map<String, dynamic> toJson() => {
    "displayName": displayName,
    "language": language,
    "countryCode": countryCode,
    "dialect": dialect,
    "stateCode": stateCode,
    "completed": completed,
    "languageChosen": languageChosen || completed,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final language = LocaleConfig.normalize(json["language"] as String?);
    final dialect =
        json["dialect"] as String? ?? LocaleConfig.language(language).defaultDialect;
    final country =
        (json["countryCode"] as String?)?.toUpperCase() ??
        LocaleConfig.countryForDialect(dialect);
    final resolved = LocaleConfig.country(country, language: language);
    return UserProfile(
      displayName: json["displayName"] as String? ?? "",
      language: language,
      countryCode: resolved.code,
      dialect: resolved.dialect,
      stateCode: (json["stateCode"] as String? ?? "MA").toUpperCase(),
      completed: json["completed"] == true,
      languageChosen:
          json["languageChosen"] == true || json["completed"] == true,
    );
  }
}

class ProfileCatalog {
  const ProfileCatalog._();

  static List<CountryOption> get countries => LocaleConfig.countries;
  static List<DialectOption> get dialects => LocaleConfig.dialects;

  static List<CountryOption> countriesFor(String language) =>
      LocaleConfig.countriesFor(language);

  static CountryOption country(String code, {String? language}) =>
      LocaleConfig.country(code, language: language);

  static String countryForDialect(String dialect) =>
      LocaleConfig.countryForDialect(dialect);

  static DialectOption dialect(String id) => LocaleConfig.dialect(id);

  static String countryLabel(String code, String language) {
    return strings.countryLabel(strings.l10nFor(language), code);
  }
}

