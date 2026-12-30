const PORTUGUESE_MARKERS = [
  "preciso",
  "quero",
  "minha",
  "meu",
  "você",
  "voce",
  "não",
  "nao",
  "obrigado",
  "obrigada",
  "carteira",
  "motorista",
  "horário",
  "horario",
  "marcar",
  "renovar",
  "clínica",
  "clinica",
  "consulta",
  "formulário",
  "formulario",
  "ajuda",
  "por favor",
  "olá",
  "ola",
  "bom dia",
  "boa tarde",
];

const SPANISH_MARKERS = [
  "necesito",
  "quiero",
  "mi ",
  "usted",
  "gracias",
  "cita",
  "clínica",
  "clinica",
  "licencia",
  "conducir",
  "renovar",
  "horario",
  "oficina",
  "formulario",
  "ayuda",
  "por favor",
  "hola",
  "buenos días",
  "buenos dias",
  "buenas tardes",
  "hacer una",
];

const ENGLISH_MARKERS = [
  "i need",
  "i want",
  "please",
  "appointment",
  "license",
  "driver",
  "clinic",
  "help me",
  "hello",
];

function score(text, markers) {
  return markers.reduce((total, marker) => (text.includes(marker) ? total + 1 : total), 0);
}

export function detectLanguage(input, fallback = "pt") {
  const text = ` ${String(input || "").toLowerCase()} `;
  const scores = {
    pt: score(text, PORTUGUESE_MARKERS),
    es: score(text, SPANISH_MARKERS),
    en: score(text, ENGLISH_MARKERS),
  };

  if (text.includes("ção") || text.includes("ões") || text.includes("não") || text.includes("você")) {
    scores.pt += 2;
  }
  if (text.includes("ñ") || text.includes("¿") || text.includes("necesito") || text.includes("cita")) {
    scores.es += 2;
  }

  const ranked = Object.entries(scores).sort((a, b) => b[1] - a[1]);
  if (ranked[0][1] === 0) return fallback;
  if (ranked[0][1] === ranked[1][1] && fallback) return fallback;
  return ranked[0][0];
}

const STATE_NAMES = [
  ["AL", ["alabama"]],
  ["AK", ["alaska"]],
  ["AZ", ["arizona"]],
  ["AR", ["arkansas"]],
  ["CA", ["california", "califórnia"]],
  ["CO", ["colorado"]],
  ["CT", ["connecticut"]],
  ["DE", ["delaware"]],
  ["DC", ["district of columbia", "washington dc", "washington, dc"]],
  ["FL", ["florida", "flórida"]],
  ["GA", ["georgia", "geórgia"]],
  ["HI", ["hawaii", "havaí"]],
  ["ID", ["idaho"]],
  ["IL", ["illinois"]],
  ["IN", ["indiana"]],
  ["IA", ["iowa"]],
  ["KS", ["kansas"]],
  ["KY", ["kentucky"]],
  ["LA", ["louisiana", "luisiana"]],
  ["ME", ["maine"]],
  ["MD", ["maryland"]],
  ["MA", ["massachusetts"]],
  ["MI", ["michigan"]],
  ["MN", ["minnesota"]],
  ["MS", ["mississippi"]],
  ["MO", ["missouri"]],
  ["MT", ["montana"]],
  ["NE", ["nebraska"]],
  ["NV", ["nevada"]],
  ["NH", ["new hampshire"]],
  ["NJ", ["new jersey", "nova jersey", "nueva jersey"]],
  ["NM", ["new mexico", "novo méxico", "nuevo méxico", "nuevo mexico"]],
  ["NY", ["new york", "nova york", "nueva york"]],
  ["NC", ["north carolina", "carolina do norte", "carolina del norte"]],
  ["ND", ["north dakota", "dakota do norte", "dakota del norte"]],
  ["OH", ["ohio"]],
  ["OK", ["oklahoma"]],
  ["OR", ["oregon"]],
  ["PA", ["pennsylvania", "pensilvânia", "pensilvania"]],
  ["RI", ["rhode island"]],
  ["SC", ["south carolina", "carolina do sul", "carolina del sur"]],
  ["SD", ["south dakota", "dakota do sul", "dakota del sur"]],
  ["TN", ["tennessee"]],
  ["TX", ["texas"]],
  ["UT", ["utah"]],
  ["VT", ["vermont"]],
  ["VA", ["virginia", "virgínia"]],
  ["WA", ["washington", "washington state", "estado de washington"]],
  ["WV", ["west virginia", "virgínia ocidental", "virginia occidental"]],
  ["WI", ["wisconsin"]],
  ["WY", ["wyoming"]],
];

export function detectStateCode(input) {
  const text = ` ${String(input || "").toLowerCase()} `;
  let match = null;
  let longest = 0;
  for (const [code, names] of STATE_NAMES) {
    for (const name of names) {
      if (name.length >= 4 && text.includes(name) && name.length > longest) {
        match = code;
        longest = name.length;
      }
    }
  }
  return match;
}

const INTENT_RULES = [
  {
    intent: "mychart",
    patterns: [/mychart/, /my chart/],
  },
  {
    intent: "masshealth",
    patterns: [/masshealth/, /mass health/, /mahix/],
  },
  {
    intent: "rmv_renewal",
    patterns: [
      /renov/,
      /carteira/,
      /licen[cç]ia/,
      /driver.?s? license/,
      /motorista/,
      /conducir/,
    ],
  },
  {
    intent: "rmv_appointment",
    patterns: [/rmv/, /registry of motor/, /dmv/, /detran/],
  },
  {
    intent: "clinic_appointment",
    patterns: [/cl[ií]nica/, /\bclinic\b/, /m[eé]dico/, /doctor/, /consulta/, /hospital/, /sa[uú]de/, /salud/],
  },
  {
    intent: "government_office",
    patterns: [
      /prefeitura/,
      /ayuntamiento/,
      /imigra/,
      /uscis/,
      /social security/,
      /seguro social/,
      /inss/,
      /irs/,
      /imposto/,
      /impuesto/,
      /governo/,
      /gobierno/,
      /cart[oó]rio/,
    ],
  },
  {
    intent: "form_help",
    patterns: [/formul[aá]rio/, /formulario/, /preencher/, /llenar/, /documento/, /papelada/, /application/],
  },
  {
    intent: "greeting",
    patterns: [/^(oi|ol[aá]|hola|hello|hi|bom dia|boa tarde|buenos d[ií]as)\b/],
  },
];

export function detectIntent(input) {
  const text = String(input || "").toLowerCase();
  if (/placa|plate|registration|registro do carro|matr[ií]cula/.test(text)) {
    return "plate_renewal";
  }
  if (/uscis|caso de imigra|caso de inmigra|receipt number|n[uú]mero do recibo/.test(text)) {
    return "uscis_case";
  }
  if (/mychart|my chart/.test(text)) return "mychart";
  if (/masshealth|mass health|mahix/.test(text)) return "masshealth";
  const state = detectStateCode(input);
  const licenseTalk = /renov|carteira|licen[cç]ia|driver.?s? license|motorista|conducir|dmv|rmv/.test(text);
  if (state && state !== "MA" && licenseTalk) return "dmv_other";
  if (/\bdmv\b/.test(text) && !/rmv|massachusetts|mass\.gov/.test(text)) return "dmv_other";
  for (const rule of INTENT_RULES) {
    if (rule.intent === "mychart" || rule.intent === "masshealth") continue;
    if (rule.patterns.some((pattern) => pattern.test(text))) {
      return rule.intent;
    }
  }
  return "general_help";
}
