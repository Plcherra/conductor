class ConnectableAccount {
  const ConnectableAccount({
    required this.id,
    required this.title,
    required this.bodyPt,
    required this.bodyEs,
    required this.canSampleConnect,
  });

  final String id;
  final String title;
  final String bodyPt;
  final String bodyEs;
  final bool canSampleConnect;

  String body(String language) => language == "es" ? bodyEs : bodyPt;
}

class ConnectableCatalog {
  const ConnectableCatalog._();

  static const all = <ConnectableAccount>[
    ConnectableAccount(
      id: "gmail",
      title: "Gmail",
      bodyPt: "A conexão real usa a autorização do Google. Sem essa chave, o Conductor mostra um exemplo de avisos do RMV, USCIS e consultas.",
      bodyEs: "La conexión real usa la autorización de Google. Sin esa clave, Conductor muestra un ejemplo de avisos del RMV, USCIS y citas.",
      canSampleConnect: true,
    ),
    ConnectableAccount(
      id: "outlook",
      title: "Outlook",
      bodyPt: "A conexão real usa a autorização da Microsoft. Sem essa chave, o Conductor mostra um exemplo de e-mails de órgãos e clínicas.",
      bodyEs: "La conexión real usa la autorización de Microsoft. Sin esa clave, Conductor muestra un ejemplo de correos de oficinas y clínicas.",
      canSampleConnect: true,
    ),
    ConnectableAccount(
      id: "yahoo",
      title: "Yahoo Mail",
      bodyPt: "A conexão real usa a autorização do Yahoo. Sem essa chave, o Conductor mostra um exemplo de avisos de órgãos e clínicas.",
      bodyEs: "La conexión real usa la autorización de Yahoo. Sin esa clave, Conductor muestra un ejemplo de avisos de oficinas y clínicas.",
      canSampleConnect: true,
    ),
    ConnectableAccount(
      id: "google-calendar",
      title: "Google Calendar",
      bodyPt: "Serve para guardar horários do RMV, da clínica e de imigração. Sem a chave do Google, o Conductor mostra um exemplo de agenda.",
      bodyEs: "Sirve para guardar citas del RMV, de la clínica y de inmigración. Sin la clave de Google, Conductor muestra un ejemplo de agenda.",
      canSampleConnect: true,
    ),
    ConnectableAccount(
      id: "mychart-records",
      title: "MyChart",
      bodyPt: "A conexão real de prontuário usa o login oficial do hospital e o registro Epic. Enquanto isso, abra o portal e volte para o Conductor continuar.",
      bodyEs: "La conexión real del expediente usa el login oficial del hospital y el registro de Epic. Mientras tanto, abre el portal y vuelve para que Conductor continúe.",
      canSampleConnect: false,
    ),
    ConnectableAccount(
      id: "masshealth-records",
      title: "MassHealth",
      bodyPt: "A API oficial pode compartilhar dados de cobertura depois que o MassHealth aprovar o app. Pedidos e renovações continuam no MA Login.",
      bodyEs: "La API oficial puede compartir datos de cobertura cuando MassHealth apruebe la app. Las solicitudes y renovaciones siguen en MA Login.",
      canSampleConnect: false,
    ),
    ConnectableAccount(
      id: "icloud",
      title: "iCloud Mail",
      bodyPt: "A Apple não oferece conexão de e-mail para outros apps. Use Gmail ou Outlook, ou cole o aviso aqui no chat.",
      bodyEs: "Apple no ofrece conexión de correo para otras apps. Usa Gmail u Outlook, o pega el aviso aquí en el chat.",
      canSampleConnect: false,
    ),
  ];
}
