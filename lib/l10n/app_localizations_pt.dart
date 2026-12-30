// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appName => 'Elpis';

  @override
  String get tagline => 'Seu guia calmo para a vida nos EUA';

  @override
  String get emptyTitle => 'Como posso ajudar hoje?';

  @override
  String get emptyBody =>
      'Fale no seu idioma. Posso ajudar com RMV, DMV de outros estados, MyChart, MassHealth e ligações em inglês.';

  @override
  String get composerHint => 'Escreva aqui';

  @override
  String get send => 'Enviar';

  @override
  String get history => 'Conversas';

  @override
  String get newChat => 'Nova conversa';

  @override
  String get historyEmpty => 'Suas conversas aparecem aqui.';

  @override
  String get nextSteps => 'Próximos passos';

  @override
  String get englishScript => 'Na ligação, diga';

  @override
  String get copyScript => 'Copiar';

  @override
  String get copied => 'Roteiro copiado';

  @override
  String get voiceSoon =>
      'A voz chega em breve. Por agora, escreva no seu idioma.';

  @override
  String get voice => 'Voz';

  @override
  String get localMode => 'Assistente local';

  @override
  String get connectedMode => 'Conectado';

  @override
  String get errorRetry => 'Não consegui responder agora. Tente de novo.';

  @override
  String get thinking => 'Elpis está pensando';

  @override
  String get tryExample => 'Experimente um exemplo';

  @override
  String get saveFailed => 'Não foi possível salvar a conversa. Tente de novo.';

  @override
  String get syncFailed =>
      'Não foi possível sincronizar as conversas. Tente de novo.';

  @override
  String get retry => 'Tentar de novo';

  @override
  String get navChat => 'Conversa';

  @override
  String get navServices => 'Serviços';

  @override
  String get navAccounts => 'Contas';

  @override
  String get navProfile => 'Conta';

  @override
  String get accountsAndConnections => 'Contas e conexões';

  @override
  String get myProfile => 'Meu perfil';

  @override
  String get more => 'Mais';

  @override
  String get skills => 'Habilidades';

  @override
  String get services => 'Serviços';

  @override
  String get serverFallback =>
      'O servidor não respondeu. O Elpis usou o assistente local.';

  @override
  String get chooseLanguage => 'Escolha seu idioma';

  @override
  String get onboardingIntro =>
      'O idioma, o país e o estado ajudam o Elpis a entender você.';

  @override
  String get yourAccount => 'Sua conta';

  @override
  String get yourProfile => 'Seu perfil';

  @override
  String get signOut => 'Sair';

  @override
  String get back => 'Voltar';

  @override
  String get language => 'Idioma';

  @override
  String get continueLabel => 'Continuar';

  @override
  String get enterElpis => 'Entrar no Elpis';

  @override
  String get whatName => 'Como podemos chamar você?';

  @override
  String get nameLabel => 'Nome';

  @override
  String get profileStaysPrivate =>
      'Este perfil fica na sua conta do Elpis. O Elpis não pede a senha de outros sites.';

  @override
  String get whichCountry => 'De qual país você é?';

  @override
  String get countryHelps =>
      'O país ajuda o Elpis a entender o seu jeito de falar.';

  @override
  String get whichState => 'Em qual estado dos EUA você mora?';

  @override
  String get stateHelps =>
      'O DMV, o seguro e os órgãos mudam conforme o estado.';

  @override
  String get country => 'País';

  @override
  String get state => 'Estado';

  @override
  String get editProfile => 'Editar perfil';

  @override
  String get settings => 'Configurações';

  @override
  String get settingsLanguageHelp =>
      'Este idioma vale para o Elpis inteiro. Você pode mudar aqui.';

  @override
  String get privacy => 'Privacidade';

  @override
  String get terms => 'Termos';

  @override
  String get profileSavedHelp =>
      'O Elpis guarda este perfil na sua conta. Ele nunca pede a senha de outros sites.';

  @override
  String get hello => 'Olá';

  @override
  String helloName(String name) {
    return 'Olá, $name';
  }

  @override
  String get hubIntro =>
      'Escolha uma habilidade ou um serviço, ou entre em uma conta oficial.';

  @override
  String get talkToElpis => 'Falar com o Elpis';

  @override
  String get officialAccounts => 'Contas oficiais';

  @override
  String get createAccount => 'Criar conta';

  @override
  String get signIn => 'Entrar';

  @override
  String get email => 'E-mail';

  @override
  String get password => 'Senha';

  @override
  String get confirmPassword => 'Confirmar senha';

  @override
  String get pleaseWait => 'Aguarde...';

  @override
  String get sendLink => 'Enviar link';

  @override
  String get savePassword => 'Salvar senha';

  @override
  String get forgotPassword => 'Esqueci minha senha';

  @override
  String get invalidEmail => 'Digite um e-mail válido.';

  @override
  String get passwordMin => 'A senha precisa de pelo menos 8 caracteres.';

  @override
  String get passwordMismatch => 'As senhas não conferem.';

  @override
  String get confirmEmailThenSignIn =>
      'Confira o e-mail para confirmar a conta e depois entre.';

  @override
  String get resetEmailSent =>
      'Se essa conta existir, enviamos um link para criar uma nova senha.';

  @override
  String get createNewPassword => 'Crie uma nova senha.';

  @override
  String get resetIntro =>
      'Digite seu e-mail e enviamos um link para criar uma nova senha.';

  @override
  String get signInIntro =>
      'Entre com a sua conta. Suas conversas e o seu perfil ficam só com você.';

  @override
  String get createIntro =>
      'Crie sua conta. Suas conversas e o seu perfil ficam só com você.';

  @override
  String get authPrivacy =>
      'O Elpis guarda a senha desta conta. Ele nunca pede a senha do RMV, do MyChart, do MassHealth nem do e-mail.';

  @override
  String get wrongCredentials => 'E-mail ou senha incorretos.';

  @override
  String get rateLimited =>
      'Houve tentativas demais. Espere um momento e tente de novo.';

  @override
  String get confirmEmailFirst => 'Confirme o e-mail antes de entrar.';

  @override
  String get emailAlreadyRegistered =>
      'Esse e-mail já tem uma conta. Entre com ela.';

  @override
  String get couldNotComplete => 'Não foi possível concluir. Tente de novo.';

  @override
  String get accountsSyncFailed =>
      'Não foi possível sincronizar as contas. Tente de novo.';

  @override
  String get linkedSaveFailed =>
      'Não foi possível salvar a conta conectada. Tente de novo.';

  @override
  String get connectionsIntro =>
      'Algumas contas podem ser conectadas com permissão oficial. O RMV e o DMV não. Nessas, você entra no site oficial e o Elpis continua a tarefa quando você volta.';

  @override
  String get canConnect => 'Podem ser conectadas';

  @override
  String get officialSites => 'Sites oficiais';

  @override
  String get sampleConnected =>
      'Exemplo conectado. Os dados reais chegam quando existir a autorização oficial.';

  @override
  String get removeSample => 'Tirar exemplo';

  @override
  String get connectSample => 'Conectar exemplo';

  @override
  String get noRealConnectionYet =>
      'Ainda não há conexão real neste protótipo.';

  @override
  String get sampleCalendar => 'Exemplo: horário do RMV na terça às 10:00.';

  @override
  String get sampleMail =>
      'Exemplo: o RMV enviou o link para escolher data e hora. Esse link vence em 24 horas.';

  @override
  String get start => 'Começar';

  @override
  String get uscisOpened =>
      'Você abriu o Case Status oficial. Volte e diga o que aconteceu.';

  @override
  String get uscisChecked => 'Você consultou o status no site oficial.';

  @override
  String get uscisBlocked =>
      'Você não conseguiu consultar. O Elpis pode preparar a ligação.';

  @override
  String get uscisIdle =>
      'Ainda não começou. O Case Status é público e não pede conta.';

  @override
  String get loginOpened =>
      'Você abriu o login oficial. Volte e diga o que aconteceu.';

  @override
  String get loginSignedIn =>
      'Você entrou no site oficial. O envio continua lá.';

  @override
  String get loginBlocked =>
      'Você não conseguiu entrar. O Elpis pode preparar a ligação.';

  @override
  String get loginNoAccount => 'Ainda não há conta. Crie no site oficial.';

  @override
  String get loginIdle => 'Ainda não começou. O login fica no site oficial.';

  @override
  String get gmailBody =>
      'Conecte o Gmail para o Elpis ler e-mails recentes e explicar uma mensagem no seu idioma. Você entra com o Google. O Elpis nunca pede a senha do Gmail e não pode enviar nem apagar e-mails.';

  @override
  String get outlookBody =>
      'A conexão real usa a autorização da Microsoft. Sem essa chave, o Elpis mostra um exemplo de e-mails de órgãos e clínicas.';

  @override
  String get yahooBody =>
      'A conexão real usa a autorização do Yahoo. Sem essa chave, o Elpis mostra um exemplo de avisos de órgãos e clínicas.';

  @override
  String get calendarBody =>
      'Conecte o Google Calendar para o Elpis ver horários do RMV, da clínica e de imigração nos próximos 14 dias. Você entra com o Google. O Elpis nunca pede a senha do Google.';

  @override
  String get mychartRecordsBody =>
      'A conexão real de prontuário usa o login oficial do hospital e o registro Epic. Enquanto isso, abra o portal e volte para o Elpis continuar.';

  @override
  String get masshealthRecordsBody =>
      'A API oficial pode compartilhar dados de cobertura depois que o MassHealth aprovar o app. Pedidos e renovações continuam no MA Login.';

  @override
  String get icloudBody =>
      'A Apple não oferece conexão de e-mail para outros apps. Use Gmail ou Outlook, ou cole o aviso aqui no chat.';

  @override
  String couldNotOpenSite(String url) {
    return 'Não deu para abrir o site. Copie este link: $url';
  }

  @override
  String get uscisPublicIntro =>
      'O Case Status é público. O Elpis não entra na sua conta do USCIS. Quando você voltar, a gente continua a tarefa aqui.';

  @override
  String get officialLoginIntro =>
      'O login acontece no site oficial. O Elpis não recebe a senha. Quando você voltar, a gente continua a tarefa aqui.';

  @override
  String get openOfficialCaseStatus => 'Abra o Case Status oficial.';

  @override
  String get openOfficialLogin => 'Abra o login oficial.';

  @override
  String get pasteReceiptYourself => 'Cole o número do recibo você mesmo.';

  @override
  String get signInYourself => 'Entre você mesmo.';

  @override
  String get comeBackAndTell => 'Volte ao Elpis e diga o que aconteceu.';

  @override
  String get openOfficialCaseStatusButton => 'Abrir Case Status oficial';

  @override
  String get openOfficialLoginButton => 'Abrir login oficial';

  @override
  String get whenYouReturnChoose =>
      'Quando voltar do site oficial, escolha o que aconteceu.';

  @override
  String get alreadyCheckedStatus => 'Já consultei o status';

  @override
  String get managedToSignIn => 'Consegui entrar';

  @override
  String get couldNotCheck => 'Não consegui consultar';

  @override
  String get couldNotSignIn => 'Não consegui entrar';

  @override
  String get noAccountYet => 'Ainda não tenho conta';

  @override
  String get openOfficialAccountPage => 'Abrir página oficial da conta';

  @override
  String get signedInRecorded =>
      'Ficou registrado que você entrou no site oficial. O envio continua lá.';

  @override
  String get createMychartAccount =>
      'Crie a conta no site do seu hospital ou use o código de ativação. Depois volte e toque em Consegui entrar.';

  @override
  String get createMasshealthAccount =>
      'Se você tem menos de 65 anos, crie uma conta MA Login em mahix.org. Depois volte e toque em Consegui entrar.';

  @override
  String get createRmvAccount =>
      'Crie uma conta pessoal MyMassGov e volte ao myRMV. Depois toque em Consegui entrar.';

  @override
  String get uscisNoAccountNeeded =>
      'O Case Status não pede conta. Abra o site oficial, cole o número do recibo e volte.';

  @override
  String get createSsaAccount =>
      'Crie ou entre no my Social Security com Login.gov ou ID.me. Depois volte e toque em Consegui entrar.';

  @override
  String get createDmvAccount =>
      'Crie a conta no site oficial do DMV. Depois volte e toque em Consegui entrar.';

  @override
  String get prepareMasshealth => 'Preparar o MassHealth';

  @override
  String get masshealthPrepIntro =>
      'Você já entrou no site oficial. Anote o que vai fazer. O envio continua no MA Login.';

  @override
  String get prepareMychart => 'Preparar o MyChart';

  @override
  String get mychartPrepIntroSession =>
      'Você já achou o portal. Anote o hospital e o que precisa. O envio continua no MyChart.';

  @override
  String get prepareUscis => 'Preparar o caso USCIS';

  @override
  String get uscisPrepIntro =>
      'Anote o tipo de recado. O número do recibo vai só no site oficial.';

  @override
  String get prepareSsa => 'Preparar o Social Security';

  @override
  String get ssaPrepIntro =>
      'Você já entrou no my Social Security. Anote o que vai fazer. O envio continua no site oficial.';

  @override
  String get prepareDmv => 'Preparar o DMV';

  @override
  String get dmvPrepIntroSession =>
      'Você já entrou no site oficial do DMV. Anote o que vai fazer. O envio continua nesse site.';

  @override
  String packetName(String name) {
    return 'Nome: $name';
  }

  @override
  String packetCity(String city) {
    return 'Cidade: $city';
  }

  @override
  String packetRequest(String detail) {
    return 'Pedido: $detail';
  }

  @override
  String packetExpires(String date) {
    return 'Validade: $date';
  }

  @override
  String get returnMaLogin =>
      'Volte ao MA Login e termine o pedido você mesmo.';

  @override
  String get doNotWriteSsnOrPassword =>
      'Não escreva o SSN nem a senha no Elpis.';

  @override
  String get returnMychart => 'Volte ao MyChart e termine o pedido você mesmo.';

  @override
  String get openCaseStatusPasteReceipt =>
      'Abra o Case Status e cole o número do recibo.';

  @override
  String get unclearNoticeBringToElpis =>
      'Se o recado não estiver claro, traga o texto para o Elpis.';

  @override
  String get returnSsa =>
      'Volte ao my Social Security e termine o pedido você mesmo.';

  @override
  String get doNotWriteSsn => 'Não escreva o SSN no Elpis.';

  @override
  String get returnDmv => 'Volte ao site do DMV e termine o pedido você mesmo.';

  @override
  String get askHelpSigningIn => 'Pedir ajuda para entrar';

  @override
  String get callFromYourPhone =>
      'A ligação sai do seu telefone. O Elpis não fala no seu lugar.';

  @override
  String get skillCallTitle => 'Preparar uma ligação';

  @override
  String get skillCallBody =>
      'Monta o que dizer em inglês, no seu jeito de falar.';

  @override
  String get skillCallPrompt => 'Prepare a ligação em inglês.';

  @override
  String get skillInterpreterTitle => 'Pedir intérprete';

  @override
  String get skillInterpreterBody =>
      'Ensina a pedir ajuda no seu idioma durante o atendimento.';

  @override
  String get skillInterpreterPrompt => 'Como peço um intérprete?';

  @override
  String get skillPlateTitle => 'Renovar a placa';

  @override
  String get skillPlateBody =>
      'Prepara a renovação curta no myRMV. Você entra e paga.';

  @override
  String get skillPlatePrompt => 'Quero renovar a placa do carro.';

  @override
  String get skillAppointmentTitle => 'Marcar horário no RMV';

  @override
  String get skillAppointmentBody =>
      'Prepara o pedido. O horário e o link do e-mail ficam no myRMV.';

  @override
  String get skillAppointmentPrompt => 'Preciso marcar horário no RMV.';

  @override
  String get skillUscisTitle => 'Status do caso USCIS';

  @override
  String get skillUscisBody => 'Abre o Case Status oficial e explica o recado.';

  @override
  String get skillUscisPrompt => 'Quero ver o status do meu caso no USCIS.';

  @override
  String get skillFormsTitle => 'Entender um formulário';

  @override
  String get skillFormsBody =>
      'Explica os campos sem pedir números completos de documentos.';

  @override
  String get skillFormsPrompt => 'Preciso de ajuda com um formulário.';

  @override
  String get pluginPlateTitle => 'Placa do carro';

  @override
  String get pluginPlateBody =>
      'Renovar o registro no myRMV. Você entra e paga.';

  @override
  String get pluginRmvTitle => 'RMV Massachusetts';

  @override
  String get pluginRmvBody =>
      'Renovar a carteira, marcar horário e abrir o myRMV.';

  @override
  String get pluginRmvPrompt =>
      'Quero renovar minha carteira de motorista no RMV.';

  @override
  String get pluginDmvTitle => 'DMV do seu estado';

  @override
  String pluginDmvBody(String state) {
    return 'Renovação e site oficial do DMV de $state.';
  }

  @override
  String get pluginDmvPrompt =>
      'Quero renovar minha carteira de motorista no meu estado.';

  @override
  String get pluginMasshealthBody =>
      'Inscrição, renovação e o telefone oficial.';

  @override
  String get pluginMasshealthPrompt => 'Preciso de ajuda com o MassHealth.';

  @override
  String get pluginHealthTitle => 'Seguro de saúde';

  @override
  String get pluginHealthBody =>
      'O nome do programa muda em cada estado. Eu ajudo a achar o site oficial.';

  @override
  String get pluginHealthPrompt =>
      'Preciso de ajuda com o seguro de saúde do meu estado.';

  @override
  String get pluginMychartBody =>
      'Achar o portal do seu hospital e preparar a ligação.';

  @override
  String get pluginMychartPrompt => 'Preciso entrar no MyChart.';

  @override
  String get pluginClinicTitle => 'Clínica';

  @override
  String get pluginClinicBody => 'Marcar consulta e pedir intérprete.';

  @override
  String get pluginClinicPrompt => 'Preciso marcar uma consulta na clínica.';

  @override
  String get pluginFormsTitle => 'Formulários';

  @override
  String get pluginFormsBody =>
      'Entender campos sem enviar documentos neste chat.';

  @override
  String get suggestPlate => 'Quero renovar a placa do carro.';

  @override
  String get suggestLicense =>
      'Quero renovar minha carteira de motorista no RMV.';

  @override
  String get suggestClinic => 'Preciso marcar uma consulta na clínica.';

  @override
  String get suggestMychart => 'Preciso entrar no MyChart.';

  @override
  String get suggestUscis => 'Quero ver o status do meu caso no USCIS.';

  @override
  String get prepareRenewal => 'Preparar renovação';

  @override
  String get callRmv => 'Ligar para o RMV';

  @override
  String get openMyRmv => 'Abrir myRMV';

  @override
  String get formTitle => 'Preparar a renovação';

  @override
  String get formIntro =>
      'Preencha só o necessário para chegar preparado. Você mesmo entra no site oficial, faz o login e envia o pedido.';

  @override
  String get rmvPrivacyNote =>
      'O Elpis não pede senha, número completo da carteira nem Social Security Number. Isso você digita só no site do RMV.';

  @override
  String get fullName => 'Nome completo';

  @override
  String get cityMa => 'Cidade em Massachusetts';

  @override
  String get licenseExpires => 'Validade da carteira';

  @override
  String get hasMassgovAccount => 'Você já tem conta MyMassGov?';

  @override
  String get yes => 'Sim';

  @override
  String get no => 'Não';

  @override
  String get unsure => 'Não sei';

  @override
  String get wantRealId => 'Quero REAL ID';

  @override
  String get keepCurrentLicense => 'Manter a licença atual';

  @override
  String get documentsYouHave => 'Documentos que você já tem';

  @override
  String get docId => 'Identidade com foto ou passaporte';

  @override
  String get docAddress => 'Dois comprovantes de endereço';

  @override
  String get docLicense => 'Carteira atual';

  @override
  String get savePacket => 'Montar o pacote';

  @override
  String get packetTitleRmv => 'Seu pacote para o myRMV';

  @override
  String get packetIntro =>
      'Use esta lista no site oficial. O login e o envio ficam com você.';

  @override
  String get openOfficialRmv => 'Abrir o site oficial do RMV';

  @override
  String get callTitleRmv => 'Ligar para o RMV';

  @override
  String get callIntroRmv =>
      'A ligação sai do seu telefone para o número oficial. O Elpis não assume o aparelho e não fala no seu lugar.';

  @override
  String get practiceCall => 'Treinar a ligação';

  @override
  String get dialNow => 'Ligar agora';

  @override
  String get copyNumber => 'Copiar número';

  @override
  String get numberCopied => 'Número copiado';

  @override
  String get practiceTitle => 'Treino da ligação';

  @override
  String get rmvSays => 'O RMV diz';

  @override
  String get youSay => 'Você diz';

  @override
  String get nextLine => 'Próxima fala';

  @override
  String get practiceDone =>
      'Treino concluído. Quando estiver pronto, ligue do seu telefone.';

  @override
  String get cannotOpen =>
      'Não consegui abrir isso neste aparelho. Copie o link ou o número.';

  @override
  String get prepareAppointment => 'Preparar o horário';

  @override
  String get alreadyHaveMassgov => 'Você já tem conta MyMassGov.';

  @override
  String get createMassgovBeforeRenew =>
      'Crie uma conta pessoal MyMassGov no site oficial antes de renovar.';

  @override
  String get confirmMassgovWhenOpen =>
      'Confirme se você já tem conta MyMassGov quando abrir o site.';

  @override
  String get realIdPacket =>
      'Você vai pedir REAL ID. Comece online e termine pessoalmente com os documentos.';

  @override
  String get standardRenewalPacket =>
      'Renovação padrão ou REAL ID já existente, se o RMV permitir online.';

  @override
  String get openMyRmvRenewLicense =>
      'Abra mass.gov/myRMV, entre você mesmo e escolha Renew My Driver’s License.';

  @override
  String get typeSensitiveOnRmv =>
      'Digite lá a data de nascimento, o número da carteira e os últimos 4 dígitos do SSN. Não guarde isso no Elpis.';

  @override
  String get payOnOfficialSite =>
      'Pague a taxa no site oficial e guarde a confirmação.';

  @override
  String get appointmentIntro =>
      'Em Massachusetts, o horário do RMV começa no myRMV. O site pede nome, e-mail e telefone, e depois envia um link pessoal que vence em 24 horas. O Elpis prepara o pedido. Você completa o captcha, escolhe o horário e confirma.';

  @override
  String get cityOrAreaMa => 'Cidade ou região em Massachusetts';

  @override
  String get whatYouNeedToDo => 'O que você precisa fazer';

  @override
  String get licenseOrId => 'Carteira ou ID';

  @override
  String get firstLicense => 'Primeira carteira';

  @override
  String get registrationOrTitle => 'Registro ou título';

  @override
  String get appointmentPrivacy =>
      'Não escreva aqui a carteira completa, o SSN nem a senha. Isso fica no site oficial.';

  @override
  String get whenYouOpenMyRmv => 'Quando abrir o myRMV:';

  @override
  String get appointmentStepOpen =>
      'Abra mass.gov/myRMV e escolha Schedule a Service Center Appointment.';

  @override
  String get appointmentStepCaptcha =>
      'Complete o captcha e escreva nome, e-mail e telefone no site oficial.';

  @override
  String appointmentStepChoose(String service) {
    return 'Escolha $service.';
  }

  @override
  String appointmentStepCity(String city) {
    return 'Prefira agências perto de $city. Três opções costumam abrir mais horários.';
  }

  @override
  String get appointmentStepSubmit =>
      'Revise e toque em Submit. Sem isso, o pedido não entra.';

  @override
  String get appointmentStepEmail =>
      'Olhe o e-mail. O link pessoal vence em 24 horas.';

  @override
  String get appointmentWalkIn =>
      'Em muitos serviços de registro, o RMV também atende sem horário. Quem tem horário passa na frente.';

  @override
  String get appointmentServiceRegistration =>
      'o serviço de registro ou título, se o site pedir para uma visita';

  @override
  String get renewPlateTitle => 'Renovar a placa';

  @override
  String get plateIntro =>
      'A renovação da placa em Massachusetts costuma ser curta: entrar, confirmar o veículo, ver a taxa e pagar. O Elpis prepara esses passos. O login, o pagamento e o envio ficam no myRMV.';

  @override
  String get plateNumber => 'Número da placa';

  @override
  String get insuranceActive => 'O seguro do veículo está ativo.';

  @override
  String get noPendingBlocks =>
      'Não há tickets, excise tax nem EZ-Pass pendentes.';

  @override
  String get platePrivacy =>
      'Não escreva aqui a carteira completa nem o SSN. Isso vai só no site oficial. A taxa depende do tipo de placa.';

  @override
  String get plateStepRenew =>
      'Escolha Renew My Registration. Se você não tem carteira nem ID de Massachusetts, use Continue as a guest individual.';

  @override
  String plateStepUse(String plate) {
    return 'Use a placa $plate e o tipo da placa.';
  }

  @override
  String get plateStepConfirm =>
      'Confirme o veículo e o endereço onde ele fica.';

  @override
  String get plateStepPay => 'Veja a taxa oficial e pague você mesmo.';

  @override
  String get plateStepConfirmMail =>
      'Guarde a confirmação. O registro e o adesivo chegam pelo correio.';

  @override
  String get preparePlate => 'Preparar a placa';

  @override
  String get prepareRequest => 'Preparar o pedido';

  @override
  String get call => 'Ligar';

  @override
  String get openOfficialSite => 'Abrir o site oficial';

  @override
  String get chooseState => 'Escolher o estado';

  @override
  String get taskPrivacyNote =>
      'O Elpis não pede senha, número completo de documento nem Social Security Number. Isso você digita só no site oficial.';

  @override
  String get city => 'Cidade';

  @override
  String get whatToResolve => 'O que você precisa resolver';

  @override
  String get packetTitle => 'Seu pacote';

  @override
  String get searchStates => 'Buscar estado';

  @override
  String get noPhone =>
      'O telefone oficial está no site do estado. Abra o site e use o número de lá.';

  @override
  String get theySay => 'Eles dizem';

  @override
  String get mychartPrepIntro =>
      'O MyChart é o portal de cada hospital ou clínica. Anote o nome da organização e o que você precisa. Você entra e envia.';

  @override
  String get findMychartSearch =>
      'Abra Find your MyChart e busque seu hospital ou clínica.';

  @override
  String get signInMychartYourself =>
      'Entre você mesmo com o seu usuário. O Elpis não pede a senha.';

  @override
  String get mychartNoAccount =>
      'Se ainda não tem conta, use o código de ativação ou Sign up no site da sua organização.';

  @override
  String get callAboutMychart => 'Ligar sobre o MyChart';

  @override
  String get mychartCallIntro =>
      'Cada hospital tem o próprio telefone do MyChart. Use o número do seu cartão ou do site da clínica. A ligação sai do seu telefone.';

  @override
  String get masshealthPrepIntroTask =>
      'O MassHealth é o seguro de saúde de Massachusetts. Prepare o que você vai precisar. Você cria a conta, entra e envia.';

  @override
  String get masshealthHaveReady =>
      'Tenha em mãos renda, seguro atual e informações da casa.';

  @override
  String get masshealthMaLogin =>
      'Se você tem menos de 65 anos, o caminho mais rápido é uma conta MA Login em mahix.org.';

  @override
  String get masshealthSsnOfficial =>
      'Digite o SSN e os documentos só no site oficial. Não guarde isso no Elpis.';

  @override
  String get masshealthCallAlso =>
      'Você também pode ligar para 800-841-2900. Há intérprete.';

  @override
  String get callMasshealth => 'Ligar para o MassHealth';

  @override
  String get masshealthCallIntro =>
      'A ligação sai do seu telefone para o centro oficial do MassHealth. O Elpis não fala no seu lugar.';

  @override
  String get yourState => 'o seu estado';

  @override
  String get stateDmv => 'DMV do estado';

  @override
  String packetState(String state) {
    return 'Estado: $state';
  }

  @override
  String dmvPrepIntroTask(String state) {
    return 'Cada estado tem o próprio DMV. Prepare o pedido para $state. Você entra no site oficial e envia.';
  }

  @override
  String openAgencySite(String agency) {
    return 'Abra o site oficial de $agency.';
  }

  @override
  String get dmvSignInYourself =>
      'Entre você mesmo se o estado pedir uma conta. O Elpis não pede a senha.';

  @override
  String get dmvConfirmOnline =>
      'Confirme no site se você pode renovar online ou se precisa de horário.';

  @override
  String get callDmv => 'Ligar para o DMV';

  @override
  String get dmvCallIntro =>
      'O telefone muda em cada estado. Abra o site oficial e ligue do seu telefone.';

  @override
  String profileUsing(String country) {
    return 'Estou usando o seu perfil: $country.';
  }

  @override
  String dmvOtherLead(String state) {
    return 'Vamos resolver isso no DMV de $state. Cada estado tem o próprio site e as próprias regras.';
  }

  @override
  String get scriptIntro =>
      'Aqui está o roteiro em inglês. Você pode ler assim mesmo, ou trocar o que está entre colchetes.';

  @override
  String get scriptFromPrevious =>
      'Este é o roteiro em inglês da conversa anterior.';

  @override
  String get countryBR => 'Brasil';

  @override
  String get countryPT => 'Portugal';

  @override
  String get countryCV => 'Cabo Verde';

  @override
  String get countryAO => 'Angola';

  @override
  String get countryUS => 'Estados Unidos';

  @override
  String get countryMX => 'México';

  @override
  String get countryPR => 'Porto Rico';

  @override
  String get countryDO => 'República Dominicana';

  @override
  String get countrySV => 'El Salvador';

  @override
  String get countryGT => 'Guatemala';

  @override
  String get countryCO => 'Colômbia';

  @override
  String get countryCU => 'Cuba';

  @override
  String get countryES => 'Espanha';

  @override
  String get dialectCaribbean => 'Caribe';

  @override
  String get dialectCentralAmerica => 'América Central';

  @override
  String get comingSoon => 'Em breve.';

  @override
  String get calendarConnect => 'Conectar Google Calendar';

  @override
  String get calendarDisconnect => 'Desconectar Calendar';

  @override
  String get calendarConnected => 'O Google Calendar está conectado.';

  @override
  String get calendarDisconnected => 'O Google Calendar foi desconectado.';

  @override
  String get calendarConnectFailed =>
      'Não foi possível conectar o Google Calendar. Tente de novo.';

  @override
  String get calendarLoadFailed =>
      'Não foi possível carregar os eventos da agenda. Tente de novo.';

  @override
  String get calendarEmpty => 'Nenhum evento nos próximos 14 dias.';

  @override
  String get calendarUpcoming => 'Próximos 14 dias';

  @override
  String get chatRateLimited =>
      'Houve mensagens demais nesta hora. Espere e tente de novo.';

  @override
  String get chatTooLong =>
      'Essa mensagem é longa demais. Encurte e tente de novo.';

  @override
  String get chatUnavailable =>
      'O chat não está disponível agora. Tente mais tarde.';

  @override
  String get chatDuplicate => 'Essa mensagem já foi enviada. Escreva outra.';

  @override
  String get chatUnauthorized => 'Entre de novo para continuar a conversa.';

  @override
  String get showPassword => 'Mostrar senha';

  @override
  String get hidePassword => 'Ocultar senha';

  @override
  String get newPassword => 'Nova senha';

  @override
  String get emailConfirmedWelcome => 'E-mail confirmado, bem-vindo ao Elpis';

  @override
  String get emailConfirmedBody =>
      'Sua conta está pronta. Continue para terminar de configurar o Elpis.';

  @override
  String get authLinkExpiredTitle => 'Este link expirou ou não é válido';

  @override
  String get authLinkExpiredBody =>
      'Peça um novo e-mail de confirmação, ou entre se você já confirmou a conta.';

  @override
  String get resendConfirmation => 'Reenviar e-mail de confirmação';

  @override
  String get confirmationEmailResent =>
      'Se essa conta ainda precisar de confirmação, enviamos um novo e-mail.';

  @override
  String get appearance => 'Aparência';

  @override
  String get appearanceHelp =>
      'Escolha claro, escuro, Elpis, ou siga o ajuste do sistema.';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeElpis => 'Elpis';

  @override
  String get gmailConnect => 'Conectar Gmail';

  @override
  String get gmailAllow => 'Permitir acesso ao Gmail';

  @override
  String get gmailConnected =>
      'O Gmail está conectado. O Elpis pode ler o e-mail e explicar uma mensagem.';

  @override
  String get gmailNeedsScope =>
      'O Google está conectado para a Agenda. Permita o Gmail para o Elpis ler e-mails recentes.';

  @override
  String get gmailDisconnect => 'Desconectar Google';

  @override
  String get gmailSearchHint => 'Buscar e-mail';

  @override
  String get gmailSearch => 'Buscar';

  @override
  String get gmailEmpty => 'Nenhuma mensagem encontrada.';

  @override
  String get gmailLoadFailed =>
      'Não foi possível carregar o Gmail. Tente de novo.';

  @override
  String get gmailRecent => 'E-mails recentes';

  @override
  String get gmailExplain => 'Explicar este e-mail';

  @override
  String gmailExplainPrompt(String subject) {
    return 'Explique este e-mail: $subject';
  }

  @override
  String get voiceListening => 'Ouvindo… Fale no seu idioma.';

  @override
  String get voicePermissionDenied =>
      'O acesso ao microfone foi negado. Você ainda pode escrever no seu idioma.';

  @override
  String get voiceUnavailable =>
      'A entrada de voz não está disponível neste aparelho. Escreva, por favor.';

  @override
  String get voiceStop => 'Parar de ouvir';

  @override
  String get deleteAccount => 'Apagar conta';

  @override
  String get deleteAccountHelp =>
      'Isto apaga para sempre a sua conta Elpis, as conversas, o perfil e o Google Calendar conectado.';

  @override
  String get deleteAccountConfirmTitle => 'Apagar esta conta?';

  @override
  String get deleteAccountConfirmBody =>
      'Isto não pode ser desfeito. As conversas, o perfil e as conexões serão removidos.';

  @override
  String get deleteAccountConfirm => 'Apagar conta';

  @override
  String get deleteAccountCancel => 'Manter conta';

  @override
  String get deleteAccountFailed =>
      'Não foi possível apagar a conta. Tente de novo.';

  @override
  String get deleteAccountBusy => 'Apagando a conta...';

  @override
  String get letterTitle => 'Ler uma carta';

  @override
  String get letterBody =>
      'Fotografe ou envie uma carta em inglês, conta, formulário da escola, data no tribunal, aviso do MassHealth ou do USCIS. A Elpis explica no seu idioma.';

  @override
  String get letterTakePhoto => 'Tirar foto';

  @override
  String get letterChoosePhoto => 'Escolher foto';

  @override
  String get letterUploadPdf => 'Enviar PDF';

  @override
  String get letterWorking => 'A Elpis está lendo a carta';

  @override
  String get letterWhatItIs => 'O que é';

  @override
  String get letterWhoSent => 'Quem enviou';

  @override
  String get letterWhatItAsks => 'O que pede';

  @override
  String get letterDeadlines => 'Prazos';

  @override
  String get letterAmounts => 'Valores';

  @override
  String get letterNextSteps => 'Próximos passos';

  @override
  String get letterCaution =>
      'Isto não é orientação jurídica. Confira cada prazo na carta original.';

  @override
  String get letterAskWhatToDo => 'O que eu faço primeiro?';

  @override
  String get letterAskDeadline => 'Explique o prazo';

  @override
  String get letterScanAnother => 'Ler outra carta';

  @override
  String get letterNeedSignIn => 'Entre na conta para a Elpis ler uma carta.';

  @override
  String get letterFailed =>
      'A Elpis não conseguiu ler essa carta. Tente uma foto ou um PDF mais nítido.';

  @override
  String get letterTooLarge =>
      'Esse arquivo é grande demais. Use uma foto ou um PDF com menos de 10 MB.';

  @override
  String get letterUnsupported => 'Use uma foto JPEG, PNG ou WebP, ou um PDF.';

  @override
  String get letterRateLimited =>
      'Houve cartas demais nesta hora. Espere e tente de novo.';

  @override
  String get letterUnavailable =>
      'A leitura de cartas não está disponível agora. Tente mais tarde.';

  @override
  String get letterNoDeadlines => 'Nenhum prazo foi encontrado nesta carta.';

  @override
  String get letterNoAmounts => 'Nenhum valor foi encontrado nesta carta.';

  @override
  String get letterFollowUpLead =>
      'Fotografei uma carta. A Elpis explicou assim:';
}
