# Elpis

Elpis is an assistant prototype for Portuguese, Spanish, and English speakers in the United States. The app starts by asking for a language, then an Elpis account, then a name, country, and US state. After that, the home screen is the chat, like a Grok-style assistant. The chosen language applies to the whole app and can be changed in Settings. On a phone, the bottom bar opens Chat, Services, Accounts, and Account. On a wide screen, skills, services, and accounts sit beside the conversation. Tomorrow's official-connection work is listed in `ROADMAP.md`. Gmail, Outlook, Yahoo Mail, and Google Calendar can be connected when official authorization exists; this prototype shows a labeled example until those keys are added. myRMV, MyMassGov, DMV, USCIS, and Social Security accounts cannot be handed to Elpis. For a plate renewal or an RMV appointment, Elpis prepares the official steps, and you finish on myRMV.

This version is a Flutter chat app with a local mock assistant. An optional Node.js backend can sit in front of OpenAI (or a compatible API). Elpis can prepare a packet, open the official site, and help with a call for Massachusetts RMV, other state DMVs, MyChart, and MassHealth. The user logs in and submits themselves. Elpis does not take over the phone or browser, and it never asks for a password.

## Run the Flutter app

You need [Flutter](https://docs.flutter.dev/get-started/install) 3.50.4.

```bash
flutter pub get
flutter run
```

The compiled site is not stored in git. From a fresh clone, build it with one command:

```bash
npm run build
```

That runs `scripts/build-web.mjs`, which builds the Flutter app to `public/app` with `--base-href /app/` and then builds the marketing site into `public`. Then serve the local build:

```bash
npm start
```

The marketing site is at `http://127.0.0.1:43191/`. The Flutter app is at `http://127.0.0.1:43191/app/`.

The app starts in **local assistant** mode, so you can try it immediately with no API keys.

### Example conversation

1. Choose **Português**, **Español**, or **English**, create an Elpis account with email and password, then enter a name, country, and US state.
2. The chat opens. Tap **Quero renovar a placa do carro.** or **Quero renovar minha carteira de motorista no RMV.**
3. Elpis replies in Portuguese with next steps and an English call script.
4. For a plate, use **Preparar a placa**, confirm insurance and the plate number, then open myRMV and pay yourself.
5. For an RMV visit, use **Preparar o horário**, enter the city, then open myRMV. The personal booking link arrives by email and expires in 24 hours.
6. For a license, use **Preparar renovação** to build a packet, then open the official myRMV site and submit it yourself.
7. Use **Ligar para o RMV** to practice the call and dial the official Contact Center from your phone.
8. Open **Contas e conexões** to connect a sample Gmail, Outlook, Yahoo, or Calendar, or to start an official myRMV, MassHealth, MyChart, USCIS, or Social Security session.
9. Try **Preciso entrar no MyChart.**, **Preciso de ajuda com o MassHealth.**, **Quero ver o status do meu caso no USCIS.**, or **Quero renovar a carteira na Califórnia.**

You can also type freely, for example `Preciso marcar horário no RMV.`

Each person creates an Elpis account with email and password. Conversation history, the profile, official session notes, and sample account flags belong to that account. Row-level security keeps one person from reading another person's rows. Elpis does not store Social Security numbers, full license numbers, or passwords for RMV, MyChart, MassHealth, or email.

The Flutter app uses the public Supabase URL and publishable key. You can override them with `--dart-define=SUPABASE_URL=...` and `--dart-define=SUPABASE_PUBLISHABLE_KEY=...`. Never put a secret or service-role key in the app.

If the Elpis project still requires email confirmation, a new account has to confirm the email before sign-in. Password reset emails need the app URL in the project's Auth redirect list.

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
- `POST /api/chat` with `{ "message": "...", "language": "pt" | "es" | "en", "history": [] }`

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
  services/       assistant client, mock engine, local stores, Supabase sync, voice stubs
  plugins/        skills and service plugins
  state/          Riverpod chat and profile controllers
  features/account/ language-first onboarding and official account sessions
  features/hub/   skills, services, and official accounts
  features/chat/  assistant-style chat UI and animations
  features/shell/ mobile tabs for chat, services, accounts, and profile
  features/rmv/   Massachusetts RMV packet, official myRMV handoff, call practice
  features/tasks/ MyChart, MassHealth, and other-state DMV flows
backend/          Express API with mock + OpenAI modes
site/             static marketing site, privacy, terms, and contact pages
scripts/          web build, Vercel build, and local static server
supabase/         Elpis tables and row-level security
```

GitHub Actions runs `flutter analyze`, `flutter test`, the backend tests, the marketing-site build, and `flutter build web` on pull requests and on pushes to `main`. The workflow uploads the combined web build as an artifact and does not deploy it.

## Marketing site

The public pages live in `site/` and are plain HTML, CSS, and a little JavaScript. They are not part of the Flutter bundle. The generator writes Portuguese, Spanish, and English versions of the home page, privacy policy, terms, and contact page. The first visit follows the browser language and falls back to English. The canonical domain is `https://helloelpis.com`. Change the legal entity name and support email in `site/config.json` before a public launch. `support@helloelpis.com` is still a placeholder until that mailbox exists.

To build only the marketing site:

```bash
npm run build:site
```

## Hosting on Vercel

Do not create the Vercel project from this repository's CI. When you are ready:

1. In Vercel, import the GitHub repository. Leave the framework preset as Other.
2. Keep the build command and output directory from `vercel.json`. The build command is `node scripts/vercel-build.mjs`. That script installs Flutter 3.50.4 on the Vercel builder if needed, builds the Flutter web app into `public/app` with base href `/app/`, and builds the marketing site into `public`.
3. After the first deploy, add the custom domain `helloelpis.com` and `www.helloelpis.com` if you want both. The site already uses `https://helloelpis.com` in canonical tags, hreflang tags, the sitemap, and the privacy and terms pages.
4. In the Supabase Auth URL settings, add `https://helloelpis.com/app/` as a redirect URL.

Vercel cannot run Flutter by itself, so the build command clones Flutter during the Vercel build. GitHub Actions already builds the same files for CI, but production deploys stay on Vercel's Git integration. This repository does not deploy and does not create a Vercel project.

The privacy policy and terms are drafts for the current app. Have a lawyer review them before a public launch.

## Official sites and calls

The same pattern applies to MyChart, MassHealth, and other state DMVs: prepare a short packet, open the official site, and keep login and submission with the user.

- MyChart: [Find your MyChart](https://www.mychart.org/l/en-us/login/). Each hospital has its own portal and phone number.
- MassHealth: [official apply page](https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan) and customer service at 800-841-2900.
- Other states: pick the state and open that state's official motor-vehicle site. The USAGov directory is [usa.gov/state-motor-vehicle-services](https://www.usa.gov/state-motor-vehicle-services).

## RMV forms and calls

After an RMV reply, Elpis can:

- Collect a short prep packet (name, city, expiry, documents). It does not ask for a password, full license number, or SSN.
- Open the official site at [mass.gov/myRMV](https://www.mass.gov/myrmv) so the user logs in and submits.
- Practice the English call, then open the phone dialer to the RMV Contact Center at 857-368-8000.

On a desktop browser, **Ligar agora** may not place a call. Copy the number or use a phone.

## Later: voice

`lib/services/voice_gateway.dart` is the seam for speech-to-text and text-to-speech. The microphone button is already in the composer and currently explains that voice is coming soon.

## Tests

```bash
flutter analyze
flutter test
cd backend && npm ci && npm test
```
