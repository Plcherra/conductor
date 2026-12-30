const COPY = {
  pt: {
    greeting: {
      reply:
        "Olá. Eu sou o Elpis. Posso ajudar você a marcar horários, preparar ligações em inglês e entender formulários de órgãos como o RMV, clínicas e escritórios do governo. O que você precisa resolver hoje?",
      nextSteps: [
        "Conte o que você precisa, em português ou espanhol.",
        "Eu explico os próximos passos com calma.",
        "Se for ligar, eu preparo o que dizer em inglês.",
      ],
      englishScript: null,
      suggestions: [
        "Quero renovar minha carteira de motorista no RMV.",
        "Preciso entrar no MyChart.",
        "Preciso de ajuda com o MassHealth.",
      ],
    },
    mychart: {
      reply:
        "O MyChart é o portal do seu hospital ou clínica, não um site único para todos. Use os botões abaixo para preparar o pedido, abrir o buscador oficial Find your MyChart e treinar a ligação. Você entra com o seu usuário. O Elpis não pede a senha e não envia nada por você.",
      nextSteps: [
        "Anote o nome do hospital ou da clínica.",
        "Abra Find your MyChart e busque essa organização.",
        "Entre você mesmo, ou use o código de ativação se ainda não tem conta.",
        "Se precisar, ligue para o telefone que está no cartão ou no site da clínica.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
      suggestions: [
        "Não consigo entrar no MyChart.",
        "Quero marcar consulta pelo MyChart.",
        "Prepare a ligação em inglês.",
      ],
    },
    masshealth: {
      reply:
        "O MassHealth é o seguro de saúde de Massachusetts. Você pode pedir, renovar ou tirar dúvidas pelo site oficial ou pelo telefone 800-841-2900, que tem intérprete.\n\nUse os botões abaixo para montar o pacote, abrir a página oficial e ligar. A conta MA Login, o envio e os documentos ficam com você.",
      nextSteps: [
        "Separe identidade, renda e informações da casa.",
        "Se tiver menos de 65 anos, a via mais rápida é uma conta MA Login.",
        "Abra a página oficial de inscrição do MassHealth.",
        "Não digite SSN nem senha neste chat.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. I would also like a Portuguese interpreter if one is available. Thank you.",
      suggestions: [
        "Quero me inscrever no MassHealth.",
        "Preciso renovar o MassHealth.",
        "Prepare a ligação em inglês.",
      ],
    },
    dmv_other: {
      reply:
        "Cada estado tem o próprio DMV, com regras e site diferentes do RMV de Massachusetts. Use os botões abaixo para preparar o pedido, escolher o estado e abrir o site oficial. O login e o envio ficam com você.",
      nextSteps: [
        "Diga o estado da sua carteira, se ainda não disse.",
        "Confira a validade e os documentos pedidos.",
        "Abra o site oficial desse estado.",
        "Se precisar ligar, use o telefone que aparece no site oficial.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to renew my driver's license. Can you tell me if I can renew online, or if I need an appointment? Thank you.",
      suggestions: [
        "Quero renovar a carteira na Califórnia.",
        "Preciso do DMV do Texas.",
        "Prepare a ligação em inglês.",
      ],
    },
    plate_renewal: {
      reply:
        "Vamos renovar a placa. Em Massachusetts isso costuma ser entrar no myRMV, confirmar o veículo, ver a taxa e pagar. O Elpis prepara esses passos. O login, o pagamento e o envio ficam com você no site oficial.",
      nextSteps: [
        "Confira se o seguro está ativo.",
        "Veja se há tickets, imposto do carro ou EZ-Pass pendentes.",
        "Anote o número e o tipo da placa.",
        "Abra o myRMV, revise a taxa oficial e pague você mesmo.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need to renew my vehicle registration. My plate number is [plate]. Can you tell me if I can renew online? Thank you.",
      suggestions: [
        "O seguro não aparece no RMV.",
        "Preciso marcar horário no RMV.",
        "Prepare a ligação em inglês.",
      ],
    },
    uscis_case: {
      reply:
        "O status do caso no USCIS pode ser visto no site oficial com o número do recibo. O Elpis não entra na sua conta do USCIS. Você consulta o status e eu ajudo a entender o recado.",
      nextSteps: [
        "Pegue o número do recibo na carta do USCIS.",
        "Abra o site oficial de Case Status.",
        "Cole o número e leia o status.",
        "Se o recado não estiver claro, traga o texto para eu explicar.",
      ],
      englishScript:
        "Hello, I am calling about my USCIS case. My receipt number is [receipt number]. Can you tell me the current status? Thank you.",
      suggestions: [
        "O que significa Case Was Received?",
        "Não acho o número do recibo.",
        "Prepare a ligação em inglês.",
      ],
    },
    rmv_renewal: {
      reply:
        "Vamos renovar sua carteira de motorista no RMV. Em Massachusetts, a renovação costuma ser feita pelo site do RMV, por correio ou em uma agência, conforme o tipo da sua licença e se ela ainda está válida.\n\nTenha em mãos: sua carteira atual, um comprovante de endereço em Massachusetts e um documento de identidade. Se a licença já venceu há muito tempo, pode ser preciso marcar um horário presencial.\n\nUse os botões abaixo para preparar o pedido, abrir o myRMV ou ligar para o RMV. O login e o envio ficam com você no site oficial.",
      nextSteps: [
        "Confira a data de validade da sua carteira.",
        "Separe identidade, comprovante de endereço e a licença atual.",
        "Veja no site do RMV se a renovação pode ser online.",
        "Se precisar ir pessoalmente, marque um horário antes.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to renew my Massachusetts driver's license. My license number is [number], and it expires on [date]. Can you tell me if I can renew online, or if I need to schedule an appointment at an RMV service center? I can provide proof of Massachusetts residency if needed. Thank you.",
      suggestions: [
        "Prepare a ligação em inglês.",
        "Preciso marcar horário no RMV.",
        "Quais documentos eu levo?",
      ],
    },
    rmv_appointment: {
      reply:
        "O horário do RMV começa em mass.gov/myRMV, em Schedule a Service Center Appointment. O site pede nome, e-mail e telefone, coloca você numa lista e depois envia um link pessoal que vence em 24 horas. O Elpis prepara o pedido. O captcha, a escolha do horário e a confirmação ficam com você no site oficial.",
      nextSteps: [
        "Diga o serviço e a cidade.",
        "Abra myRMV e peça o horário no site oficial.",
        "Olhe o e-mail: o link pessoal vence em 24 horas.",
        "Leve os documentos pedidos na confirmação.",
      ],
      englishScript:
        "Hello, I need to schedule an appointment at the RMV. I need help with [renewing my license / a first license / an address change]. I live in [city], Massachusetts. What is the next available appointment, and which documents should I bring? My name is [your name], and my phone number is [number]. Thank you.",
      suggestions: [
        "Quero renovar minha carteira.",
        "O que eu digo quando ligar?",
        "Quais documentos eu levo?",
      ],
    },
    clinic_appointment: {
      reply:
        "Posso ajudar você a marcar uma consulta. Primeiro, confirme se é uma clínica de atenção primária, um especialista ou um pronto atendimento. Tenha o nome completo, data de nascimento, telefone e, se tiver, o cartão do seguro.\n\nSe a recepção falar só inglês, use o roteiro abaixo. Se for uma emergência, ligue 911.",
      nextSteps: [
        "Anote o motivo da consulta em uma frase simples.",
        "Tenha seguro, identidade e lista de remédios.",
        "Ligue ou use o portal da clínica.",
        "Peça um intérprete se precisar: “I need a Portuguese interpreter.”",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to schedule an appointment with a doctor. I am a new / returning patient. The reason for my visit is [reason]. My date of birth is [date], and my phone number is [number]. I have [insurance name], member ID [id]. Do you have availability this week? If possible, I would also like a Portuguese interpreter. Thank you.",
      suggestions: [
        "É a primeira vez nessa clínica.",
        "Preciso de um intérprete.",
        "Prepare a ligação em inglês.",
      ],
    },
    government_office: {
      reply:
        "Escritórios do governo nos EUA quase sempre pedem horário marcado, documentos originais e, às vezes, um formulário preenchido antes da visita. Diga qual órgão é — imigração, Social Security, prefeitura, IRS — e o que você precisa resolver. Eu organizo os passos e o que dizer em inglês.",
      nextSteps: [
        "Confirme o nome do órgão e o motivo da visita.",
        "Veja no site oficial se precisa de appointment.",
        "Separe identidade, comprovantes e cartas que você recebeu.",
        "Chegue cedo e peça intérprete se o atendimento for só em inglês.",
      ],
      englishScript:
        "Hello, my name is [your name]. I received a letter from your office about [topic], and I need help understanding the next step. I would like to schedule an appointment or speak with someone who can assist me. I can bring my ID and the letter. Is an interpreter available? Thank you.",
      suggestions: [
        "Recebi uma carta do governo.",
        "Preciso marcar um horário.",
        "Prepare a ligação em inglês.",
      ],
    },
    form_help: {
      reply:
        "Posso ajudar a entender um formulário campo a campo. Diga o nome do formulário ou envie as perguntas que estão confusas — por exemplo nome, endereço, Social Security Number ou status migratório.\n\nNão envie números completos de documentos neste chat de protótipo. Use exemplos como “meu SSN” ou “meu endereço”.",
      nextSteps: [
        "Diga o nome do formulário e o órgão.",
        "Liste os campos que você não entendeu.",
        "Eu explico o que cada campo pede, em português.",
        "Revise tudo antes de assinar ou enviar.",
      ],
      englishScript:
        "Hello, I need help completing a form from your office. I do not understand some of the questions, especially [field names]. Can someone explain what information is required, or is there a version with instructions in Portuguese or Spanish? Thank you.",
      suggestions: [
        "O que significa Social Security Number?",
        "Como preencho o endereço?",
        "Prepare a ligação em inglês.",
      ],
    },
    general_help: {
      reply:
        "Entendi. Posso orientar em tarefas do dia a dia nos EUA: RMV, clínica, órgãos do governo e formulários. Conte um pouco mais — o que você precisa fazer, em qual cidade, e se já tentou ligar ou entrar no site.",
      nextSteps: [
        "Diga o objetivo em uma frase.",
        "Inclua a cidade, se souber.",
        "Eu devolvo os próximos passos e um roteiro em inglês, se ajudar.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with [task]. I speak Portuguese and I would like assistance in simple English, or with an interpreter if one is available. Thank you.",
      suggestions: [
        "Quero renovar minha carteira de motorista no RMV.",
        "Preciso marcar horário no RMV.",
        "Preciso de ajuda com um formulário.",
      ],
    },
  },
  es: {
    greeting: {
      reply:
        "Hola. Soy Elpis. Puedo ayudarte a pedir citas, preparar llamadas en inglés y entender formularios de oficinas como el RMV, clínicas y agencias del gobierno. ¿Qué necesitas resolver hoy?",
      nextSteps: [
        "Cuéntame qué necesitas, en español o portugués.",
        "Te explico los siguientes pasos con calma.",
        "Si vas a llamar, preparo lo que debes decir en inglés.",
      ],
      englishScript: null,
      suggestions: [
        "Necesito hacer una cita en la clínica.",
        "Necesito entrar a MyChart.",
        "Necesito ayuda con MassHealth.",
      ],
    },
    mychart: {
      reply:
        "MyChart es el portal de tu hospital o clínica, no un solo sitio para todos. Usa los botones de abajo para preparar el pedido, abrir el buscador oficial Find your MyChart y practicar la llamada. Tú entras con tu usuario. Elpis no pide la contraseña y no envía nada por ti.",
      nextSteps: [
        "Anota el nombre del hospital o de la clínica.",
        "Abre Find your MyChart y busca esa organización.",
        "Entra tú mismo, o usa el código de activación si aún no tienes cuenta.",
        "Si hace falta, llama al teléfono de tu tarjeta o del sitio de la clínica.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
      suggestions: [
        "No puedo entrar a MyChart.",
        "Quiero pedir una cita por MyChart.",
        "Prepara la llamada en inglés.",
      ],
    },
    masshealth: {
      reply:
        "MassHealth es el seguro de salud de Massachusetts. Puedes pedir, renovar o hacer preguntas en el sitio oficial o al 800-841-2900, que tiene intérprete.\n\nUsa los botones de abajo para armar el paquete, abrir la página oficial y llamar. La cuenta MA Login, el envío y los documentos quedan contigo.",
      nextSteps: [
        "Reúne identificación, ingresos e información del hogar.",
        "Si tienes menos de 65 años, lo más rápido es una cuenta MA Login.",
        "Abre la página oficial de solicitud de MassHealth.",
        "No escribas el SSN ni la contraseña en este chat.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. I would also like a Spanish interpreter if one is available. Thank you.",
      suggestions: [
        "Quiero inscribirme en MassHealth.",
        "Necesito renovar MassHealth.",
        "Prepara la llamada en inglés.",
      ],
    },
    dmv_other: {
      reply:
        "Cada estado tiene su propio DMV, con reglas y sitio distintos del RMV de Massachusetts. Usa los botones de abajo para preparar el pedido, elegir el estado y abrir el sitio oficial. El inicio de sesión y el envío quedan contigo.",
      nextSteps: [
        "Di el estado de tu licencia, si aún no lo dijiste.",
        "Revisa el vencimiento y los documentos que piden.",
        "Abre el sitio oficial de ese estado.",
        "Si necesitas llamar, usa el teléfono que aparece en el sitio oficial.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to renew my driver's license. Can you tell me if I can renew online, or if I need an appointment? Thank you.",
      suggestions: [
        "Quiero renovar la licencia en California.",
        "Necesito el DMV de Texas.",
        "Prepara la llamada en inglés.",
      ],
    },
    plate_renewal: {
      reply:
        "Vamos a renovar la placa. En Massachusetts eso suele ser entrar a myRMV, confirmar el vehículo, ver la tarifa y pagar. Elpis prepara esos pasos. El inicio de sesión, el pago y el envío quedan contigo en el sitio oficial.",
      nextSteps: [
        "Confirma que el seguro está activo.",
        "Revisa si hay tickets, impuesto del carro o EZ-Pass pendientes.",
        "Anota el número y el tipo de placa.",
        "Abre myRMV, revisa la tarifa oficial y paga tú mismo.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need to renew my vehicle registration. My plate number is [plate]. Can you tell me if I can renew online? Thank you.",
      suggestions: [
        "El seguro no aparece en el RMV.",
        "Necesito una cita en el RMV.",
        "Prepara la llamada en inglés.",
      ],
    },
    uscis_case: {
      reply:
        "El estado del caso en USCIS se puede ver en el sitio oficial con el número de recibo. Elpis no entra a tu cuenta de USCIS. Tú consultas el estado y yo ayudo a entender el mensaje.",
      nextSteps: [
        "Toma el número de recibo de la carta de USCIS.",
        "Abre el sitio oficial de Case Status.",
        "Pega el número y lee el estado.",
        "Si el mensaje no está claro, tráelo para que yo lo explique.",
      ],
      englishScript:
        "Hello, I am calling about my USCIS case. My receipt number is [receipt number]. Can you tell me the current status? Thank you.",
      suggestions: [
        "¿Qué significa Case Was Received?",
        "No encuentro el número de recibo.",
        "Prepara la llamada en inglés.",
      ],
    },
    rmv_renewal: {
      reply:
        "Vamos a renovar tu licencia de conducir en el RMV. En Massachusetts, la renovación suele hacerse en el sitio del RMV, por correo o en una oficina, según el tipo de licencia y si todavía está vigente.\n\nTen a mano: tu licencia actual, un comprobante de domicilio en Massachusetts y una identificación. Si la licencia venció hace tiempo, puede que necesites una cita presencial.\n\nUsa los botones de abajo para preparar la solicitud, abrir myRMV o llamar al RMV. El inicio de sesión y el envío quedan contigo en el sitio oficial.",
      nextSteps: [
        "Revisa la fecha de vencimiento de tu licencia.",
        "Reúne identificación, comprobante de domicilio y la licencia actual.",
        "Confirma en el sitio del RMV si puedes renovar en línea.",
        "Si debes ir en persona, pide una cita antes.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to renew my Massachusetts driver's license. My license number is [number], and it expires on [date]. Can you tell me if I can renew online, or if I need to schedule an appointment at an RMV service center? I can provide proof of Massachusetts residency if needed. Thank you.",
      suggestions: [
        "Prepara la llamada en inglés.",
        "Necesito una cita en el RMV.",
        "¿Qué documentos debo llevar?",
      ],
    },
    rmv_appointment: {
      reply:
        "La cita del RMV empieza en mass.gov/myRMV, en Schedule a Service Center Appointment. El sitio pide nombre, correo y teléfono, te pone en una lista y después envía un enlace personal que vence en 24 horas. Elpis prepara el pedido. El captcha, la elección del horario y la confirmación quedan contigo en el sitio oficial.",
      nextSteps: [
        "Di el servicio y la ciudad.",
        "Abre myRMV y pide la cita en el sitio oficial.",
        "Revisa el correo: el enlace personal vence en 24 horas.",
        "Lleva los documentos que pide la confirmación.",
      ],
      englishScript:
        "Hello, I need to schedule an appointment at the RMV. I need help with [renewing my license / a first license / an address change]. I live in [city], Massachusetts. What is the next available appointment, and which documents should I bring? My name is [your name], and my phone number is [number]. Thank you.",
      suggestions: [
        "Quiero renovar mi licencia.",
        "¿Qué digo cuando llame?",
        "¿Qué documentos debo llevar?",
      ],
    },
    clinic_appointment: {
      reply:
        "Puedo ayudarte a pedir una cita médica. Primero confirma si es una clínica de atención primaria, un especialista o urgencias. Ten a mano tu nombre completo, fecha de nacimiento, teléfono y, si tienes, la tarjeta del seguro.\n\nSi la recepción solo habla inglés, usa el guion de abajo. Si es una emergencia, llama al 911.",
      nextSteps: [
        "Anota el motivo de la visita en una frase simple.",
        "Ten seguro, identificación y lista de medicinas.",
        "Llama o usa el portal de la clínica.",
        "Pide un intérprete si lo necesitas: “I need a Spanish interpreter.”",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to schedule an appointment with a doctor. I am a new / returning patient. The reason for my visit is [reason]. My date of birth is [date], and my phone number is [number]. I have [insurance name], member ID [id]. Do you have availability this week? If possible, I would also like a Spanish interpreter. Thank you.",
      suggestions: [
        "Es mi primera vez en esa clínica.",
        "Necesito un intérprete.",
        "Prepara la llamada en inglés.",
      ],
    },
    government_office: {
      reply:
        "Las oficinas del gobierno en EE. UU. casi siempre piden cita, documentos originales y, a veces, un formulario llenado antes de la visita. Dime qué agencia es — inmigración, Social Security, ayuntamiento, IRS — y qué necesitas resolver. Organizo los pasos y lo que debes decir en inglés.",
      nextSteps: [
        "Confirma el nombre de la agencia y el motivo de la visita.",
        "Revisa en el sitio oficial si necesitas appointment.",
        "Reúne identificación, comprobantes y cartas que recibiste.",
        "Llega temprano y pide intérprete si atienden solo en inglés.",
      ],
      englishScript:
        "Hello, my name is [your name]. I received a letter from your office about [topic], and I need help understanding the next step. I would like to schedule an appointment or speak with someone who can assist me. I can bring my ID and the letter. Is an interpreter available? Thank you.",
      suggestions: [
        "Recibí una carta del gobierno.",
        "Necesito pedir una cita.",
        "Prepara la llamada en inglés.",
      ],
    },
    form_help: {
      reply:
        "Puedo ayudarte a entender un formulario campo por campo. Dime el nombre del formulario o las preguntas que no están claras — por ejemplo nombre, dirección, Social Security Number o estatus migratorio.\n\nNo envíes números completos de documentos en este chat de prototipo. Usa ejemplos como “mi SSN” o “mi dirección”.",
      nextSteps: [
        "Dime el nombre del formulario y la agencia.",
        "Lista los campos que no entendiste.",
        "Te explico qué pide cada campo, en español.",
        "Revisa todo antes de firmar o enviar.",
      ],
      englishScript:
        "Hello, I need help completing a form from your office. I do not understand some of the questions, especially [field names]. Can someone explain what information is required, or is there a version with instructions in Spanish or Portuguese? Thank you.",
      suggestions: [
        "¿Qué significa Social Security Number?",
        "¿Cómo lleno la dirección?",
        "Prepara la llamada en inglés.",
      ],
    },
    general_help: {
      reply:
        "Entendido. Puedo orientarte en trámites del día a día en EE. UU.: RMV, clínica, oficinas del gobierno y formularios. Cuéntame un poco más: qué necesitas hacer, en qué ciudad, y si ya intentaste llamar o entrar al sitio.",
      nextSteps: [
        "Di el objetivo en una frase.",
        "Incluye la ciudad, si la sabes.",
        "Te devuelvo los siguientes pasos y un guion en inglés, si ayuda.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with [task]. I speak Spanish and I would like assistance in simple English, or with an interpreter if one is available. Thank you.",
      suggestions: [
        "Necesito hacer una cita en la clínica.",
        "Quiero renovar mi licencia de conducir.",
        "Necesito ayuda con un formulario.",
      ],
    },
  },
  en: {
    greeting: {
      reply:
        "Hello. I am Elpis. I can help you book appointments, prepare English phone calls, and understand forms from offices such as the RMV, clinics, and government agencies. What do you need to resolve today?",
      nextSteps: [
        "Tell me what you need, in your language.",
        "I will explain the next steps calmly.",
        "If you need to call, I will prepare what to say in English.",
      ],
      englishScript: null,
      suggestions: [
        "I want to renew my driver's license at the RMV.",
        "I need to sign in to MyChart.",
        "I need help with MassHealth.",
      ],
    },
    mychart: {
      reply:
        "MyChart is your hospital or clinic portal, not one site for everyone. Use the buttons below to prepare the request, open the official Find your MyChart search, and practice the call. You sign in with your own username. Elpis does not ask for the password and does not submit anything for you.",
      nextSteps: [
        "Write down the hospital or clinic name.",
        "Open Find your MyChart and search for that organization.",
        "Sign in yourself, or use the activation code if you do not have an account yet.",
        "If needed, call the phone number on your card or the clinic site.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with my MyChart account. I would like to [schedule an appointment / see my test results / send a message to my doctor]. Can you help me, or tell me the MyChart website for this clinic? Thank you.",
      suggestions: [
        "I cannot sign in to MyChart.",
        "I want to book a visit through MyChart.",
        "Prepare the English call.",
      ],
    },
    masshealth: {
      reply:
        "MassHealth is Massachusetts health insurance. You can apply, renew, or ask questions on the official site or at 800-841-2900, which has interpreters.\n\nUse the buttons below to build the packet, open the official page, and call. The MA Login account, submission, and documents stay with you.",
      nextSteps: [
        "Gather ID, income, and household information.",
        "If you are under 65, the fastest path is an MA Login account.",
        "Open the official MassHealth application page.",
        "Do not type an SSN or password in this chat.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with MassHealth. I would like to [apply / renew my coverage / replace my card]. I live in [city], Massachusetts. Thank you.",
      suggestions: [
        "I want to apply for MassHealth.",
        "I need to renew MassHealth.",
        "Prepare the English call.",
      ],
    },
    dmv_other: {
      reply:
        "Each state has its own DMV, with rules and a site different from the Massachusetts RMV. Use the buttons below to prepare the request, choose the state, and open the official site. Login and submission stay with you.",
      nextSteps: [
        "Say the state of your license, if you have not already.",
        "Check the expiration date and the documents they ask for.",
        "Open that state's official site.",
        "If you need to call, use the phone number on the official site.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to renew my driver's license. Can you tell me if I can renew online, or if I need an appointment? Thank you.",
      suggestions: [
        "I want to renew my license in California.",
        "I need the Texas DMV.",
        "Prepare the English call.",
      ],
    },
    plate_renewal: {
      reply:
        "Let's renew the plate. In Massachusetts that usually means signing in to myRMV, confirming the vehicle, reviewing the fee, and paying. Elpis prepares those steps. Login, payment, and submission stay with you on the official site.",
      nextSteps: [
        "Confirm that the insurance is active.",
        "Check for pending tickets, car tax, or EZ-Pass charges.",
        "Write down the plate number and plate type.",
        "Open myRMV, review the official fee, and pay yourself.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need to renew my vehicle registration. My plate number is [plate]. Can you tell me if I can renew online? Thank you.",
      suggestions: [
        "The insurance does not show on the RMV site.",
        "I need to book an RMV appointment.",
        "Prepare the English call.",
      ],
    },
    uscis_case: {
      reply:
        "USCIS case status can be checked on the official site with the receipt number. Elpis does not enter your USCIS account. You check the status and I help you understand the notice.",
      nextSteps: [
        "Get the receipt number from the USCIS letter.",
        "Open the official Case Status site.",
        "Paste the number and read the status.",
        "If the notice is not clear, bring the text so I can explain it.",
      ],
      englishScript:
        "Hello, I am calling about my USCIS case. My receipt number is [receipt number]. Can you tell me the current status? Thank you.",
      suggestions: [
        "What does Case Was Received mean?",
        "I cannot find the receipt number.",
        "Prepare the English call.",
      ],
    },
    rmv_renewal: {
      reply:
        "Let's renew your driver's license at the RMV. In Massachusetts, renewal is usually done on the RMV site, by mail, or at an office, depending on the license type and whether it is still valid.\n\nHave ready: your current license, proof of Massachusetts address, and a photo ID. If the license expired a long time ago, you may need an in-person appointment.\n\nUse the buttons below to prepare the request, open myRMV, or call the RMV. Login and submission stay with you on the official site.",
      nextSteps: [
        "Check the expiration date on your license.",
        "Gather ID, proof of address, and the current license.",
        "Check the RMV site to see if you can renew online.",
        "If you need to go in person, book an appointment first.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to renew my Massachusetts driver's license. My license number is [number], and it expires on [date]. Can you tell me if I can renew online, or if I need to schedule an appointment at an RMV service center? I can provide proof of Massachusetts residency if needed. Thank you.",
      suggestions: [
        "Prepare the English call.",
        "I need to book an RMV appointment.",
        "Which documents should I bring?",
      ],
    },
    rmv_appointment: {
      reply:
        "The RMV appointment starts at mass.gov/myRMV, under Schedule a Service Center Appointment. The site asks for name, email, and phone, puts you on a list, and later sends a personal link that expires in 24 hours. Elpis prepares the request. The captcha, time choice, and confirmation stay with you on the official site.",
      nextSteps: [
        "Say the service and the city.",
        "Open myRMV and request the appointment on the official site.",
        "Check email: the personal link expires in 24 hours.",
        "Bring the documents listed in the confirmation.",
      ],
      englishScript:
        "Hello, I need to schedule an appointment at the RMV. I need help with [renewing my license / a first license / an address change]. I live in [city], Massachusetts. What is the next available appointment, and which documents should I bring? My name is [your name], and my phone number is [number]. Thank you.",
      suggestions: [
        "I want to renew my license.",
        "What do I say when I call?",
        "Which documents should I bring?",
      ],
    },
    clinic_appointment: {
      reply:
        "I can help you book a medical visit. First confirm whether it is a primary care clinic, a specialist, or urgent care. Have your full name, date of birth, phone number, and insurance card if you have one.\n\nIf the front desk speaks only English, use the script below. If this is an emergency, call 911.",
      nextSteps: [
        "Write the reason for the visit in one simple sentence.",
        "Have insurance, ID, and a medicine list ready.",
        "Call or use the clinic portal.",
        "Ask for an interpreter if you need one.",
      ],
      englishScript:
        "Hello, my name is [your name]. I would like to schedule an appointment with a doctor. I am a new / returning patient. The reason for my visit is [reason]. My date of birth is [date], and my phone number is [number]. I have [insurance name], member ID [id]. Do you have availability this week? Thank you.",
      suggestions: [
        "This is my first visit to that clinic.",
        "I need an interpreter.",
        "Prepare the English call.",
      ],
    },
    government_office: {
      reply:
        "Government offices in the US almost always ask for an appointment, original documents, and sometimes a form filled out before the visit. Tell me which office it is and what you need to resolve. I will organize the steps and what to say.",
      nextSteps: [
        "Confirm the office name and the reason for the visit.",
        "Check the official site to see if you need an appointment.",
        "Gather ID, proofs, and letters you received.",
        "Arrive early.",
      ],
      englishScript:
        "Hello, my name is [your name]. I received a letter from your office about [topic], and I need help understanding the next step. I would like to schedule an appointment or speak with someone who can assist me. I can bring my ID and the letter. Thank you.",
      suggestions: [
        "I received a letter from the government.",
        "I need to book an appointment.",
        "Prepare the English call.",
      ],
    },
    form_help: {
      reply:
        "I can help you understand a form field by field. Tell me the form name or the questions that are confusing.\n\nDo not send full document numbers in this prototype chat. Use examples such as \"my SSN\" or \"my address\".",
      nextSteps: [
        "Say the form name and the office.",
        "List the fields you did not understand.",
        "I will explain what each field asks for, in English.",
        "Review everything before you sign or submit.",
      ],
      englishScript:
        "Hello, I need help completing a form from your office. I do not understand some of the questions, especially [field names]. Can someone explain what information is required? Thank you.",
      suggestions: [
        "What does Social Security Number mean?",
        "How do I fill in the address?",
        "Prepare the English call.",
      ],
    },
    general_help: {
      reply:
        "Understood. I can guide everyday tasks in the US: RMV, clinic, government offices, and forms. Tell me a bit more — what you need to do, in which city, and whether you already tried calling or opening the site.",
      nextSteps: [
        "Say the goal in one sentence.",
        "Include the city, if you know it.",
        "I will return the next steps and an English script if that helps.",
      ],
      englishScript:
        "Hello, my name is [your name]. I need help with [task]. I would like assistance in simple English. Thank you.",
      suggestions: [
        "I want to renew my driver's license at the RMV.",
        "I need to book an RMV appointment.",
        "I need help with a form.",
      ],
    },
  },
};

const SCRIPT_REQUEST = /(ingl[eê]s|english|liga[cç][aã]o|llamada|roteiro|guion|script|o que eu digo|qu[eé] digo|what (do|should) i say)/i;

export function buildMockReply({ message, language, intent, history = [], state = null }) {
  const lang = language === "es" || language === "en" ? language : "pt";
  const pack = COPY[lang][intent] || COPY[lang].general_help;
  const wantsScript = SCRIPT_REQUEST.test(message);
  const lastAssistant = [...history].reverse().find((item) => item.role === "assistant");

  let reply = pack.reply;
  if (intent === "dmv_other" && state) {
    const names = {
      AL: "Alabama", AK: "Alaska", AZ: "Arizona", AR: "Arkansas", CA: "California",
      CO: "Colorado", CT: "Connecticut", DE: "Delaware", DC: "District of Columbia",
      FL: "Florida", GA: "Georgia", HI: "Hawaii", ID: "Idaho", IL: "Illinois",
      IN: "Indiana", IA: "Iowa", KS: "Kansas", KY: "Kentucky", LA: "Louisiana",
      ME: "Maine", MD: "Maryland", MA: "Massachusetts", MI: "Michigan", MN: "Minnesota",
      MS: "Mississippi", MO: "Missouri", MT: "Montana", NE: "Nebraska", NV: "Nevada",
      NH: "New Hampshire", NJ: "New Jersey", NM: "New Mexico", NY: "New York",
      NC: "North Carolina", ND: "North Dakota", OH: "Ohio", OK: "Oklahoma", OR: "Oregon",
      PA: "Pennsylvania", RI: "Rhode Island", SC: "South Carolina", SD: "South Dakota",
      TN: "Tennessee", TX: "Texas", UT: "Utah", VT: "Vermont", VA: "Virginia",
      WA: "Washington", WV: "West Virginia", WI: "Wisconsin", WY: "Wyoming",
    };
    const stateName = names[state] || state;
    reply =
      lang === "es"
        ? `Vamos a resolver esto en el DMV de ${stateName}. Cada estado tiene su propio sitio y sus propias reglas.\n\n${reply}`
        : lang === "en"
        ? `Let's handle this at the ${stateName} DMV. Each state has its own site and rules.\n\n${reply}`
        : `Vamos resolver isso no DMV de ${stateName}. Cada estado tem o próprio site e as próprias regras.\n\n${reply}`;
  }
  if (wantsScript && pack.englishScript) {
    reply =
      lang === "es"
        ? "Aquí está el guion en inglés. Puedes leerlo tal cual, o cambiar lo que está entre corchetes."
        : lang === "en"
        ? "Here is the English script. You can read it as is, or change what is in brackets."
        : "Aqui está o roteiro em inglês. Você pode ler assim mesmo, ou trocar o que está entre colchetes.";
  } else if (wantsScript && lastAssistant?.englishScript) {
    reply =
      lang === "es"
        ? "Este es el guion en inglés de la conversación anterior."
        : lang === "en"
        ? "This is the English script from the previous conversation."
        : "Este é o roteiro em inglês da conversa anterior.";
  }

  return {
    language: lang,
    intent,
    reply,
    nextSteps: pack.nextSteps,
    englishScript: pack.englishScript || lastAssistant?.englishScript || null,
    suggestions: pack.suggestions,
    source: "mock",
    state,
  };
}

export function welcomePayload(language = "pt") {
  const lang = language === "es" || language === "en" ? language : "pt";
  const pack = COPY[lang].greeting;
  return {
    language: lang,
    intent: "greeting",
    reply: pack.reply,
    nextSteps: pack.nextSteps,
    englishScript: pack.englishScript,
    suggestions: pack.suggestions,
    source: "mock",
  };
}
