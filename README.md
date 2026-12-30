# Elpis

Elpis is an assistant for Portuguese, Spanish, and English speakers in the United States. The app starts by asking for a language, then an Elpis account, then a name, country, and US state. After that, the home screen is the chat. The chosen language applies to the whole app and can be changed in Settings. On a phone, the bottom bar opens Chat, Services, Accounts, and Account. On a wide screen, skills, services, and accounts sit beside the conversation. Signed-in chat goes through the `chat` Edge Function and Grok. Google Calendar and Gmail can be connected with read-only Google authorization. Outlook and Yahoo Mail still show a labeled sample. myRMV, MyMassGov, DMV, USCIS, and Social Security accounts cannot be handed to Elpis. For paperwork goals, Elpis builds a Grok-guided checklist. You check off steps, and you finish on the official site.

Unsigned local runs and widget tests still use the in-app mock assistant. An optional Node.js backend can sit in front of OpenAI (or a compatible API). Elpis can build a checklist, open the official site, and rehearse an English call for Massachusetts RMV, other state DMVs, MyChart, MassHealth, USCIS, and SSA. The user logs in and submits themselves. Elpis does not take over the phone or browser, and it never asks for a password. Elpis is not a lawyer and does not give legal advice.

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

Without a signed-in Supabase session, the app uses the **local assistant**, so widget tests and unsigned local runs still work. After sign-in, chat uses the `chat` Edge Function.

### Example conversation

1. Choose **Português**, **Español**, or **English**, create an Elpis account with email and password, then enter a name, country, and US state.
2. The chat opens. Tap **Quero renovar a placa do carro.** or **Quero renovar minha carteira de motorista no RMV.**
3. Elpis replies in Portuguese with next steps and an English call script.
4. Use **Abrir checklist** to get a Grok-guided list of steps, documents, official links, deadlines, and where to go. Check off steps as you go. Progress stays with your Elpis account.
5. Open the official myRMV, Mass.gov, USCIS, or SSA link yourself. Elpis never logs in for you.
6. Use **Ensaio de ligação** to describe a call, get an English script with translation, and practice with spoken playback. Elpis does not place the call.
7. For USCIS or other immigration topics, Elpis points you to accredited representatives or immigration lawyers.
8. Open **Contas e conexões** to connect Google Calendar and Gmail, search recent mail, ask Elpis to explain a message, connect a sample Outlook or Yahoo account, or start an official myRMV, MassHealth, MyChart, USCIS, or Social Security session. The microphone button in chat turns speech into text in the chosen language.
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

## Supabase Edge Functions

Signed-in chat, Google Calendar, and Gmail live in `supabase/functions`. This repository does not deploy functions, apply migrations, or change the live project `pkowdlmebkayaapdcrnn`. After merge, the owner applies the migration and deploys.

Functions:

- `chat` — requires a user JWT. Rejects a reused `userMessageId`, reserves the hourly quota with the service role before calling Grok, loads `profiles.language`, recent conversation messages, and any checklist for that conversation under existing RLS, adds Calendar and Gmail context when those scopes are granted, and can load one Gmail message when the app sends `gmailMessageId`. It calls `https://api.x.ai/v1/chat/completions`, and upserts the user and assistant messages with the IDs shared with the client. The system prompt says Elpis is not legal advice and points immigration questions to accredited representatives or lawyers.
- `task-plan` — requires a user JWT. Asks Grok for a structured checklist (steps, documents, official https links, deadlines, locations) in the user's language and saves it to `task_plans`.
- `phone-script` — requires a user JWT. Asks Grok for an English call script, translation, key phrases, likely questions, and practice turns. It does not place a call.
- `google-oauth-start` — requires a user JWT. Stores a hash of the user id and a session nonce, then returns a Google consent URL with `calendar.readonly`, `gmail.readonly`, `openid`, and `email`. `include_granted_scopes` is true so an existing Calendar user can add Gmail without dropping the earlier grant.
- `google-oauth-callback` — registered redirect URI `https://pkowdlmebkayaapdcrnn.supabase.co/functions/v1/google-oauth-callback`. `verify_jwt` is false because Google redirects the browser here with no Elpis JWT. The function validates a single-use stored state, encrypts tokens with AES-GCM, stores them as pending, and redirects to `https://helloelpis.com/app/?calendar=pending&ticket=...` or `calendar=error`. Tokens are not usable until `google-oauth-complete` succeeds.
- `google-oauth-complete` — requires a user JWT. Accepts the pending ticket and the nonce saved by the initiating app session. It writes `google_connections` only when the signed-in user matches the user who started OAuth.
- `calendar-events` — returns the next 14 days of events and refreshes the access token when needed. A fetch error keeps `connected: true` so the app can still offer Disconnect.
- `gmail-messages` — lists or searches recent Gmail messages, or returns one message body, using the same encrypted tokens as Calendar. Requires `gmail.readonly`. A fetch error keeps `connected: true` so the app can still offer Disconnect.
- `google-disconnect` — revokes the Google token and deletes the stored connection.
- `explain-letter` — requires a user JWT. Reads a private `letter-scans` upload that belongs to the caller, sends the image as a base64 data URL or the PDF through the xAI Files API, and returns a structured explanation in the user's language. It never creates a public Storage URL.
- `cleanup-letter-scans` — deletes letter uploads older than 7 days through the Storage API. `verify_jwt` is false. Call it with `LETTER_SCAN_CRON_SECRET` or the service role key.

### Google Calendar and Gmail OAuth threat model

The callback cannot see the Elpis session cookie or JWT. An attacker who starts OAuth on their own account could send the Google consent URL to someone else. If the callback wrote tokens immediately, the victim's Google Calendar would attach to the attacker's Elpis account.

Mitigation:

1. Start stores `user_id`, `sha256(user_id)`, and `sha256(nonce)`. The app keeps the nonce in the initiating session.
2. Callback consumes the single-use state and stores encrypted tokens in `google_oauth_pending`. It does not write `google_connections`.
3. The app returns with a one-time ticket and calls `google-oauth-complete` with the current JWT and the stored nonce.
4. Complete writes the connection only when the JWT user matches the pending user and the nonce hash matches. A mismatched or missing session deletes the pending row.

A stolen ticket without the initiating nonce and matching Elpis session cannot finish the link.

Gmail uses the same encrypted token table and the same complete-after-nonce flow. Existing Calendar users who do not yet have `gmail.readonly` see **Allow Gmail access**, which starts incremental consent. Elpis never stores mailbox contents. Message text is fetched when the user lists mail or asks Grok to explain a message, and that text is sent to xAI only to answer that request.

The Google Cloud OAuth app is in **Testing** mode, which allows up to 100 test users. A CASA / restricted-scope security assessment is not required while the app stays in Testing. Before a public launch, add `gmail.readonly` on the consent screen, enable the Gmail API, keep the existing Calendar scope, and complete Google verification.

### Secrets

Set these as Edge Function secrets. Never commit the values.

| Secret | Required | Notes |
| --- | --- | --- |
| `XAI_API_KEY` | yes | xAI API key for Grok |
| `XAI_MODEL` | no | Defaults to `grok-4.7` |
| `GOOGLE_CLIENT_ID` | yes | Already set on the project |
| `GOOGLE_CLIENT_SECRET` | yes | Already set on the project |
| `GOOGLE_TOKEN_ENC_KEY` | yes | 32-byte key, base64. Generate with `openssl rand -base64 32` |
| `APP_REDIRECT_URL` | no | Defaults to `https://helloelpis.com/app/` |
| `LETTER_SCAN_CRON_SECRET` | yes, for cleanup | Shared secret for `cleanup-letter-scans`. Generate with `openssl rand -base64 32` |

Supabase injects `SUPABASE_URL` and the project API keys. Local serve can read `supabase/functions/.env` (gitignored). See `supabase/functions/.env.example`.

### Deploy after merge

Do these only after this change is merged. They are not run by CI.

```bash
# 1. Apply the new migrations
#    20261230190000_google_oauth_return_to.sql   (from the store-readiness PR)
#    20261230200000_letter_scans.sql
#    20261230210000_gmail_and_fixed_chat_rate.sql
#    20261230220000_task_plans.sql
supabase db push --project-ref pkowdlmebkayaapdcrnn

# 2. Set secrets (GOOGLE_CLIENT_ID and GOOGLE_CLIENT_SECRET should already exist)
supabase secrets set --project-ref pkowdlmebkayaapdcrnn \
  XAI_API_KEY=... \
  GOOGLE_TOKEN_ENC_KEY=... \
  LETTER_SCAN_CRON_SECRET=...
# optional:
# supabase secrets set --project-ref pkowdlmebkayaapdcrnn XAI_MODEL=grok-4.7

# 3. Deploy functions
supabase functions deploy chat --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy task-plan --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy phone-script --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-oauth-start --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-oauth-callback --project-ref pkowdlmebkayaapdcrnn --no-verify-jwt
supabase functions deploy google-oauth-complete --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy calendar-events --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy gmail-messages --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-disconnect --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy delete-account --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy explain-letter --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy cleanup-letter-scans --project-ref pkowdlmebkayaapdcrnn --no-verify-jwt
```

Keep `https://helloelpis.com/app/` in the Auth redirect list. Also add `com.helloelpis.app://login-callback/` for the iOS and Android apps. The Google OAuth client must keep `https://pkowdlmebkayaapdcrnn.supabase.co/functions/v1/google-oauth-callback` as an authorized redirect URI.

Native store builds are described in `docs/release-ios.md` and `docs/release-android.md`.

Pedro also needs these Google Cloud console changes before Gmail works for test users:

1. Enable the **Gmail API** on the same project as Calendar.
2. On the OAuth consent screen, add the scope `https://www.googleapis.com/auth/gmail.readonly`.
3. Keep the app in Testing and add each tester's Google account (limit 100).
4. Existing Elpis users who already connected Calendar must tap **Allow Gmail access** so Google can grant the new scope.

The letter-scan migration creates the private `letter-scans` bucket, per-user Storage policies, `letter_scans`, and `reserve_letter_scan_rate`. After deploy, schedule `cleanup-letter-scans` once a day. Enable `pg_cron` if the migration asks for it. The cleanup request must send `x-cron-secret: $LETTER_SCAN_CRON_SECRET`.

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
  features/guide/ Grok-guided checklists, official-site handoff, and call rehearsal
  features/rmv/   official link helpers
  features/tasks/ checklist and call actions after a chat reply
backend/          Express API with mock + OpenAI modes
site/             static marketing site, privacy, terms, and contact pages
scripts/          web build, Vercel build, and local static server
supabase/         Elpis tables, row-level security, and Edge Functions
```

GitHub Actions runs `flutter analyze`, `flutter test`, the Deno helper tests, the backend tests, the marketing-site build, and `flutter build web` on pull requests and on pushes to `main`. The workflow uploads the combined web build as an artifact and does not deploy it.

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

The same pattern applies to MyChart, MassHealth, USCIS, SSA, and other state DMVs: build a checklist, open the official site, and keep login and submission with the user.

- MyChart: [Find your MyChart](https://www.mychart.org/l/en-us/login/). Each hospital has its own portal and phone number.
- MassHealth: [official apply page](https://www.mass.gov/how-to/apply-for-masshealth-the-health-safety-net-or-the-childrens-medical-security-plan) and customer service at 800-841-2900.
- Other states: pick the state and open that state's official motor-vehicle site. The USAGov directory is [usa.gov/state-motor-vehicle-services](https://www.usa.gov/state-motor-vehicle-services).

## Checklists and call rehearsal

After a paperwork reply, Elpis can:

- Build a checklist with steps, documents, official links, deadlines, and where to go.
- Save checked-off steps to the signed-in account in `task_plans`.
- Open official sites such as [mass.gov/myRMV](https://www.mass.gov/myrmv). The user logs in and submits.
- Rehearse an English call with text-to-speech. Elpis does not place the call.

Elpis is not legal advice. Immigration and USCIS questions should go to an accredited representative or immigration lawyer.

## Voice input

The microphone button in chat uses on-device or browser speech recognition in Portuguese (Brazil), Spanish, or English, following the language chosen in Elpis. If the user denies the microphone or speech permission, the chat stays usable and asks them to type. Spoken replies are still later work. `lib/services/voice_gateway.dart` remains the seam for text-to-speech and assisted calls.

## Tests

```bash
flutter analyze
flutter test
cd backend && npm ci && npm test
deno test --allow-env supabase/functions/_shared/helpers_test.ts supabase/functions/_shared/letter_test.ts
deno check supabase/functions/chat/index.ts supabase/functions/task-plan/index.ts supabase/functions/phone-script/index.ts supabase/functions/gmail-messages/index.ts supabase/functions/google-oauth-start/index.ts supabase/functions/explain-letter/index.ts supabase/functions/cleanup-letter-scans/index.ts
```
