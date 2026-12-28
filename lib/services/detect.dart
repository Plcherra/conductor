const _portugueseMarkers = [
  "preciso",
  "quero",
  "minha",
  "meu",
  "você",
  "voce",
  "não",
  "nao",
  "obrigado",
  "carteira",
  "motorista",
  "horário",
  "horario",
  "marcar",
  "renovar",
  "consulta",
  "formulário",
  "formulario",
  "ajuda",
  "olá",
];

const _spanishMarkers = [
  "necesito",
  "quiero",
  "usted",
  "gracias",
  "cita",
  "licencia",
  "conducir",
  "hacer una",
  "buenos",
  "hola",
];

int _score(String text, List<String> markers) {
  return markers.fold(
    0,
    (total, marker) => text.contains(marker) ? total + 1 : total,
  );
}

String detectLanguage(String input, {String fallback = "pt"}) {
  final text = " ${input.toLowerCase()} ";
  var pt = _score(text, _portugueseMarkers);
  var es = _score(text, _spanishMarkers);

  if (text.contains("ção") ||
      text.contains("não") ||
      text.contains("você") ||
      text.contains("minha")) {
    pt += 2;
  }
  if (text.contains("ñ") ||
      text.contains("¿") ||
      text.contains("necesito") ||
      text.contains("cita")) {
    es += 2;
  }

  if (pt == 0 && es == 0) return fallback;
  if (es > pt) return "es";
  if (pt > es) return "pt";
  return fallback;
}

String detectIntent(String input) {
  final text = input.toLowerCase();
  if (RegExp(
    r"renov|carteira|licen[cç]ia|driver.?s? license|motorista|conducir",
  ).hasMatch(text)) {
    return "rmv_renewal";
  }
  if (RegExp(r"rmv|registry of motor|dmv").hasMatch(text)) {
    return "rmv_appointment";
  }
  if (RegExp(r"cl[ií]nica|m[eé]dico|doctor|consulta|hospital|sa[uú]de|salud")
      .hasMatch(text)) {
    return "clinic_appointment";
  }
  if (RegExp(
    r"prefeitura|ayuntamiento|imigra|uscis|social security|irs|governo|gobierno",
  ).hasMatch(text)) {
    return "government_office";
  }
  if (RegExp(r"formul[aá]rio|formulario|preencher|llenar|documento")
      .hasMatch(text)) {
    return "form_help";
  }
  if (RegExp(r"^(oi|ol[aá]|hola|hello|hi|bom dia|boa tarde|buenos)")
      .hasMatch(text.trim())) {
    return "greeting";
  }
  return "general_help";
}
