class ConductorSkill {
  const ConductorSkill({
    required this.id,
    required this.titlePt,
    required this.titleEs,
    required this.bodyPt,
    required this.bodyEs,
    required this.promptPt,
    required this.promptEs,
  });

  final String id;
  final String titlePt;
  final String titleEs;
  final String bodyPt;
  final String bodyEs;
  final String promptPt;
  final String promptEs;

  String title(String language) => language == "es" ? titleEs : titlePt;
  String body(String language) => language == "es" ? bodyEs : bodyPt;
  String prompt(String language) => language == "es" ? promptEs : promptPt;
}

class SkillCatalog {
  const SkillCatalog._();

  static const all = <ConductorSkill>[
    ConductorSkill(
      id: "call-script",
      titlePt: "Preparar uma ligação",
      titleEs: "Preparar una llamada",
      bodyPt: "Monta o que dizer em inglês, no seu jeito de falar.",
      bodyEs: "Arma lo que debes decir en inglés, con tu forma de hablar.",
      promptPt: "Prepare a ligação em inglês.",
      promptEs: "Prepara la llamada en inglés.",
    ),
    ConductorSkill(
      id: "interpreter",
      titlePt: "Pedir intérprete",
      titleEs: "Pedir intérprete",
      bodyPt: "Ensina a pedir ajuda no seu idioma durante o atendimento.",
      bodyEs: "Enseña a pedir ayuda en tu idioma durante la atención.",
      promptPt: "Como peço um intérprete em português?",
      promptEs: "¿Cómo pido un intérprete en español?",
    ),
    ConductorSkill(
      id: "forms",
      titlePt: "Entender um formulário",
      titleEs: "Entender un formulario",
      bodyPt: "Explica os campos sem pedir números completos de documentos.",
      bodyEs: "Explica los campos sin pedir números completos de documentos.",
      promptPt: "Preciso de ajuda com um formulário.",
      promptEs: "Necesito ayuda con un formulario.",
    ),
  ];
}
