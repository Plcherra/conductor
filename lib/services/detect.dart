import "../features/tasks/state_dmvs.dart";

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

const _englishMarkers = [
  "i need",
  "i want",
  "please",
  "appointment",
  "license",
  "driver",
  "help me",
  "hello",
  "renew",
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
  var en = _score(text, _englishMarkers);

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

  if (pt == 0 && es == 0 && en == 0) return fallback;
  if (es > pt && es > en) return "es";
  if (pt > es && pt > en) return "pt";
  if (en > pt && en > es) return "en";
  return fallback;
}

String? detectStateCode(String input) => StateDmvs.detect(input)?.code;

String detectIntent(String input) {
  final text = input.toLowerCase();
  if (RegExp(r"placa|plate|registration|registro do carro|matr[ií]cula")
      .hasMatch(text)) {
    return "plate_renewal";
  }
  if (RegExp(
    r"uscis|caso de imigra|caso de inmigra|receipt number|n[uú]mero do recibo",
  ).hasMatch(text)) {
    return "uscis_case";
  }
  if (RegExp(r"mychart|my chart").hasMatch(text)) {
    return "mychart";
  }
  if (RegExp(r"masshealth|mass health|mahix").hasMatch(text)) {
    return "masshealth";
  }
  final state = StateDmvs.detect(input);
  final licenseTalk = RegExp(
    r"renov|carteira|licen[cç]ia|driver.?s? license|motorista|conducir|dmv|rmv",
  ).hasMatch(text);
  if (state != null && state.code != "MA" && licenseTalk) {
    return "dmv_other";
  }
  if (RegExp(r"\bdmv\b").hasMatch(text) &&
      !RegExp(r"rmv|massachusetts|mass\.gov").hasMatch(text)) {
    return "dmv_other";
  }
  if (RegExp(
    r"renov|carteira|licen[cç]ia|driver.?s? license|motorista|conducir",
  ).hasMatch(text)) {
    return "rmv_renewal";
  }
  if (RegExp(r"rmv|registry of motor|dmv").hasMatch(text)) {
    return "rmv_appointment";
  }
  if (RegExp(
    r"cl[ií]nica|\bclinic\b|m[eé]dico|doctor|consulta|hospital|sa[uú]de|salud",
  ).hasMatch(text)) {
    return "clinic_appointment";
  }
  if (RegExp(
    r"prefeitura|ayuntamiento|imigra|uscis|social security|irs|governo|gobierno",
  ).hasMatch(text)) {
    return "government_office";
  }
  if (RegExp(r"formul[aá]rio|formulario|preencher|llenar|documento|\bform\b")
      .hasMatch(text)) {
    return "form_help";
  }
  if (RegExp(r"^(oi|ol[aá]|hola|hello|hi|bom dia|boa tarde|buenos)")
      .hasMatch(text.trim())) {
    return "greeting";
  }
  return "general_help";
}
