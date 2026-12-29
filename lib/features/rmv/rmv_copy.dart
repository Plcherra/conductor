class RmvCopy {
  const RmvCopy({
    required this.prepareRenewal,
    required this.callRmv,
    required this.openMyRmv,
    required this.formTitle,
    required this.formIntro,
    required this.privacyNote,
    required this.fullName,
    required this.city,
    required this.expires,
    required this.hasAccount,
    required this.yes,
    required this.no,
    required this.unsure,
    required this.realId,
    required this.standard,
    required this.documents,
    required this.docId,
    required this.docAddress,
    required this.docLicense,
    required this.savePacket,
    required this.packetTitle,
    required this.packetIntro,
    required this.openOfficial,
    required this.callTitle,
    required this.callIntro,
    required this.practice,
    required this.dialNow,
    required this.copyNumber,
    required this.numberCopied,
    required this.practiceTitle,
    required this.rmvSays,
    required this.youSay,
    required this.nextLine,
    required this.practiceDone,
    required this.cannotOpen,
    required this.back,
    required this.continueLabel,
  });

  final String prepareRenewal;
  final String callRmv;
  final String openMyRmv;
  final String formTitle;
  final String formIntro;
  final String privacyNote;
  final String fullName;
  final String city;
  final String expires;
  final String hasAccount;
  final String yes;
  final String no;
  final String unsure;
  final String realId;
  final String standard;
  final String documents;
  final String docId;
  final String docAddress;
  final String docLicense;
  final String savePacket;
  final String packetTitle;
  final String packetIntro;
  final String openOfficial;
  final String callTitle;
  final String callIntro;
  final String practice;
  final String dialNow;
  final String copyNumber;
  final String numberCopied;
  final String practiceTitle;
  final String rmvSays;
  final String youSay;
  final String nextLine;
  final String practiceDone;
  final String cannotOpen;
  final String back;
  final String continueLabel;

  static RmvCopy of(String language) => language == "es" ? spanish : portuguese;

  static const portuguese = RmvCopy(
    prepareRenewal: "Preparar renovação",
    callRmv: "Ligar para o RMV",
    openMyRmv: "Abrir myRMV",
    formTitle: "Preparar a renovação",
    formIntro: "Preencha só o necessário para chegar preparado. Você mesmo entra no site oficial, faz o login e envia o pedido.",
    privacyNote: "O Conductor não pede senha, número completo da carteira nem Social Security Number. Isso você digita só no site do RMV.",
    fullName: "Nome completo",
    city: "Cidade em Massachusetts",
    expires: "Validade da carteira",
    hasAccount: "Você já tem conta MyMassGov?",
    yes: "Sim",
    no: "Não",
    unsure: "Não sei",
    realId: "Quero REAL ID",
    standard: "Manter a licença atual",
    documents: "Documentos que você já tem",
    docId: "Identidade com foto ou passaporte",
    docAddress: "Dois comprovantes de endereço",
    docLicense: "Carteira atual",
    savePacket: "Montar o pacote",
    packetTitle: "Seu pacote para o myRMV",
    packetIntro:
        "Use esta lista no site oficial. O login e o envio ficam com você.",
    openOfficial: "Abrir o site oficial do RMV",
    callTitle: "Ligar para o RMV",
    callIntro: "A ligação sai do seu telefone para o número oficial. O Conductor não assume o aparelho e não fala no seu lugar.",
    practice: "Treinar a ligação",
    dialNow: "Ligar agora",
    copyNumber: "Copiar número",
    numberCopied: "Número copiado",
    practiceTitle: "Treino da ligação",
    rmvSays: "O RMV diz",
    youSay: "Você diz",
    nextLine: "Próxima fala",
    practiceDone:
        "Treino concluído. Quando estiver pronto, ligue do seu telefone.",
    cannotOpen:
        "Não consegui abrir isso neste aparelho. Copie o link ou o número.",
    back: "Voltar",
    continueLabel: "Continuar",
  );

  static const spanish = RmvCopy(
    prepareRenewal: "Preparar renovación",
    callRmv: "Llamar al RMV",
    openMyRmv: "Abrir myRMV",
    formTitle: "Preparar la renovación",
    formIntro: "Completa solo lo necesario para llegar preparado. Tú entras al sitio oficial, inicias sesión y envías la solicitud.",
    privacyNote: "Conductor no pide contraseña, número completo de la licencia ni Social Security Number. Eso lo escribes solo en el sitio del RMV.",
    fullName: "Nombre completo",
    city: "Ciudad en Massachusetts",
    expires: "Vencimiento de la licencia",
    hasAccount: "¿Ya tienes cuenta MyMassGov?",
    yes: "Sí",
    no: "No",
    unsure: "No sé",
    realId: "Quiero REAL ID",
    standard: "Mantener la licencia actual",
    documents: "Documentos que ya tienes",
    docId: "Identificación con foto o pasaporte",
    docAddress: "Dos comprobantes de domicilio",
    docLicense: "Licencia actual",
    savePacket: "Armar el paquete",
    packetTitle: "Tu paquete para myRMV",
    packetIntro: "Usa esta lista en el sitio oficial. El inicio de sesión y el envío quedan contigo.",
    openOfficial: "Abrir el sitio oficial del RMV",
    callTitle: "Llamar al RMV",
    callIntro: "La llamada sale de tu teléfono al número oficial. Conductor no toma el aparato y no habla por ti.",
    practice: "Practicar la llamada",
    dialNow: "Llamar ahora",
    copyNumber: "Copiar número",
    numberCopied: "Número copiado",
    practiceTitle: "Práctica de la llamada",
    rmvSays: "El RMV dice",
    youSay: "Tú dices",
    nextLine: "Siguiente frase",
    practiceDone:
        "Práctica terminada. Cuando estés listo, llama desde tu teléfono.",
    cannotOpen:
        "No pude abrir esto en este aparato. Copia el enlace o el número.",
    back: "Volver",
    continueLabel: "Continuar",
  );
}
