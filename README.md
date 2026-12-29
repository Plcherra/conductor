# Conductor

Conductor is a bilingual assistant prototype for Portuguese and Spanish speakers in the United States. The app starts by asking for a language, then a name, country, and US state. After that, Conductor is the hub: chats, skills such as call scripts and interpreter help, and services such as RMV, DMV, MassHealth, and MyChart. Official accounts stay on the official site. Conductor starts that login, waits for you to come back, and then continues the task. It does not store those passwords or act inside the account.

This version is a Flutter chat app with a local mock assistant. An optional Node.js backend can sit in front of OpenAI (or a compatible API). Conductor can prepare a packet, open the official site, and help with a call for Massachusetts RMV, other state DMVs, MyChart, and MassHealth. The user logs in and submits themselves. Conductor does not take over the phone or browser, and it never asks for a password.

## Run the Flutter app

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```bash
flutter pub get
flutter run
```

The app starts in **local assistant** mode, so you can try it immediately with no API keys.

### Example conversation

1. Choose **Português** or **Español**, then enter a name, country, and US state.
2. From the hub, open a skill, a service, or **Falar com o Conductor**.
3. Tap **Quero renovar minha carteira de motorista no RMV.**
4. Conductor replies in Portuguese with next steps and an English call script.
5. Use **Preparar renovação** to build a packet, then open the official myRMV site and submit it yourself.
6. Use **Ligar para o RMV** to practice the call and dial the official Contact Center from your phone.
7. Open **Contas oficiais**, start myRMV or another service, sign in on the official site, then come back and tell Conductor what happened.
8. Try **Preciso entrar no MyChart.**, **Preciso de ajuda com o MassHealth.**, or **Quero renovar a carteira na Califórnia.**

You can also type freely, for example `Preciso marcar horário no RMV.`

Conversation history is stored on the device.

## Optional backend

The backend detects language and intent, returns a reply in the user's language, and can generate an English call script.

```bash
cd backend
cp .env.example .env
npm install
npm start
```

The API listens on `http://127.0.0.1:8787`.

- `GET /health`
- `POST /api/chat` with `{ "message": "...", "language": "pt" | "es", "history": [] }`

If `OPENAI_API_KEY` is empty, the backend uses the same mock assistant as the app. To use a real model, put the key in `backend/.env`:

```bash
OPENAI_API_KEY=sk-...
OPENAI_BASE_URL=https://api.openai.com/v1
OPENAI_MODEL=gpt-4o-mini
```

Point Flutter at the backend:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8787
```

On a phone or emulator, use your machine's LAN address instead of `127.0.0.1`. If the backend is down, the app falls back to the local assistant.

Never put the OpenAI key in the Flutter app. Keep it on the server.

## Project layout

```
lib/
  core/           theme, copy, compile-time config
  models/         messages, replies, conversations, profile
  services/       assistant client, mock engine, history, official sessions, voice stubs
  plugins/        skills and service plugins
  state/          Riverpod chat and profile controllers
  features/account/ language-first onboarding and official account sessions
  features/hub/   skills, services, and official accounts
  features/chat/  assistant-style chat UI and animations
  features/rmv/   Massachusetts RMV packet, official myRMV handoff, call practice
  features/tasks/ MyChart, MassHealth, and other-state DMV flows
backend/          Express API with mock + OpenAI modes
```

## Official sites and calls

The same pattern applies to MyChart, MassHealth, and other state DMVs: prepare a short packet, open the official site, and keep login and submission with the user.

- MyChart: [Find your MyChart](https://www.mychart.org/l/en-us/login/). Each hospital has its own portal and phone number.
- MassHealth: [official apply page](https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan) and customer service at 800-841-2900.
- Other states: pick the state and open that state's official motor-vehicle site. The USAGov directory is [usa.gov/state-motor-vehicle-services](https://www.usa.gov/state-motor-vehicle-services).

## RMV forms and calls

After an RMV reply, Conductor can:

- Collect a short prep packet (name, city, expiry, documents). It does not ask for a password, full license number, or SSN.
- Open the official site at [mass.gov/myRMV](https://www.mass.gov/myrmv) so the user logs in and submits.
- Practice the English call, then open the phone dialer to the RMV Contact Center at 857-368-8000.

On a desktop browser, **Ligar agora** may not place a call. Copy the number or use a phone.

## Later: voice

`lib/services/voice_gateway.dart` is the seam for speech-to-text and text-to-speech. The microphone button is already in the composer and currently explains that voice is coming soon.

## Tests

```bash
flutter test
cd backend && npm test
```
