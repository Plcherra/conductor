#!/usr/bin/env python3
"""Write ARB files from a single translation table so every language has every key."""

from __future__ import annotations

import json
from pathlib import Path

# Each entry: key -> {en, pt, es} or {en, pt, es, placeholders}
STRINGS: dict[str, dict] = {}


def add(key: str, en: str, pt: str, es: str, placeholders: dict | None = None) -> None:
    STRINGS[key] = {"en": en, "pt": pt, "es": es, "placeholders": placeholders}


# --- Chat / shell ---
add("appName", "Elpis", "Elpis", "Elpis")
add("tagline", "Your calm guide to life in the US", "Seu guia calmo para a vida nos EUA", "Tu guía serena para la vida en EE. UU.")
add("emptyTitle", "How can I help today?", "Como posso ajudar hoje?", "¿Cómo puedo ayudarte hoy?")
add(
    "emptyBody",
    "Write in your language. I can help with the RMV, other state DMVs, MyChart, MassHealth, and English phone calls.",
    "Fale no seu idioma. Posso ajudar com RMV, DMV de outros estados, MyChart, MassHealth e ligações em inglês.",
    "Habla en tu idioma. Puedo ayudarte con el RMV, el DMV de otros estados, MyChart, MassHealth y llamadas en inglés.",
)
add("composerHint", "Write here", "Escreva aqui", "Escribe aquí")
add("send", "Send", "Enviar", "Enviar")
add("history", "Conversations", "Conversas", "Conversaciones")
add("newChat", "New conversation", "Nova conversa", "Nueva conversación")
add("historyEmpty", "Your conversations appear here.", "Suas conversas aparecem aqui.", "Tus conversaciones aparecen aquí.")
add("nextSteps", "Next steps", "Próximos passos", "Siguientes pasos")
add("englishScript", "On the call, say", "Na ligação, diga", "En la llamada, di")
add("copyScript", "Copy", "Copiar", "Copiar")
add("copied", "Script copied", "Roteiro copiado", "Guion copiado")
add(
    "voiceSoon",
    "Voice is coming soon. For now, type in your language.",
    "A voz chega em breve. Por agora, escreva no seu idioma.",
    "La voz llega pronto. Por ahora, escribe en tu idioma.",
)
add("voice", "Voice", "Voz", "Voz")
add("localMode", "Local assistant", "Assistente local", "Asistente local")
add("connectedMode", "Connected", "Conectado", "Conectado")
add("errorRetry", "I could not reply just now. Try again.", "Não consegui responder agora. Tente de novo.", "No pude responder ahora. Inténtalo de nuevo.")
add("thinking", "Elpis is thinking", "Elpis está pensando", "Elpis está pensando")
add("tryExample", "Try an example", "Experimente um exemplo", "Prueba un ejemplo")
add("saveFailed", "Could not save the conversation. Try again.", "Não foi possível salvar a conversa. Tente de novo.", "No se pudo guardar la conversación. Inténtalo de nuevo.")
add("syncFailed", "Could not sync conversations. Try again.", "Não foi possível sincronizar as conversas. Tente de novo.", "No se pudieron sincronizar las conversaciones. Inténtalo de nuevo.")
add("retry", "Try again", "Tentar de novo", "Reintentar")
add("navChat", "Chat", "Conversa", "Chat")
add("navServices", "Services", "Serviços", "Servicios")
add("navAccounts", "Accounts", "Contas", "Cuentas")
add("navProfile", "Account", "Conta", "Cuenta")
add("accountsAndConnections", "Accounts and connections", "Contas e conexões", "Cuentas y conexiones")
add("myProfile", "My profile", "Meu perfil", "Mi perfil")
add("more", "More", "Mais", "Más")
add("skills", "Skills", "Habilidades", "Habilidades")
add("services", "Services", "Serviços", "Servicios")
add(
    "serverFallback",
    "The server did not respond. Elpis used the local assistant.",
    "O servidor não respondeu. O Elpis usou o assistente local.",
    "El servidor no respondió. Elpis usó el asistente local.",
)

# --- Onboarding / settings / profile ---
add("chooseLanguage", "Choose your language", "Escolha seu idioma", "Elige tu idioma")
add(
    "onboardingIntro",
    "Language, country, and state help Elpis understand you.",
    "O idioma, o país e o estado ajudam o Elpis a entender você.",
    "El idioma, el país y el estado ayudan a Elpis a entenderte.",
)
add("yourAccount", "Your account", "Sua conta", "Tu cuenta")
add("yourProfile", "Your profile", "Seu perfil", "Tu perfil")
add("signOut", "Sign out", "Sair", "Salir")
add("back", "Back", "Voltar", "Volver")
add("language", "Language", "Idioma", "Idioma")
add("continueLabel", "Continue", "Continuar", "Continuar")
add("enterElpis", "Enter Elpis", "Entrar no Elpis", "Entrar a Elpis")
add("whatName", "What should we call you?", "Como podemos chamar você?", "¿Cómo te llamamos?")
add("nameLabel", "Name", "Nome", "Nombre")
add(
    "profileStaysPrivate",
    "This profile stays in your Elpis account. Elpis does not ask for passwords from other sites.",
    "Este perfil fica na sua conta do Elpis. O Elpis não pede a senha de outros sites.",
    "Este perfil queda en tu cuenta de Elpis. Elpis no pide la contraseña de otros sitios.",
)
add("whichCountry", "Which country are you from?", "De qual país você é?", "¿De qué país eres?")
add(
    "countryHelps",
    "Your country helps Elpis understand the way you speak.",
    "O país ajuda o Elpis a entender o seu jeito de falar.",
    "El país ayuda a Elpis a entender tu forma de hablar.",
)
add("whichState", "Which US state do you live in?", "Em qual estado dos EUA você mora?", "¿En qué estado de EE. UU. vives?")
add(
    "stateHelps",
    "The DMV, insurance, and offices change from state to state.",
    "O DMV, o seguro e os órgãos mudam conforme o estado.",
    "El DMV, el seguro y las oficinas cambian según el estado.",
)
add("country", "Country", "País", "País")
add("state", "State", "Estado", "Estado")
add("editProfile", "Edit profile", "Editar perfil", "Editar perfil")
add("settings", "Settings", "Configurações", "Ajustes")
add(
    "settingsLanguageHelp",
    "This language is used everywhere in Elpis. You can change it here.",
    "Este idioma vale para o Elpis inteiro. Você pode mudar aqui.",
    "Este idioma se usa en todo Elpis. Puedes cambiarlo aquí.",
)
add("privacy", "Privacy", "Privacidade", "Privacidad")
add("terms", "Terms", "Termos", "Términos")
add(
    "profileSavedHelp",
    "Elpis keeps this profile in your account. It never asks for passwords from other sites.",
    "O Elpis guarda este perfil na sua conta. Ele nunca pede a senha de outros sites.",
    "Elpis guarda este perfil en tu cuenta. Nunca pide la contraseña de otros sitios.",
)
add("hello", "Hello", "Olá", "Hola")
add("helloName", "Hello, {name}", "Olá, {name}", "Hola, {name}", {"name": {"type": "String"}})
add(
    "hubIntro",
    "Choose a skill or a service, or open an official account.",
    "Escolha uma habilidade ou um serviço, ou entre em uma conta oficial.",
    "Elige una habilidad o un servicio, o entra en una cuenta oficial.",
)
add("talkToElpis", "Talk to Elpis", "Falar com o Elpis", "Hablar con Elpis")
add("officialAccounts", "Official accounts", "Contas oficiais", "Cuentas oficiales")

# --- Auth ---
add("createAccount", "Create account", "Criar conta", "Crear cuenta")
add("signIn", "Sign in", "Entrar", "Entrar")
add("email", "Email", "E-mail", "Correo")
add("password", "Password", "Senha", "Contraseña")
add("confirmPassword", "Confirm password", "Confirmar senha", "Confirmar contraseña")
add("pleaseWait", "Please wait...", "Aguarde...", "Espera...")
add("sendLink", "Send link", "Enviar link", "Enviar enlace")
add("savePassword", "Save password", "Salvar senha", "Guardar contraseña")
add("forgotPassword", "Forgot my password", "Esqueci minha senha", "Olvidé mi contraseña")
add("invalidEmail", "Enter a valid email.", "Digite um e-mail válido.", "Escribe un correo válido.")
add(
    "passwordMin",
    "The password needs at least 8 characters.",
    "A senha precisa de pelo menos 8 caracteres.",
    "La contraseña necesita al menos 8 caracteres.",
)
add("passwordMismatch", "The passwords do not match.", "As senhas não conferem.", "Las contraseñas no coinciden.")
add(
    "confirmEmailThenSignIn",
    "Check your email to confirm the account, then sign in.",
    "Confira o e-mail para confirmar a conta e depois entre.",
    "Revisa tu correo para confirmar la cuenta y luego entra.",
)
add(
    "resetEmailSent",
    "If that account exists, we sent a link to create a new password.",
    "Se essa conta existir, enviamos um link para criar uma nova senha.",
    "Si esa cuenta existe, enviamos un enlace para crear una nueva contraseña.",
)
add("createNewPassword", "Create a new password.", "Crie uma nova senha.", "Crea una nueva contraseña.")
add(
    "resetIntro",
    "Enter your email and we will send a link to create a new password.",
    "Digite seu e-mail e enviamos um link para criar uma nova senha.",
    "Escribe tu correo y te enviamos un enlace para crear una nueva contraseña.",
)
add(
    "signInIntro",
    "Sign in with your account. Your conversations and profile stay with you.",
    "Entre com a sua conta. Suas conversas e o seu perfil ficam só com você.",
    "Entra con tu cuenta. Tus conversaciones y tu perfil quedan solo para ti.",
)
add(
    "createIntro",
    "Create your account. Your conversations and profile stay with you.",
    "Crie sua conta. Suas conversas e o seu perfil ficam só com você.",
    "Crea tu cuenta. Tus conversaciones y tu perfil quedan solo para ti.",
)
add(
    "authPrivacy",
    "Elpis stores the password for this account. It never asks for the RMV, MyChart, MassHealth, or email password.",
    "O Elpis guarda a senha desta conta. Ele nunca pede a senha do RMV, do MyChart, do MassHealth nem do e-mail.",
    "Elpis guarda la contraseña de esta cuenta. Nunca pide la contraseña del RMV, MyChart, MassHealth ni del correo.",
)
add("wrongCredentials", "Incorrect email or password.", "E-mail ou senha incorretos.", "Correo o contraseña incorrectos.")
add(
    "rateLimited",
    "There were too many attempts. Wait a moment and try again.",
    "Houve tentativas demais. Espere um momento e tente de novo.",
    "Hubo demasiados intentos. Espera un momento y vuelve a probar.",
)
add("confirmEmailFirst", "Confirm the email before signing in.", "Confirme o e-mail antes de entrar.", "Confirma el correo antes de entrar.")
add(
    "emailAlreadyRegistered",
    "That email already has an account. Sign in with it.",
    "Esse e-mail já tem uma conta. Entre com ela.",
    "Ese correo ya tiene una cuenta. Entra con ella.",
)
add("couldNotComplete", "Could not finish. Try again.", "Não foi possível concluir. Tente de novo.", "No se pudo completar. Inténtalo de nuevo.")
add("showPassword", "Show password", "Mostrar senha", "Mostrar contraseña")
add("hidePassword", "Hide password", "Ocultar senha", "Ocultar contraseña")
add("newPassword", "New password", "Nova senha", "Nueva contraseña")
add(
    "emailConfirmedWelcome",
    "Email confirmed, welcome to Elpis",
    "E-mail confirmado, bem-vindo ao Elpis",
    "Correo confirmado, bienvenido a Elpis",
)
add(
    "emailConfirmedBody",
    "Your account is ready. Continue to finish setting up Elpis.",
    "Sua conta está pronta. Continue para terminar de configurar o Elpis.",
    "Tu cuenta está lista. Continúa para terminar de configurar Elpis.",
)
add(
    "authLinkExpiredTitle",
    "This link expired or is not valid",
    "Este link expirou ou não é válido",
    "Este enlace venció o no es válido",
)
add(
    "authLinkExpiredBody",
    "Ask for a new confirmation email, or sign in if you already confirmed your account.",
    "Peça um novo e-mail de confirmação, ou entre se você já confirmou a conta.",
    "Pide un nuevo correo de confirmación, o entra si ya confirmaste tu cuenta.",
)
add("resendConfirmation", "Resend confirmation email", "Reenviar e-mail de confirmação", "Reenviar correo de confirmación")
add(
    "confirmationEmailResent",
    "If that account still needs confirmation, we sent a new email.",
    "Se essa conta ainda precisar de confirmação, enviamos um novo e-mail.",
    "Si esa cuenta todavía necesita confirmación, enviamos un nuevo correo.",
)

# --- Connections ---
add(
    "accountsSyncFailed",
    "Could not sync accounts. Try again.",
    "Não foi possível sincronizar as contas. Tente de novo.",
    "No se pudieron sincronizar las cuentas. Inténtalo de nuevo.",
)
add(
    "linkedSaveFailed",
    "Could not save the connected account. Try again.",
    "Não foi possível salvar a conta conectada. Tente de novo.",
    "No se pudo guardar la cuenta conectada. Inténtalo de nuevo.",
)
add(
    "connectionsIntro",
    "Some accounts can be connected with official permission. The RMV and DMV cannot. For those, you sign in on the official site and Elpis continues the task when you return.",
    "Algumas contas podem ser conectadas com permissão oficial. O RMV e o DMV não. Nessas, você entra no site oficial e o Elpis continua a tarefa quando você volta.",
    "Algunas cuentas se pueden conectar con permiso oficial. El RMV y el DMV no. Para esas, tú entras en el sitio oficial y Elpis sigue la tarea cuando vuelves.",
)
add("canConnect", "Can be connected", "Podem ser conectadas", "Se pueden conectar")
add("officialSites", "Official sites", "Sites oficiais", "Sitios oficiales")
add(
    "sampleConnected",
    "Sample connected. Real data arrives when official authorization exists.",
    "Exemplo conectado. Os dados reais chegam quando existir a autorização oficial.",
    "Ejemplo conectado. Los datos reales llegan cuando exista la autorización oficial.",
)
add("removeSample", "Remove sample", "Tirar exemplo", "Quitar ejemplo")
add("connectSample", "Connect sample", "Conectar exemplo", "Conectar ejemplo")
add(
    "noRealConnectionYet",
    "There is no real connection in this prototype yet.",
    "Ainda não há conexão real neste protótipo.",
    "Todavía no hay conexión real en este prototipo.",
)
add(
    "sampleCalendar",
    "Sample: RMV appointment on Tuesday at 10:00.",
    "Exemplo: horário do RMV na terça às 10:00.",
    "Ejemplo: cita del RMV el martes a las 10:00.",
)
add(
    "sampleMail",
    "Sample: the RMV sent the link to choose a date and time. That link expires in 24 hours.",
    "Exemplo: o RMV enviou o link para escolher data e hora. Esse link vence em 24 horas.",
    "Ejemplo: el RMV envió el enlace para elegir fecha y hora. Ese enlace vence en 24 horas.",
)
add("start", "Start", "Começar", "Empezar")
add(
    "uscisOpened",
    "You opened official Case Status. Come back and say what happened.",
    "Você abriu o Case Status oficial. Volte e diga o que aconteceu.",
    "Abriste el Case Status oficial. Vuelve y di qué pasó.",
)
add("uscisChecked", "You checked the status on the official site.", "Você consultou o status no site oficial.", "Consultaste el status en el sitio oficial.")
add(
    "uscisBlocked",
    "You could not check. Elpis can prepare the call.",
    "Você não conseguiu consultar. O Elpis pode preparar a ligação.",
    "No pudiste consultar. Elpis puede preparar la llamada.",
)
add(
    "uscisIdle",
    "Not started yet. Case Status is public and does not ask for an account.",
    "Ainda não começou. O Case Status é público e não pede conta.",
    "Todavía no empezó. Case Status es público y no pide cuenta.",
)
add(
    "loginOpened",
    "You opened the official login. Come back and say what happened.",
    "Você abriu o login oficial. Volte e diga o que aconteceu.",
    "Abriste el login oficial. Vuelve y di qué pasó.",
)
add(
    "loginSignedIn",
    "You signed in on the official site. Submission stays there.",
    "Você entrou no site oficial. O envio continua lá.",
    "Entraste en el sitio oficial. El envío sigue allí.",
)
add(
    "loginBlocked",
    "You could not sign in. Elpis can prepare the call.",
    "Você não conseguiu entrar. O Elpis pode preparar a ligação.",
    "No pudiste entrar. Elpis puede preparar la llamada.",
)
add(
    "loginNoAccount",
    "There is no account yet. Create it on the official site.",
    "Ainda não há conta. Crie no site oficial.",
    "Todavía no hay cuenta. Créala en el sitio oficial.",
)
add(
    "loginIdle",
    "Not started yet. Login stays on the official site.",
    "Ainda não começou. O login fica no site oficial.",
    "Todavía no empezó. El login queda en el sitio oficial.",
)

# Connectable catalog
add(
    "gmailBody",
    "Gmail connection is coming soon. Elpis will only read mail after you approve Google access. It never asks for your Gmail password.",
    "A conexão do Gmail chega em breve. O Elpis só lê o e-mail depois que você autorizar o Google. Ele nunca pede a senha do Gmail.",
    "La conexión de Gmail llega pronto. Elpis solo lee el correo después de que autorices a Google. Nunca pide tu contraseña de Gmail.",
)
add(
    "outlookBody",
    "The real connection uses Microsoft authorization. Without that key, Elpis shows a sample of office and clinic emails.",
    "A conexão real usa a autorização da Microsoft. Sem essa chave, o Elpis mostra um exemplo de e-mails de órgãos e clínicas.",
    "La conexión real usa la autorización de Microsoft. Sin esa clave, Elpis muestra un ejemplo de correos de oficinas y clínicas.",
)
add(
    "yahooBody",
    "The real connection uses Yahoo authorization. Without that key, Elpis shows a sample of office and clinic notices.",
    "A conexão real usa a autorização do Yahoo. Sem essa chave, o Elpis mostra um exemplo de avisos de órgãos e clínicas.",
    "La conexión real usa la autorización de Yahoo. Sin esa clave, Elpis muestra un ejemplo de avisos de oficinas y clínicas.",
)
add(
    "calendarBody",
    "Connect Google Calendar so Elpis can see RMV, clinic, and immigration times for the next 14 days. You sign in with Google. Elpis never asks for your Google password.",
    "Conecte o Google Calendar para o Elpis ver horários do RMV, da clínica e de imigração nos próximos 14 dias. Você entra com o Google. O Elpis nunca pede a senha do Google.",
    "Conecta Google Calendar para que Elpis vea citas del RMV, de la clínica y de inmigración en los próximos 14 días. Tú entras con Google. Elpis nunca pide tu contraseña de Google.",
)
add("comingSoon", "Coming soon.", "Em breve.", "Pronto.")
add("calendarConnect", "Connect Google Calendar", "Conectar Google Calendar", "Conectar Google Calendar")
add("calendarDisconnect", "Disconnect Calendar", "Desconectar Calendar", "Desconectar Calendar")
add("calendarConnected", "Google Calendar is connected.", "O Google Calendar está conectado.", "Google Calendar está conectado.")
add("calendarDisconnected", "Google Calendar was disconnected.", "O Google Calendar foi desconectado.", "Google Calendar se desconectó.")
add("calendarConnectFailed", "Could not connect Google Calendar. Try again.", "Não foi possível conectar o Google Calendar. Tente de novo.", "No se pudo conectar Google Calendar. Inténtalo de nuevo.")
add("calendarLoadFailed", "Could not load calendar events. Try again.", "Não foi possível carregar os eventos da agenda. Tente de novo.", "No se pudieron cargar los eventos del calendario. Inténtalo de nuevo.")
add("calendarEmpty", "No events in the next 14 days.", "Nenhum evento nos próximos 14 dias.", "No hay eventos en los próximos 14 días.")
add("calendarUpcoming", "Next 14 days", "Próximos 14 dias", "Próximos 14 días")
add("chatRateLimited", "There were too many messages this hour. Wait and try again.", "Houve mensagens demais nesta hora. Espere e tente de novo.", "Hubo demasiados mensajes en esta hora. Espera e inténtalo de nuevo.")
add("chatTooLong", "That message is too long. Shorten it and try again.", "Essa mensagem é longa demais. Encurte e tente de novo.", "Ese mensaje es demasiado largo. Acórtalo e inténtalo de nuevo.")
add("chatUnavailable", "Chat is not available right now. Try again later.", "O chat não está disponível agora. Tente mais tarde.", "El chat no está disponible ahora. Inténtalo más tarde.")
add("chatDuplicate", "That message was already sent. Write a new one.", "Essa mensagem já foi enviada. Escreva outra.", "Ese mensaje ya se envió. Escribe otro.")
add("chatUnauthorized", "Sign in again to continue chatting.", "Entre de novo para continuar a conversa.", "Entra de nuevo para seguir conversando.")
add(
    "mychartRecordsBody",
    "The real records connection uses the hospital's official login and Epic registration. Until then, open the portal and come back so Elpis can continue.",
    "A conexão real de prontuário usa o login oficial do hospital e o registro Epic. Enquanto isso, abra o portal e volte para o Elpis continuar.",
    "La conexión real del expediente usa el login oficial del hospital y el registro de Epic. Mientras tanto, abre el portal y vuelve para que Elpis continúe.",
)
add(
    "masshealthRecordsBody",
    "The official API can share coverage data after MassHealth approves the app. Applications and renewals stay on MA Login.",
    "A API oficial pode compartilhar dados de cobertura depois que o MassHealth aprovar o app. Pedidos e renovações continuam no MA Login.",
    "La API oficial puede compartir datos de cobertura cuando MassHealth apruebe la app. Las solicitudes y renovaciones siguen en MA Login.",
)
add(
    "icloudBody",
    "Apple does not offer email connection for other apps. Use Gmail or Outlook, or paste the notice here in the chat.",
    "A Apple não oferece conexão de e-mail para outros apps. Use Gmail ou Outlook, ou cole o aviso aqui no chat.",
    "Apple no ofrece conexión de correo para otras apps. Usa Gmail u Outlook, o pega el aviso aquí en el chat.",
)

# Service session
add(
    "couldNotOpenSite",
    "Could not open the site. Copy this link: {url}",
    "Não deu para abrir o site. Copie este link: {url}",
    "No se pudo abrir el sitio. Copia este enlace: {url}",
    {"url": {"type": "String"}},
)
add(
    "uscisPublicIntro",
    "Case Status is public. Elpis does not enter your USCIS account. When you come back, we continue the task here.",
    "O Case Status é público. O Elpis não entra na sua conta do USCIS. Quando você voltar, a gente continua a tarefa aqui.",
    "Case Status es público. Elpis no entra a tu cuenta de USCIS. Cuando vuelvas, seguimos la tarea aquí.",
)
add(
    "officialLoginIntro",
    "Sign-in happens on the official site. Elpis does not receive the password. When you come back, we continue the task here.",
    "O login acontece no site oficial. O Elpis não recebe a senha. Quando você voltar, a gente continua a tarefa aqui.",
    "El inicio de sesión ocurre en el sitio oficial. Elpis no recibe la contraseña. Cuando vuelvas, seguimos la tarea aquí.",
)
add("openOfficialCaseStatus", "Open official Case Status.", "Abra o Case Status oficial.", "Abre el Case Status oficial.")
add("openOfficialLogin", "Open the official login.", "Abra o login oficial.", "Abre el login oficial.")
add("pasteReceiptYourself", "Paste the receipt number yourself.", "Cole o número do recibo você mesmo.", "Pega el número de recibo tú mismo.")
add("signInYourself", "Sign in yourself.", "Entre você mesmo.", "Entra tú mismo.")
add("comeBackAndTell", "Come back to Elpis and tell me what happened.", "Volte ao Elpis e diga o que aconteceu.", "Vuelve a Elpis y dime qué pasó.")
add("openOfficialCaseStatusButton", "Open official Case Status", "Abrir Case Status oficial", "Abrir Case Status oficial")
add("openOfficialLoginButton", "Open official login", "Abrir login oficial", "Abrir login oficial")
add(
    "whenYouReturnChoose",
    "When you come back from the official site, choose what happened.",
    "Quando voltar do site oficial, escolha o que aconteceu.",
    "Cuando vuelvas del sitio oficial, elige lo que pasó.",
)
add("alreadyCheckedStatus", "I already checked the status", "Já consultei o status", "Ya consulté el status")
add("managedToSignIn", "I signed in", "Consegui entrar", "Conseguí entrar")
add("couldNotCheck", "I could not check", "Não consegui consultar", "No pude consultar")
add("couldNotSignIn", "I could not sign in", "Não consegui entrar", "No pude entrar")
add("noAccountYet", "I do not have an account yet", "Ainda não tenho conta", "Todavía no tengo cuenta")
add("openOfficialAccountPage", "Open the official account page", "Abrir página oficial da conta", "Abrir página oficial de la cuenta")
add(
    "signedInRecorded",
    "It is recorded that you signed in on the official site. Submission stays there.",
    "Ficou registrado que você entrou no site oficial. O envio continua lá.",
    "Quedó registrado que entraste en el sitio oficial. El envío sigue allí.",
)
add(
    "createMychartAccount",
    "Create the account on your hospital site or use the activation code. Then come back and tap I signed in.",
    "Crie a conta no site do seu hospital ou use o código de ativação. Depois volte e toque em Consegui entrar.",
    "Crea la cuenta en el sitio de tu hospital o usa el código de activación. Luego vuelve y toca Conseguí entrar.",
)
add(
    "createMasshealthAccount",
    "If you are under 65, create an MA Login account at mahix.org. Then come back and tap I signed in.",
    "Se você tem menos de 65 anos, crie uma conta MA Login em mahix.org. Depois volte e toque em Consegui entrar.",
    "Si tienes menos de 65 años, crea una cuenta MA Login en mahix.org. Luego vuelve y toca Conseguí entrar.",
)
add(
    "createRmvAccount",
    "Create a personal MyMassGov account and return to myRMV. Then tap I signed in.",
    "Crie uma conta pessoal MyMassGov e volte ao myRMV. Depois toque em Consegui entrar.",
    "Crea una cuenta personal MyMassGov y vuelve a myRMV. Luego toca Conseguí entrar.",
)
add(
    "uscisNoAccountNeeded",
    "Case Status does not ask for an account. Open the official site, paste the receipt number, and come back.",
    "O Case Status não pede conta. Abra o site oficial, cole o número do recibo e volte.",
    "Case Status no pide cuenta. Abre el sitio oficial, pega el número de recibo y vuelve.",
)
add(
    "createSsaAccount",
    "Create or sign in to my Social Security with Login.gov or ID.me. Then come back and tap I signed in.",
    "Crie ou entre no my Social Security com Login.gov ou ID.me. Depois volte e toque em Consegui entrar.",
    "Crea o entra en my Social Security con Login.gov o ID.me. Luego vuelve y toca Conseguí entrar.",
)
add(
    "createDmvAccount",
    "Create the account on the official DMV site. Then come back and tap I signed in.",
    "Crie a conta no site oficial do DMV. Depois volte e toque em Consegui entrar.",
    "Crea la cuenta en el sitio oficial del DMV. Luego vuelve y toca Conseguí entrar.",
)
add("prepareMasshealth", "Prepare MassHealth", "Preparar o MassHealth", "Preparar MassHealth")
add(
    "masshealthPrepIntro",
    "You already signed in on the official site. Note what you will do. Submission stays on MA Login.",
    "Você já entrou no site oficial. Anote o que vai fazer. O envio continua no MA Login.",
    "Ya entraste en el sitio oficial. Anota lo que vas a hacer. El envío sigue en MA Login.",
)
add("prepareMychart", "Prepare MyChart", "Preparar o MyChart", "Preparar MyChart")
add(
    "mychartPrepIntroSession",
    "You already found the portal. Note the hospital and what you need. Submission stays on MyChart.",
    "Você já achou o portal. Anote o hospital e o que precisa. O envio continua no MyChart.",
    "Ya encontraste el portal. Anota el hospital y lo que necesitas. El envío sigue en MyChart.",
)
add("prepareUscis", "Prepare the USCIS case", "Preparar o caso USCIS", "Preparar el caso USCIS")
add(
    "uscisPrepIntro",
    "Note the type of notice. The receipt number is pasted only on the official site.",
    "Anote o tipo de recado. O número do recibo vai só no site oficial.",
    "Anota el tipo de recado. El número de recibo se pega solo en el sitio oficial.",
)
add("prepareSsa", "Prepare Social Security", "Preparar o Social Security", "Preparar Social Security")
add(
    "ssaPrepIntro",
    "You already signed in to my Social Security. Note what you will do. Submission stays on the official site.",
    "Você já entrou no my Social Security. Anote o que vai fazer. O envio continua no site oficial.",
    "Ya entraste en my Social Security. Anota lo que vas a hacer. El envío sigue en el sitio oficial.",
)
add("prepareDmv", "Prepare the DMV", "Preparar o DMV", "Preparar el DMV")
add(
    "dmvPrepIntroSession",
    "You already signed in on the official DMV site. Note what you will do. Submission stays on that site.",
    "Você já entrou no site oficial do DMV. Anote o que vai fazer. O envio continua nesse site.",
    "Ya entraste en el sitio oficial del DMV. Anota lo que vas a hacer. El envío sigue en ese sitio.",
)
add("packetName", "Name: {name}", "Nome: {name}", "Nombre: {name}", {"name": {"type": "String"}})
add("packetCity", "City: {city}", "Cidade: {city}", "Ciudad: {city}", {"city": {"type": "String"}})
add("packetRequest", "Request: {detail}", "Pedido: {detail}", "Pedido: {detail}", {"detail": {"type": "String"}})
add("packetExpires", "Expires: {date}", "Validade: {date}", "Vencimiento: {date}", {"date": {"type": "String"}})
add(
    "returnMaLogin",
    "Go back to MA Login and finish the request yourself.",
    "Volte ao MA Login e termine o pedido você mesmo.",
    "Vuelve a MA Login y termina el pedido tú mismo.",
)
add("doNotWriteSsnOrPassword", "Do not write the SSN or password in Elpis.", "Não escreva o SSN nem a senha no Elpis.", "No escribas el SSN ni la contraseña en Elpis.")
add(
    "returnMychart",
    "Go back to MyChart and finish the request yourself.",
    "Volte ao MyChart e termine o pedido você mesmo.",
    "Vuelve a MyChart y termina el pedido tú mismo.",
)
add("openCaseStatusPasteReceipt", "Open Case Status and paste the receipt number.", "Abra o Case Status e cole o número do recibo.", "Abre Case Status y pega el número de recibo.")
add(
    "unclearNoticeBringToElpis",
    "If the notice is not clear, bring the text to Elpis.",
    "Se o recado não estiver claro, traga o texto para o Elpis.",
    "Si el mensaje no está claro, tráelo a Elpis.",
)
add(
    "returnSsa",
    "Go back to my Social Security and finish the request yourself.",
    "Volte ao my Social Security e termine o pedido você mesmo.",
    "Vuelve a my Social Security y termina el pedido tú mismo.",
)
add("doNotWriteSsn", "Do not write the SSN in Elpis.", "Não escreva o SSN no Elpis.", "No escribas el SSN en Elpis.")
add(
    "returnDmv",
    "Go back to the DMV site and finish the request yourself.",
    "Volte ao site do DMV e termine o pedido você mesmo.",
    "Vuelve al sitio del DMV y termina el pedido tú mismo.",
)
add("askHelpSigningIn", "Ask for help signing in", "Pedir ajuda para entrar", "Pedir ayuda para entrar")
add(
    "callFromYourPhone",
    "The call comes from your phone. Elpis does not speak for you.",
    "A ligação sai do seu telefone. O Elpis não fala no seu lugar.",
    "La llamada sale de tu teléfono. Elpis no habla por ti.",
)

# Skills
add("skillCallTitle", "Prepare a call", "Preparar uma ligação", "Preparar una llamada")
add("skillCallBody", "Build what to say in English, in your own way of speaking.", "Monta o que dizer em inglês, no seu jeito de falar.", "Arma lo que debes decir en inglés, con tu forma de hablar.")
add("skillCallPrompt", "Prepare the English call.", "Prepare a ligação em inglês.", "Prepara la llamada en inglés.")
add("skillInterpreterTitle", "Ask for an interpreter", "Pedir intérprete", "Pedir intérprete")
add(
    "skillInterpreterBody",
    "Shows how to ask for help in your language during the appointment.",
    "Ensina a pedir ajuda no seu idioma durante o atendimento.",
    "Enseña a pedir ayuda en tu idioma durante la atención.",
)
add("skillInterpreterPrompt", "How do I ask for an interpreter?", "Como peço um intérprete?", "¿Cómo pido un intérprete?")
add("skillPlateTitle", "Renew the plate", "Renovar a placa", "Renovar la placa")
add("skillPlateBody", "Prepares the short myRMV renewal. You sign in and pay.", "Prepara a renovação curta no myRMV. Você entra e paga.", "Prepara la renovación corta en myRMV. Tú entras y pagas.")
add("skillPlatePrompt", "I want to renew my car plate.", "Quero renovar a placa do carro.", "Quiero renovar la placa del carro.")
add("skillAppointmentTitle", "Book an RMV appointment", "Marcar horário no RMV", "Pedir cita en el RMV")
add(
    "skillAppointmentBody",
    "Prepares the request. The appointment and email link stay on myRMV.",
    "Prepara o pedido. O horário e o link do e-mail ficam no myRMV.",
    "Prepara el pedido. La cita y el enlace del correo quedan en myRMV.",
)
add("skillAppointmentPrompt", "I need to book an RMV appointment.", "Preciso marcar horário no RMV.", "Necesito una cita en el RMV.")
add("skillUscisTitle", "USCIS case status", "Status do caso USCIS", "Estado del caso USCIS")
add("skillUscisBody", "Opens official Case Status and explains the notice.", "Abre o Case Status oficial e explica o recado.", "Abre el Case Status oficial y explica el mensaje.")
add("skillUscisPrompt", "I want to see my USCIS case status.", "Quero ver o status do meu caso no USCIS.", "Quiero ver el estado de mi caso de USCIS.")
add("skillFormsTitle", "Understand a form", "Entender um formulário", "Entender un formulario")
add(
    "skillFormsBody",
    "Explains the fields without asking for full document numbers.",
    "Explica os campos sem pedir números completos de documentos.",
    "Explica los campos sin pedir números completos de documentos.",
)
add("skillFormsPrompt", "I need help with a form.", "Preciso de ajuda com um formulário.", "Necesito ayuda con un formulario.")

# Plugins
add("pluginPlateTitle", "Car plate", "Placa do carro", "Placa del carro")
add("pluginPlateBody", "Renew the registration on myRMV. You sign in and pay.", "Renovar o registro no myRMV. Você entra e paga.", "Renovar el registro en myRMV. Tú entras y pagas.")
add("pluginRmvTitle", "Massachusetts RMV", "RMV Massachusetts", "RMV Massachusetts")
add("pluginRmvBody", "Renew the license, book an appointment, and open myRMV.", "Renovar a carteira, marcar horário e abrir o myRMV.", "Renovar la licencia, pedir cita y abrir myRMV.")
add("pluginRmvPrompt", "I want to renew my driver's license at the RMV.", "Quero renovar minha carteira de motorista no RMV.", "Quiero renovar mi licencia de conducir en el RMV.")
add("pluginDmvTitle", "Your state's DMV", "DMV do seu estado", "DMV de tu estado")
add("pluginDmvBody", "Renewal and the official DMV site for {state}.", "Renovação e site oficial do DMV de {state}.", "Renovación y sitio oficial del DMV de {state}.", {"state": {"type": "String"}})
add("pluginDmvPrompt", "I want to renew my driver's license in my state.", "Quero renovar minha carteira de motorista no meu estado.", "Quiero renovar mi licencia de conducir en mi estado.")
add("pluginMasshealthBody", "Application, renewal, and the official phone number.", "Inscrição, renovação e o telefone oficial.", "Inscripción, renovación y el teléfono oficial.")
add("pluginMasshealthPrompt", "I need help with MassHealth.", "Preciso de ajuda com o MassHealth.", "Necesito ayuda con MassHealth.")
add("pluginHealthTitle", "Health insurance", "Seguro de saúde", "Seguro de salud")
add(
    "pluginHealthBody",
    "The program name changes in each state. I help you find the official site.",
    "O nome do programa muda em cada estado. Eu ajudo a achar o site oficial.",
    "El nombre del programa cambia en cada estado. Te ayudo a encontrar el sitio oficial.",
)
add("pluginHealthPrompt", "I need help with my state's health insurance.", "Preciso de ajuda com o seguro de saúde do meu estado.", "Necesito ayuda con el seguro de salud de mi estado.")
add("pluginMychartBody", "Find your hospital portal and prepare the call.", "Achar o portal do seu hospital e preparar a ligação.", "Encontrar el portal de tu hospital y preparar la llamada.")
add("pluginMychartPrompt", "I need to sign in to MyChart.", "Preciso entrar no MyChart.", "Necesito entrar a MyChart.")
add("pluginClinicTitle", "Clinic", "Clínica", "Clínica")
add("pluginClinicBody", "Book a visit and ask for an interpreter.", "Marcar consulta e pedir intérprete.", "Pedir cita y solicitar intérprete.")
add("pluginClinicPrompt", "I need to book a clinic appointment.", "Preciso marcar uma consulta na clínica.", "Necesito hacer una cita en la clínica.")
add("pluginFormsTitle", "Forms", "Formulários", "Formularios")
add("pluginFormsBody", "Understand fields without sending documents in this chat.", "Entender campos sem enviar documentos neste chat.", "Entender campos sin enviar documentos en este chat.")

# Default chat suggestions
add("suggestPlate", "I want to renew my car plate.", "Quero renovar a placa do carro.", "Quiero renovar la placa del carro.")
add("suggestLicense", "I want to renew my driver's license at the RMV.", "Quero renovar minha carteira de motorista no RMV.", "Quiero renovar mi licencia de conducir en el RMV.")
add("suggestClinic", "I need to book a clinic appointment.", "Preciso marcar uma consulta na clínica.", "Necesito hacer una cita en la clínica.")
add("suggestMychart", "I need to sign in to MyChart.", "Preciso entrar no MyChart.", "Necesito entrar a MyChart.")
add("suggestUscis", "I want to see my USCIS case status.", "Quero ver o status do meu caso no USCIS.", "Quiero ver el estado de mi caso de USCIS.")

# RMV copy
add("prepareRenewal", "Prepare renewal", "Preparar renovação", "Preparar renovación")
add("callRmv", "Call the RMV", "Ligar para o RMV", "Llamar al RMV")
add("openMyRmv", "Open myRMV", "Abrir myRMV", "Abrir myRMV")
add("formTitle", "Prepare the renewal", "Preparar a renovação", "Preparar la renovación")
add(
    "formIntro",
    "Fill in only what you need to arrive prepared. You sign in on the official site yourself and submit the request.",
    "Preencha só o necessário para chegar preparado. Você mesmo entra no site oficial, faz o login e envia o pedido.",
    "Completa solo lo necesario para llegar preparado. Tú entras al sitio oficial, inicias sesión y envías la solicitud.",
)
add(
    "rmvPrivacyNote",
    "Elpis does not ask for a password, full license number, or Social Security Number. You type those only on the RMV site.",
    "O Elpis não pede senha, número completo da carteira nem Social Security Number. Isso você digita só no site do RMV.",
    "Elpis no pide contraseña, número completo de la licencia ni Social Security Number. Eso lo escribes solo en el sitio del RMV.",
)
add("fullName", "Full name", "Nome completo", "Nombre completo")
add("cityMa", "City in Massachusetts", "Cidade em Massachusetts", "Ciudad en Massachusetts")
add("licenseExpires", "License expiration", "Validade da carteira", "Vencimiento de la licencia")
add("hasMassgovAccount", "Do you already have a MyMassGov account?", "Você já tem conta MyMassGov?", "¿Ya tienes cuenta MyMassGov?")
add("yes", "Yes", "Sim", "Sí")
add("no", "No", "Não", "No")
add("unsure", "Not sure", "Não sei", "No sé")
add("wantRealId", "I want REAL ID", "Quero REAL ID", "Quiero REAL ID")
add("keepCurrentLicense", "Keep the current license", "Manter a licença atual", "Mantener la licencia actual")
add("documentsYouHave", "Documents you already have", "Documentos que você já tem", "Documentos que ya tienes")
add("docId", "Photo ID or passport", "Identidade com foto ou passaporte", "Identificación con foto o pasaporte")
add("docAddress", "Two proofs of address", "Dois comprovantes de endereço", "Dos comprobantes de domicilio")
add("docLicense", "Current license", "Carteira atual", "Licencia actual")
add("savePacket", "Build the packet", "Montar o pacote", "Armar el paquete")
add("packetTitleRmv", "Your myRMV packet", "Seu pacote para o myRMV", "Tu paquete para myRMV")
add(
    "packetIntro",
    "Use this list on the official site. Login and submission stay with you.",
    "Use esta lista no site oficial. O login e o envio ficam com você.",
    "Usa esta lista en el sitio oficial. El inicio de sesión y el envío quedan contigo.",
)
add("openOfficialRmv", "Open the official RMV site", "Abrir o site oficial do RMV", "Abrir el sitio oficial del RMV")
add("callTitleRmv", "Call the RMV", "Ligar para o RMV", "Llamar al RMV")
add(
    "callIntroRmv",
    "The call goes from your phone to the official number. Elpis does not take over the phone and does not speak for you.",
    "A ligação sai do seu telefone para o número oficial. O Elpis não assume o aparelho e não fala no seu lugar.",
    "La llamada sale de tu teléfono al número oficial. Elpis no toma el aparato y no habla por ti.",
)
add("practiceCall", "Practice the call", "Treinar a ligação", "Practicar la llamada")
add("dialNow", "Call now", "Ligar agora", "Llamar ahora")
add("copyNumber", "Copy number", "Copiar número", "Copiar número")
add("numberCopied", "Number copied", "Número copiado", "Número copiado")
add("practiceTitle", "Call practice", "Treino da ligação", "Práctica de la llamada")
add("rmvSays", "The RMV says", "O RMV diz", "El RMV dice")
add("youSay", "You say", "Você diz", "Tú dices")
add("nextLine", "Next line", "Próxima fala", "Siguiente frase")
add(
    "practiceDone",
    "Practice finished. When you are ready, call from your phone.",
    "Treino concluído. Quando estiver pronto, ligue do seu telefone.",
    "Práctica terminada. Cuando estés listo, llama desde tu teléfono.",
)
add(
    "cannotOpen",
    "I could not open this on this device. Copy the link or the number.",
    "Não consegui abrir isso neste aparelho. Copie o link ou o número.",
    "No pude abrir esto en este aparato. Copia el enlace o el número.",
)
add("prepareAppointment", "Prepare the appointment", "Preparar o horário", "Preparar la cita")
add("alreadyHaveMassgov", "You already have a MyMassGov account.", "Você já tem conta MyMassGov.", "Ya tienes cuenta MyMassGov.")
add(
    "createMassgovBeforeRenew",
    "Create a personal MyMassGov account on the official site before renewing.",
    "Crie uma conta pessoal MyMassGov no site oficial antes de renovar.",
    "Crea una cuenta MyMassGov personal en el sitio oficial antes de renovar.",
)
add(
    "confirmMassgovWhenOpen",
    "Confirm whether you already have a MyMassGov account when you open the site.",
    "Confirme se você já tem conta MyMassGov quando abrir o site.",
    "Confirma si ya tienes cuenta MyMassGov cuando abras el sitio.",
)
add(
    "realIdPacket",
    "You will ask for REAL ID. Start online and finish in person with the documents.",
    "Você vai pedir REAL ID. Comece online e termine pessoalmente com os documentos.",
    "Vas a pedir REAL ID. Empieza en línea y termina en persona con los documentos.",
)
add(
    "standardRenewalPacket",
    "Standard renewal, or existing REAL ID, if the RMV allows it online.",
    "Renovação padrão ou REAL ID já existente, se o RMV permitir online.",
    "Renovación estándar o REAL ID ya existente, si el RMV lo permite en línea.",
)
add(
    "openMyRmvRenewLicense",
    "Open mass.gov/myRMV, sign in yourself, and choose Renew My Driver’s License.",
    "Abra mass.gov/myRMV, entre você mesmo e escolha Renew My Driver’s License.",
    "Abre mass.gov/myRMV, inicia sesión tú mismo y elige Renew My Driver’s License.",
)
add(
    "typeSensitiveOnRmv",
    "Type your date of birth, license number, and last 4 SSN digits there. Do not save them in Elpis.",
    "Digite lá a data de nascimento, o número da carteira e os últimos 4 dígitos do SSN. Não guarde isso no Elpis.",
    "Escribe allí tu fecha de nacimiento, número de licencia y los últimos 4 dígitos del SSN. No los guardes en Elpis.",
)
add(
    "payOnOfficialSite",
    "Pay the fee on the official site and keep the confirmation.",
    "Pague a taxa no site oficial e guarde a confirmação.",
    "Paga la tarifa en el sitio oficial y guarda la confirmación.",
)

# Appointment / plate
add(
    "appointmentIntro",
    "In Massachusetts, the RMV appointment starts on myRMV. The site asks for name, email, and phone, then sends a personal link that expires in 24 hours. Elpis prepares the request. You complete the captcha, choose the time, and confirm.",
    "Em Massachusetts, o horário do RMV começa no myRMV. O site pede nome, e-mail e telefone, e depois envia um link pessoal que vence em 24 horas. O Elpis prepara o pedido. Você completa o captcha, escolhe o horário e confirma.",
    "En Massachusetts, la cita del RMV empieza en myRMV. El sitio pide nombre, correo y teléfono, y después envía un enlace personal que vence en 24 horas. Elpis prepara el pedido. Tú completas el captcha, eliges el horario y confirmas.",
)
add("cityOrAreaMa", "City or area in Massachusetts", "Cidade ou região em Massachusetts", "Ciudad o zona en Massachusetts")
add("whatYouNeedToDo", "What you need to do", "O que você precisa fazer", "Qué necesitas hacer")
add("licenseOrId", "License or ID", "Carteira ou ID", "Licencia o ID")
add("firstLicense", "First license", "Primeira carteira", "Primera licencia")
add("registrationOrTitle", "Registration or title", "Registro ou título", "Registro o título")
add(
    "appointmentPrivacy",
    "Do not write the full license, SSN, or password here. That stays on the official site.",
    "Não escreva aqui a carteira completa, o SSN nem a senha. Isso fica no site oficial.",
    "No escribas aquí la licencia completa, el SSN ni la contraseña. Eso queda en el sitio oficial.",
)
add("whenYouOpenMyRmv", "When you open myRMV:", "Quando abrir o myRMV:", "Cuando abras myRMV:")
add(
    "appointmentStepOpen",
    "Open mass.gov/myRMV and choose Schedule a Service Center Appointment.",
    "Abra mass.gov/myRMV e escolha Schedule a Service Center Appointment.",
    "Abre mass.gov/myRMV y elige Schedule a Service Center Appointment.",
)
add(
    "appointmentStepCaptcha",
    "Complete the captcha and enter your name, email, and phone on the official site.",
    "Complete o captcha e escreva nome, e-mail e telefone no site oficial.",
    "Completa el captcha y escribe tu nombre, correo y teléfono en el sitio oficial.",
)
add("appointmentStepChoose", "Choose {service}.", "Escolha {service}.", "Elige {service}.", {"service": {"type": "String"}})
add(
    "appointmentStepCity",
    "Prefer offices near {city}. Three options usually open more times.",
    "Prefira agências perto de {city}. Três opções costumam abrir mais horários.",
    "Prefiere oficinas cerca de {city}. Tres opciones suelen dar más horarios.",
    {"city": {"type": "String"}},
)
add(
    "appointmentStepSubmit",
    "Review and tap Submit. Without that, the request does not go in.",
    "Revise e toque em Submit. Sem isso, o pedido não entra.",
    "Revisa y toca Submit. Sin eso, el pedido no entra.",
)
add(
    "appointmentStepEmail",
    "Check email. The personal link expires in 24 hours.",
    "Olhe o e-mail. O link pessoal vence em 24 horas.",
    "Revisa el correo. El enlace personal vence en 24 horas.",
)
add(
    "appointmentWalkIn",
    "For many registration services, the RMV also helps without an appointment. People with appointments go first.",
    "Em muitos serviços de registro, o RMV também atende sem horário. Quem tem horário passa na frente.",
    "Para muchos trámites de registro, el RMV también atiende sin cita. Quien tiene cita pasa primero.",
)
add(
    "appointmentServiceRegistration",
    "the registration or title service, if the site asks for a visit",
    "o serviço de registro ou título, se o site pedir para uma visita",
    "el servicio de registro o título, si el sitio lo pide para una visita",
)
add("renewPlateTitle", "Renew the plate", "Renovar a placa", "Renovar la placa")
add(
    "plateIntro",
    "Plate renewal in Massachusetts is usually short: sign in, confirm the vehicle, review the fee, and pay. Elpis prepares those steps. Login, payment, and submission stay on myRMV.",
    "A renovação da placa em Massachusetts costuma ser curta: entrar, confirmar o veículo, ver a taxa e pagar. O Elpis prepara esses passos. O login, o pagamento e o envio ficam no myRMV.",
    "La renovación de placa en Massachusetts suele ser corta: entrar, confirmar el vehículo, revisar la tarifa y pagar. Elpis prepara esos pasos. El login, el pago y el envío quedan en myRMV.",
)
add("plateNumber", "Plate number", "Número da placa", "Número de placa")
add("insuranceActive", "The vehicle insurance is active.", "O seguro do veículo está ativo.", "El seguro del vehículo está activo.")
add(
    "noPendingBlocks",
    "There are no pending tickets, excise tax, or EZ-Pass charges.",
    "Não há tickets, excise tax nem EZ-Pass pendentes.",
    "No hay tickets, excise tax ni EZ-Pass pendientes.",
)
add(
    "platePrivacy",
    "Do not write the full license or SSN here. That goes only on the official site. The fee depends on the plate type.",
    "Não escreva aqui a carteira completa nem o SSN. Isso vai só no site oficial. A taxa depende do tipo de placa.",
    "No escribas aquí la licencia completa ni el SSN. Eso se pone solo en el sitio oficial. La tarifa depende del tipo de placa.",
)
add(
    "plateStepRenew",
    "Choose Renew My Registration. If you do not have a Massachusetts license or ID, use Continue as a guest individual.",
    "Escolha Renew My Registration. Se você não tem carteira nem ID de Massachusetts, use Continue as a guest individual.",
    "Elige Renew My Registration. Si no tienes licencia ni ID de Massachusetts, usa Continue as a guest individual.",
)
add("plateStepUse", "Use plate {plate} and the plate type.", "Use a placa {plate} e o tipo da placa.", "Usa la placa {plate} y el tipo de placa.", {"plate": {"type": "String"}})
add(
    "plateStepConfirm",
    "Confirm the vehicle and the address where it is kept.",
    "Confirme o veículo e o endereço onde ele fica.",
    "Confirma el vehículo y la dirección donde se guarda.",
)
add("plateStepPay", "Review the official fee and pay yourself.", "Veja a taxa oficial e pague você mesmo.", "Revisa la tarifa oficial y paga tú mismo.")
add(
    "plateStepConfirmMail",
    "Keep the confirmation. The registration and sticker arrive by mail.",
    "Guarde a confirmação. O registro e o adesivo chegam pelo correio.",
    "Guarda la confirmación. El registro y el sticker llegan por correo.",
)
add("preparePlate", "Prepare the plate", "Preparar a placa", "Preparar la placa")

# Task copy
add("prepareRequest", "Prepare the request", "Preparar o pedido", "Preparar la solicitud")
add("call", "Call", "Ligar", "Llamar")
add("openOfficialSite", "Open the official site", "Abrir o site oficial", "Abrir el sitio oficial")
add("chooseState", "Choose the state", "Escolher o estado", "Elegir el estado")
add(
    "taskPrivacyNote",
    "Elpis does not ask for a password, full document number, or Social Security Number. You type those only on the official site.",
    "O Elpis não pede senha, número completo de documento nem Social Security Number. Isso você digita só no site oficial.",
    "Elpis no pide contraseña, número completo de documento ni Social Security Number. Eso lo escribes solo en el sitio oficial.",
)
add("city", "City", "Cidade", "Ciudad")
add("whatToResolve", "What you need to resolve", "O que você precisa resolver", "Qué necesitas resolver")
add("packetTitle", "Your packet", "Seu pacote", "Tu paquete")
add("searchStates", "Search state", "Buscar estado", "Buscar estado")
add(
    "noPhone",
    "The official phone is on the state site. Open the site and use that number.",
    "O telefone oficial está no site do estado. Abra o site e use o número de lá.",
    "El teléfono oficial está en el sitio del estado. Abre el sitio y usa ese número.",
)
add("theySay", "They say", "Eles dizem", "Ellos dicen")
add(
    "mychartPrepIntro",
    "MyChart is each hospital or clinic's portal. Note the organization name and what you need. You sign in and submit.",
    "O MyChart é o portal de cada hospital ou clínica. Anote o nome da organização e o que você precisa. Você entra e envia.",
    "MyChart es el portal de cada hospital o clínica. Anota el nombre de la organización y lo que necesitas. Tú entras y envías.",
)
add("findMychartSearch", "Open Find your MyChart and search for your hospital or clinic.", "Abra Find your MyChart e busque seu hospital ou clínica.", "Abre Find your MyChart y busca tu hospital o clínica.")
add(
    "signInMychartYourself",
    "Sign in yourself with your username. Elpis does not ask for the password.",
    "Entre você mesmo com o seu usuário. O Elpis não pede a senha.",
    "Entra tú mismo con tu usuario. Elpis no pide la contraseña.",
)
add(
    "mychartNoAccount",
    "If you do not have an account yet, use the activation code or Sign up on your organization's site.",
    "Se ainda não tem conta, use o código de ativação ou Sign up no site da sua organização.",
    "Si no tienes cuenta, usa el código de activación o Sign up en el sitio de tu organización.",
)
add("callAboutMychart", "Call about MyChart", "Ligar sobre o MyChart", "Llamar por MyChart")
add(
    "mychartCallIntro",
    "Each hospital has its own MyChart phone. Use the number on your card or the clinic site. The call comes from your phone.",
    "Cada hospital tem o próprio telefone do MyChart. Use o número do seu cartão ou do site da clínica. A ligação sai do seu telefone.",
    "Cada hospital tiene su propio teléfono de MyChart. Usa el número de tu tarjeta o del sitio de la clínica. La llamada sale de tu teléfono.",
)
add(
    "masshealthPrepIntroTask",
    "MassHealth is Massachusetts health insurance. Prepare what you will need. You create the account, sign in, and submit.",
    "O MassHealth é o seguro de saúde de Massachusetts. Prepare o que você vai precisar. Você cria a conta, entra e envia.",
    "MassHealth es el seguro de salud de Massachusetts. Prepara lo que vas a necesitar. Tú creas la cuenta, entras y envías.",
)
add(
    "masshealthHaveReady",
    "Have income, current insurance, and household information ready.",
    "Tenha em mãos renda, seguro atual e informações da casa.",
    "Ten a mano ingresos, seguro actual e información del hogar.",
)
add(
    "masshealthMaLogin",
    "If you are under 65, the fastest path is an MA Login account at mahix.org.",
    "Se você tem menos de 65 anos, o caminho mais rápido é uma conta MA Login em mahix.org.",
    "Si tienes menos de 65 años, la vía más rápida es una cuenta MA Login en mahix.org.",
)
add(
    "masshealthSsnOfficial",
    "Type the SSN and documents only on the official site. Do not save them in Elpis.",
    "Digite o SSN e os documentos só no site oficial. Não guarde isso no Elpis.",
    "Escribe el SSN y los documentos solo en el sitio oficial. No los guardes en Elpis.",
)
add(
    "masshealthCallAlso",
    "You can also call 800-841-2900. An interpreter is available.",
    "Você também pode ligar para 800-841-2900. Há intérprete.",
    "También puedes llamar al 800-841-2900. Hay intérprete.",
)
add("callMasshealth", "Call MassHealth", "Ligar para o MassHealth", "Llamar a MassHealth")
add(
    "masshealthCallIntro",
    "The call goes from your phone to the official MassHealth center. Elpis does not speak for you.",
    "A ligação sai do seu telefone para o centro oficial do MassHealth. O Elpis não fala no seu lugar.",
    "La llamada sale de tu teléfono al centro oficial de MassHealth. Elpis no habla por ti.",
)
add("yourState", "your state", "o seu estado", "tu estado")
add("stateDmv", "state DMV", "DMV do estado", "DMV del estado")
add("packetState", "State: {state}", "Estado: {state}", "Estado: {state}", {"state": {"type": "String"}})
add(
    "dmvPrepIntroTask",
    "Each state has its own DMV. Prepare the request for {state}. You sign in on the official site and submit.",
    "Cada estado tem o próprio DMV. Prepare o pedido para {state}. Você entra no site oficial e envia.",
    "Cada estado tiene su propio DMV. Prepara el pedido para {state}. Tú entras al sitio oficial y envías.",
    {"state": {"type": "String"}},
)
add("openAgencySite", "Open the official site for {agency}.", "Abra o site oficial de {agency}.", "Abre el sitio oficial de {agency}.", {"agency": {"type": "String"}})
add(
    "dmvSignInYourself",
    "Sign in yourself if the state asks for an account. Elpis does not ask for the password.",
    "Entre você mesmo se o estado pedir uma conta. O Elpis não pede a senha.",
    "Entra tú mismo si el estado pide una cuenta. Elpis no pide la contraseña.",
)
add(
    "dmvConfirmOnline",
    "Confirm on the site whether you can renew online or need an appointment.",
    "Confirme no site se você pode renovar online ou se precisa de horário.",
    "Confirma en el sitio si puedes renovar en línea o si necesitas una cita.",
)
add("callDmv", "Call the DMV", "Ligar para o DMV", "Llamar al DMV")
add(
    "dmvCallIntro",
    "The phone number changes in each state. Open the official site and call from your phone.",
    "O telefone muda em cada estado. Abra o site oficial e ligue do seu telefone.",
    "El teléfono cambia en cada estado. Abre el sitio oficial y llama desde tu teléfono.",
)

# Assistant scripted replies
add(
    "profileUsing",
    "I am using your profile: {country}.",
    "Estou usando o seu perfil: {country}.",
    "Estoy usando tu perfil: {country}.",
    {"country": {"type": "String"}},
)
add(
    "dmvOtherLead",
    "Let's handle this at the {state} DMV. Each state has its own site and rules.",
    "Vamos resolver isso no DMV de {state}. Cada estado tem o próprio site e as próprias regras.",
    "Vamos a resolver esto en el DMV de {state}. Cada estado tiene su propio sitio y sus propias reglas.",
    {"state": {"type": "String"}},
)
add(
    "scriptIntro",
    "Here is the English script. You can read it as is, or change what is in brackets.",
    "Aqui está o roteiro em inglês. Você pode ler assim mesmo, ou trocar o que está entre colchetes.",
    "Aquí está el guion en inglés. Puedes leerlo tal cual, o cambiar lo que está entre corchetes.",
)
add(
    "scriptFromPrevious",
    "This is the English script from the previous conversation.",
    "Este é o roteiro em inglês da conversa anterior.",
    "Este es el guion en inglés de la conversación anterior.",
)

# Country names
add("countryBR", "Brazil", "Brasil", "Brasil")
add("countryPT", "Portugal", "Portugal", "Portugal")
add("countryCV", "Cabo Verde", "Cabo Verde", "Cabo Verde")
add("countryAO", "Angola", "Angola", "Angola")
add("countryUS", "United States", "Estados Unidos", "Estados Unidos")
add("countryMX", "Mexico", "México", "México")
add("countryPR", "Puerto Rico", "Porto Rico", "Puerto Rico")
add("countryDO", "Dominican Republic", "República Dominicana", "República Dominicana")
add("countrySV", "El Salvador", "El Salvador", "El Salvador")
add("countryGT", "Guatemala", "Guatemala", "Guatemala")
add("countryCO", "Colombia", "Colômbia", "Colombia")
add("countryCU", "Cuba", "Cuba", "Cuba")
add("countryES", "Spain", "Espanha", "España")
add("dialectCaribbean", "Caribbean", "Caribe", "Caribe")
add("dialectCentralAmerica", "Central America", "América Central", "Centroamérica")


def arb_for(lang: str) -> dict:
    data: dict = {"@@locale": lang}
    for key, entry in STRINGS.items():
        data[key] = entry[lang]
        if lang == "en" and entry.get("placeholders"):
            data[f"@{key}"] = {"placeholders": entry["placeholders"]}
    return data


def main() -> None:
    out = Path("/workspace/lib/l10n")
    out.mkdir(parents=True, exist_ok=True)
    mapping = {"en": "app_en.arb", "pt": "app_pt.arb", "es": "app_es.arb"}
    for lang, name in mapping.items():
        path = out / name
        path.write_text(json.dumps(arb_for(lang), ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"wrote {path} ({len(STRINGS)} keys)")


if __name__ == "__main__":
    main()
