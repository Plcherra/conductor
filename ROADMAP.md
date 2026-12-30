# Elpis roadmap

Elpis is the trilingual assistant at [helloelpis.com](https://helloelpis.com). Signed-in chat uses Grok through Supabase Edge Functions. Google Calendar and Gmail are live. Elpis still never asks for a third-party password.

## Done

- Language, country, and state onboarding in Portuguese, Spanish, and English
- Chat home with skills, services, and official-site handoff
- Elpis accounts with email and password
- Branded auth email through Resend
- Per-user profile, chat, and session data in Supabase (`pkowdlmebkayaapdcrnn`)
- Signed-in chat through the `chat` Edge Function and Grok
- Google Calendar connect with read-only OAuth
- Gmail connect with read-only OAuth, mail search, and explain-this-email
- Chat microphone for Portuguese, Spanish, and English speech-to-text
- Read a letter: photograph or upload mail and get a plain-language explanation plus next steps
- Grok-guided checklists that replaced the scripted RMV, plate, and form flows
- Call helper for official phone lines, with an English script and spoken rehearsal
- Store readiness for iOS and Android, including native auth return, icons, and account deletion
- Marketing site and Flutter web app on Vercel, with Cloudflare DNS on `helloelpis.com`
- Mobile shell with Conversa, Serviços, Contas, and Conta
- Restored chats keep the original message order

## Next

1. Store launch: iOS first, then Android.
2. Keep myRMV, MyMassGov, other state DMVs, myUSCIS, and my Social Security as official-site handoff. Those services do not offer a public citizen-account connection.
3. Google verification before Gmail can leave Testing mode for a public launch.

## Later

- Spoken replies after voice input
