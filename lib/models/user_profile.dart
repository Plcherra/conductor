class UserProfile {
  const UserProfile({
    required this.displayName,
    required this.language,
    required this.dialect,
    required this.stateCode,
    required this.completed,
  });

  final String displayName;
  final String language;
  final String dialect;
  final String stateCode;
  final bool completed;

  static const empty = UserProfile(
    displayName: "",
    language: "pt",
    dialect: "pt-BR",
    stateCode: "MA",
    completed: false,
  );

  UserProfile copyWith({
    String? displayName,
    String? language,
    String? dialect,
    String? stateCode,
    bool? completed,
  }) {
    return UserProfile(
      displayName: displayName ?? this.displayName,
      language: language ?? this.language,
      dialect: dialect ?? this.dialect,
      stateCode: stateCode ?? this.stateCode,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toJson() => {
    "displayName": displayName,
    "language": language,
    "dialect": dialect,
    "stateCode": stateCode,
    "completed": completed,
  };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      displayName: json["displayName"] as String? ?? "",
      language: json["language"] == "es" ? "es" : "pt",
      dialect: json["dialect"] as String? ?? "pt-BR",
      stateCode: (json["stateCode"] as String? ?? "MA").toUpperCase(),
      completed: json["completed"] == true,
    );
  }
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

  static const dialects = <DialectOption>[
    DialectOption(
      id: "pt-BR",
      language: "pt",
      labelPt: "Português do Brasil",
      labelEs: "Portugués de Brasil",
    ),
    DialectOption(
      id: "pt-PT",
      language: "pt",
      labelPt: "Português de Portugal",
      labelEs: "Portugués de Portugal",
    ),
    DialectOption(
      id: "pt-CV",
      language: "pt",
      labelPt: "Português de Cabo Verde",
      labelEs: "Portugués de Cabo Verde",
    ),
    DialectOption(
      id: "es-MX",
      language: "es",
      labelPt: "Espanhol do México",
      labelEs: "Español de México",
    ),
    DialectOption(
      id: "es-PR",
      language: "es",
      labelPt: "Espanhol do Caribe",
      labelEs: "Español del Caribe",
    ),
    DialectOption(
      id: "es-DO",
      language: "es",
      labelPt: "Espanhol dominicano",
      labelEs: "Español dominicano",
    ),
    DialectOption(
      id: "es-SV",
      language: "es",
      labelPt: "Espanhol da América Central",
      labelEs: "Español de Centroamérica",
    ),
    DialectOption(
      id: "es-US",
      language: "es",
      labelPt: "Espanhol dos EUA",
      labelEs: "Español de EE. UU.",
    ),
    DialectOption(
      id: "es-ES",
      language: "es",
      labelPt: "Espanhol da Espanha",
      labelEs: "Español de España",
    ),
  ];

  static List<DialectOption> dialectsFor(String language) {
    return dialects.where((item) => item.language == language).toList();
  }

  static DialectOption dialect(String id) {
    return dialects.firstWhere(
      (item) => item.id == id,
      orElse: () => dialects.first,
    );
  }
}
