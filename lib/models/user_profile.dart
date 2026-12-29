class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.language,
    required this.countryCode,
    required this.dialect,
    required this.stateCode,
    required this.completed,
  });

  final String displayName;
  final String language;
  final String countryCode;
  final String dialect;
  final String stateCode;
  final bool completed;

  static const empty = UserProfile(
    displayName: "",
    language: "pt",
    countryCode: "BR",
    dialect: "pt-BR",
    stateCode: "MA",
    completed: false,
  );

  UserProfile copyWith({
    String? displayName,
    String? language,
    String? countryCode,
    String? dialect,
    String? stateCode,
    bool? completed,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      language: language ?? this.language,
      countryCode: countryCode ?? this.countryCode,
      dialect: dialect ?? this.dialect,
      stateCode: stateCode ?? this.stateCode,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
    "displayName": displayName,
    "language": language,
    "countryCode": countryCode,
    "dialect": dialect,
    "stateCode": stateCode,
    "completed": completed,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final language = json["language"] == "es" ? "es" : "pt";
    final dialect =
        json["dialect"] as String? ?? (language == "es" ? "es-MX" : "pt-BR");
    final country =
        (json["countryCode"] as String?)?.toUpperCase() ??
        ProfileCatalog.countryForDialect(dialect);
    return UserProfile(
      displayName: json["displayName"] as String? ?? "",
      language: language,
      countryCode: country,
      dialect: ProfileCatalog.country(country, language: language).dialect,
      stateCode: (json["stateCode"] as String? ?? "MA").toUpperCase(),
      completed: json["completed"] == true,
    );
  }
}

class CountryOption {
  const CountryOption({
    required this.code,
    required this.language,
    required this.dialect,
    required this.namePt,
    required this.nameEs,
    required this.nameNative,
  });

  final String code;
  final String language;
  final String dialect;
  final String namePt;
  final String nameEs;
  final String nameNative;

  String label(String language) => language == "es" ? nameEs : namePt;
}

class DialectOption {
  const DialectOption({
    required this.id,
    required this.language,
    required this.labelPt,
    required this.labelEs,
  });

  final String id;
  final String language;
  final String labelPt;
  final String labelEs;

  String label(String language) => language == "es" ? labelEs : labelPt;
}

class ProfileCatalog {
  const ProfileCatalog._();

  static const countries = <CountryOption>[
    CountryOption(
      code: "BR",
      language: "pt",
      dialect: "pt-BR",
      namePt: "Brasil",
      nameEs: "Brasil",
      nameNative: "Brasil",
    ),
    CountryOption(
      code: "PT",
      language: "pt",
      dialect: "pt-PT",
      namePt: "Portugal",
      nameEs: "Portugal",
      nameNative: "Portugal",
    ),
    CountryOption(
      code: "CV",
      language: "pt",
      dialect: "pt-CV",
      namePt: "Cabo Verde",
      nameEs: "Cabo Verde",
      nameNative: "Cabo Verde",
    ),
    CountryOption(
      code: "AO",
      language: "pt",
      dialect: "pt-PT",
      namePt: "Angola",
      nameEs: "Angola",
      nameNative: "Angola",
    ),
    CountryOption(
      code: "US",
      language: "pt",
      dialect: "pt-BR",
      namePt: "Estados Unidos",
      nameEs: "Estados Unidos",
      nameNative: "United States",
    ),
    CountryOption(
      code: "MX",
      language: "es",
      dialect: "es-MX",
      namePt: "México",
      nameEs: "México",
      nameNative: "México",
    ),
    CountryOption(
      code: "PR",
      language: "es",
      dialect: "es-PR",
      namePt: "Porto Rico",
      nameEs: "Puerto Rico",
      nameNative: "Puerto Rico",
    ),
    CountryOption(
      code: "DO",
      language: "es",
      dialect: "es-DO",
      namePt: "República Dominicana",
      nameEs: "República Dominicana",
      nameNative: "República Dominicana",
    ),
    CountryOption(
      code: "SV",
      language: "es",
      dialect: "es-SV",
      namePt: "El Salvador",
      nameEs: "El Salvador",
      nameNative: "El Salvador",
    ),
    CountryOption(
      code: "GT",
      language: "es",
      dialect: "es-SV",
      namePt: "Guatemala",
      nameEs: "Guatemala",
      nameNative: "Guatemala",
    ),
    CountryOption(
      code: "CO",
      language: "es",
      dialect: "es-MX",
      namePt: "Colômbia",
      nameEs: "Colombia",
      nameNative: "Colombia",
    ),
    CountryOption(
      code: "CU",
      language: "es",
      dialect: "es-PR",
      namePt: "Cuba",
      nameEs: "Cuba",
      nameNative: "Cuba",
    ),
    CountryOption(
      code: "US",
      language: "es",
      dialect: "es-US",
      namePt: "Estados Unidos",
      nameEs: "Estados Unidos",
      nameNative: "United States",
    ),
    CountryOption(
      code: "ES",
      language: "es",
      dialect: "es-ES",
      namePt: "Espanha",
      nameEs: "España",
      nameNative: "España",
    ),
  ];

  static const dialects = <DialectOption>[
    DialectOption(
      id: "pt-BR",
      language: "pt",
      labelPt: "Brasil",
      labelEs: "Brasil",
    ),
    DialectOption(
      id: "pt-PT",
      language: "pt",
      labelPt: "Portugal",
      labelEs: "Portugal",
    ),
    DialectOption(
      id: "pt-CV",
      language: "pt",
      labelPt: "Cabo Verde",
      labelEs: "Cabo Verde",
    ),
    DialectOption(
      id: "es-MX",
      language: "es",
      labelPt: "México",
      labelEs: "México",
    ),
    DialectOption(
      id: "es-PR",
      language: "es",
      labelPt: "Caribe",
      labelEs: "Caribe",
    ),
    DialectOption(
      id: "es-DO",
      language: "es",
      labelPt: "República Dominicana",
      labelEs: "República Dominicana",
    ),
    DialectOption(
      id: "es-SV",
      language: "es",
      labelPt: "América Central",
      labelEs: "Centroamérica",
    ),
    DialectOption(
      id: "es-US",
      language: "es",
      labelPt: "Estados Unidos",
      labelEs: "Estados Unidos",
    ),
    DialectOption(
      id: "es-ES",
      language: "es",
      labelPt: "Espanha",
      labelEs: "España",
    ),
  ];

  static List<CountryOption> countriesFor(String language) {
    return countries.where((item) => item.language == language).toList();
  }

  static CountryOption country(String code, {String? language}) {
    final matches = countries
        .where((item) => item.code == code.toUpperCase())
        .toList();
    if (matches.isEmpty) return countries.first;
    if (language == null) return matches.first;
    return matches.firstWhere(
      (item) => item.language == language,
      orElse: () => matches.first,
    );
  }

  static String countryForDialect(String dialect) {
    for (final country in countries) {
      if (country.dialect == dialect) return country.code;
    }
    return dialect.startsWith("es") ? "MX" : "BR";
  }

  static DialectOption dialect(String id) {
    return dialects.firstWhere(
      (item) => item.id == id,
      orElse: () => dialects.first,
    );
  }
}
