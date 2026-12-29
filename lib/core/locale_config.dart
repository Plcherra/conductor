import "package:material_ui/material_ui.dart";

/// Supported UI languages. Add a language by appending to [languages]
/// and shipping a matching ARB file plus catalog entries.
class AppLanguage {
  const AppLanguage({
    required this.code,
    required this.locale,
    required this.nativeName,
    required this.choosePrompt,
    required this.defaultCountryCode,
    required this.defaultDialect,
  });

  final String code;
  final Locale locale;
  final String nativeName;
  final String choosePrompt;
  final String defaultCountryCode;
  final String defaultDialect;
}

class CountryOption {
  const CountryOption({
    required this.code,
    required this.language,
    required this.dialect,
    required this.nameNative,
  });

  final String code;
  final String language;
  final String dialect;
  final String nameNative;
}

class DialectOption {
  const DialectOption({
    required this.id,
    required this.language,
    required this.labelKey,
  });

  final String id;
  final String language;
  final String labelKey;
}

class LocaleConfig {
  const LocaleConfig._();

  static const defaultLanguage = "pt";

  static const languages = <AppLanguage>[
    AppLanguage(
      code: "pt",
      locale: Locale("pt", "BR"),
      nativeName: "Português",
      choosePrompt: "Escolha seu idioma",
      defaultCountryCode: "BR",
      defaultDialect: "pt-BR",
    ),
    AppLanguage(
      code: "es",
      locale: Locale("es", "US"),
      nativeName: "Español",
      choosePrompt: "Elige tu idioma",
      defaultCountryCode: "MX",
      defaultDialect: "es-MX",
    ),
    AppLanguage(
      code: "en",
      locale: Locale("en", "US"),
      nativeName: "English",
      choosePrompt: "Choose your language",
      defaultCountryCode: "US",
      defaultDialect: "en-US",
    ),
  ];

  static const countries = <CountryOption>[
    CountryOption(code: "BR", language: "pt", dialect: "pt-BR", nameNative: "Brasil"),
    CountryOption(code: "PT", language: "pt", dialect: "pt-PT", nameNative: "Portugal"),
    CountryOption(code: "CV", language: "pt", dialect: "pt-CV", nameNative: "Cabo Verde"),
    CountryOption(code: "AO", language: "pt", dialect: "pt-PT", nameNative: "Angola"),
    CountryOption(code: "US", language: "pt", dialect: "pt-BR", nameNative: "United States"),
    CountryOption(code: "MX", language: "es", dialect: "es-MX", nameNative: "México"),
    CountryOption(code: "PR", language: "es", dialect: "es-PR", nameNative: "Puerto Rico"),
    CountryOption(code: "DO", language: "es", dialect: "es-DO", nameNative: "República Dominicana"),
    CountryOption(code: "SV", language: "es", dialect: "es-SV", nameNative: "El Salvador"),
    CountryOption(code: "GT", language: "es", dialect: "es-SV", nameNative: "Guatemala"),
    CountryOption(code: "CO", language: "es", dialect: "es-MX", nameNative: "Colombia"),
    CountryOption(code: "CU", language: "es", dialect: "es-PR", nameNative: "Cuba"),
    CountryOption(code: "US", language: "es", dialect: "es-US", nameNative: "United States"),
    CountryOption(code: "ES", language: "es", dialect: "es-ES", nameNative: "España"),
    CountryOption(code: "US", language: "en", dialect: "en-US", nameNative: "United States"),
  ];

  static const dialects = <DialectOption>[
    DialectOption(id: "pt-BR", language: "pt", labelKey: "countryBR"),
    DialectOption(id: "pt-PT", language: "pt", labelKey: "countryPT"),
    DialectOption(id: "pt-CV", language: "pt", labelKey: "countryCV"),
    DialectOption(id: "es-MX", language: "es", labelKey: "countryMX"),
    DialectOption(id: "es-PR", language: "es", labelKey: "dialectCaribbean"),
    DialectOption(id: "es-DO", language: "es", labelKey: "countryDO"),
    DialectOption(id: "es-SV", language: "es", labelKey: "dialectCentralAmerica"),
    DialectOption(id: "es-US", language: "es", labelKey: "countryUS"),
    DialectOption(id: "es-ES", language: "es", labelKey: "countryES"),
    DialectOption(id: "en-US", language: "en", labelKey: "countryUS"),
  ];

  static List<String> get languageCodes =>
      languages.map((item) => item.code).toList(growable: false);

  static List<Locale> get supportedLocales =>
      languages.map((item) => item.locale).toList(growable: false);

  static bool isSupported(String? code) =>
      code != null && languageCodes.contains(code);

  static String normalize(String? code) {
    if (isSupported(code)) return code!;
    if (code != null && code.startsWith("es")) return "es";
    if (code != null && code.startsWith("en")) return "en";
    if (code != null && code.startsWith("pt")) return "pt";
    return defaultLanguage;
  }

  static AppLanguage language(String? code) {
    final normalized = normalize(code);
    return languages.firstWhere((item) => item.code == normalized);
  }

  static Locale localeFor(String? code) => language(code).locale;

  static String localeTag(String? code) {
    final locale = localeFor(code);
    final country = locale.countryCode;
    if (country == null || country.isEmpty) return locale.languageCode;
    return "${locale.languageCode}_$country";
  }

  static List<CountryOption> countriesFor(String language) {
    final normalized = normalize(language);
    return countries.where((item) => item.language == normalized).toList();
  }

  static CountryOption country(String code, {String? language}) {
    final matches = countries
        .where((item) => item.code == code.toUpperCase())
        .toList();
    if (matches.isEmpty) {
      return countriesFor(language ?? defaultLanguage).first;
    }
    if (language == null) return matches.first;
    return matches.firstWhere(
      (item) => item.language == normalize(language),
      orElse: () => matches.first,
    );
  }

  static String countryForDialect(String dialect) {
    for (final country in countries) {
      if (country.dialect == dialect) return country.code;
    }
    if (dialect.startsWith("es")) return "MX";
    if (dialect.startsWith("en")) return "US";
    return "BR";
  }

  static DialectOption dialect(String id) {
    return dialects.firstWhere(
      (item) => item.id == id,
      orElse: () => dialects.first,
    );
  }

  static String defaultCountryFor(String language) =>
      LocaleConfig.language(language).defaultCountryCode;
}
