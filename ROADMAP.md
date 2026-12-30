# Elpis roadmap

Elpis is the trilingual assistant at [helloelpis.com](https://helloelpis.com). Signed-in chat uses Grok through Supabase Edge Functions. Google Calendar is live. Gmail is next. Elpis still never asks for a third-party password.

## Done

- Language, country, and state onboarding in Portuguese, Spanish, and English
- Chat home with skills, services, and official-site handoff
- Plate renewal and RMV appointment prep that stop before login and payment
- Elpis accounts with email and password
- Branded auth email through Resend
- Per-user profile, chat, and session data in Supabase (`pkowdlmebkayaapdcrnn`)
- Signed-in chat through the `chat` Edge Function and Grok
- Google Calendar connect with read-only OAuth
- Marketing site and Flutter web app on Vercel, with Cloudflare DNS on `helloelpis.com`
- Mobile shell with Conversa, Serviços, Contas, and Conta
- Restored chats keep the original message order

## Next

1. Store launch: iOS first, then Android.
2. Snap a letter: photograph mail and get a plain-language explanation plus next steps.
3. Grok-guided tasks that replace the current scripted RMV, plate, and form flows.
4. Call helper for official phone lines.
5. Gmail connect with the smallest read-only scope, after Calendar.
6. Keep myRMV, MyMassGov, other state DMVs, myUSCIS, and my Social Security as official-site handoff. Those services do not offer a public citizen-account connection.

## Later

- Voice input and spoken replies
- A native phone build after the store listings are in review
