# Conductor

Conductor is a bilingual assistant prototype for Portuguese and Spanish speakers in the United States. People can type in Portuguese or Spanish, get calm next steps for real tasks (RMV, clinics, government offices, forms), and see the English they would use on a real call.

This version is a Flutter chat app with a local mock assistant. An optional Node.js backend can sit in front of OpenAI (or a compatible API). For RMV renewals, Conductor can prepare a form packet, open the official myRMV site, and start a real call from the user's phone. The user logs in and submits the form themselves. Conductor does not take over the phone or browser, and it never asks for a MyMassGov password.

## Run the Flutter app

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50 or newer.

```bash
flutter pub get
flutter run
```

The app starts in **local assistant** mode, so you can try it immediately with no API keys.

### Example conversation

1. Leave the language toggle on **PT**.
2. Tap **Quero renovar minha carteira de motorista no RMV.**
3. Conductor replies in Portuguese with next steps and an English call script.
4. Use **Preparar renovação** to build a packet, then open the official myRMV site and submit it yourself.
5. Use **Ligar para o RMV** to practice the call and dial the official Contact Center from your phone.
6. Switch to **ES** and try **Necesito hacer una cita en la clínica.**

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
  models/         messages, replies, conversations
  services/       assistant client, mock engine, history, voice stubs
  state/          Riverpod chat controller
  features/chat/  assistant-style chat UI and animations
  features/rmv/   form packet, official myRMV handoff, call practice and dialer
backend/          Express API with mock + OpenAI modes
```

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
