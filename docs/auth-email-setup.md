# Elpis auth email setup

This repository does **not** change the live Supabase project. After the app change is merged, the owner still has to turn on branded mail in the dashboard.

Project ref: `pkowdlmebkayaapdcrnn`

Do not paste API keys, SMTP passwords, or service-role keys into git, chat, or the Flutter app.

## a) Custom SMTP with Resend

Supabase's built-in mailer sends the default Auth emails. Custom templates on a hosted project also need a custom sender.

1. Create a Resend account at [https://resend.com](https://resend.com).
2. Add the domain `helloelpis.com`.
3. In Cloudflare DNS for `helloelpis.com`, add the DNS records Resend shows (usually SPF, DKIM, and a return-path or MX record). Wait until Resend marks the domain verified.
4. Create a Resend API key. Copy it once and keep it out of the repository.
5. In Supabase, open **Authentication → Emails → SMTP Settings** and enable custom SMTP:
   - Host: `smtp.resend.com`
   - Port: `465`
   - Username: `resend`
   - Password: the Resend API key
   - Sender email: `no-reply@helloelpis.com`
   - Sender name: `Elpis`

Send a test message after saving. If mail does not arrive, check the Resend logs and the Cloudflare records before changing templates.

## b) Paste each template and subject

In Supabase, open **Authentication → Email Templates**. For each template below, paste the subject and the full HTML from the matching file in `supabase/templates/`.

The HTML is trilingual. Supabase fills `{{ .Data.language }}` from the user's metadata (`pt`, `es`, or `en`). If that value is missing, the template uses English. Sign-up writes `options.data.language` and also stores the language on `profiles`.

| Dashboard template | HTML file | Subject to paste |
| --- | --- | --- |
| Confirm signup | `supabase/templates/confirmation.html` | `{{ if eq .Data.language "pt" }}Confirme seu e-mail no Elpis{{ else if eq .Data.language "es" }}Confirma tu correo en Elpis{{ else }}Confirm your Elpis email{{ end }}` |
| Magic Link | `supabase/templates/magic_link.html` | `{{ if eq .Data.language "pt" }}Seu link para entrar no Elpis{{ else if eq .Data.language "es" }}Tu enlace para entrar a Elpis{{ else }}Your Elpis sign-in link{{ end }}` |
| Reset Password | `supabase/templates/recovery.html` | `{{ if eq .Data.language "pt" }}Crie uma nova senha no Elpis{{ else if eq .Data.language "es" }}Crea una nueva contraseña en Elpis{{ else }}Create a new Elpis password{{ end }}` |
| Change Email Address | `supabase/templates/email_change.html` | `{{ if eq .Data.language "pt" }}Confirme o novo e-mail no Elpis{{ else if eq .Data.language "es" }}Confirma el nuevo correo en Elpis{{ else }}Confirm your new Elpis email{{ end }}` |
| Invite user | `supabase/templates/invite.html` | `{{ if eq .Data.language "pt" }}Você foi convidado ao Elpis{{ else if eq .Data.language "es" }}Te invitaron a Elpis{{ else }}You are invited to Elpis{{ end }}` |

Keep `{{ .ConfirmationURL }}` in every template. Each message also includes a plain-text fallback line with the same link, plus `support@helloelpis.com` and the privacy page.

Turn on **Confirm email** under Authentication providers if new accounts must confirm before sign-in.

## c) URL configuration

In Supabase, open **Authentication → URL Configuration**.

- Site URL: `https://helloelpis.com/app/`
- Redirect URLs:
  - `https://helloelpis.com/app/**`
  - `https://www.helloelpis.com/app/**`
  - `https://helloelpis.com/auth/callback`
  - `https://www.helloelpis.com/auth/callback`
  - `com.helloelpis.app://login-callback/`
  - `com.helloelpis.app://login-callback/**`
  - `http://localhost:*/**`

The Flutter web app still sends `emailRedirectTo` / `redirectTo` as `https://helloelpis.com/app/` in production. On localhost it uses the current origin so a local confirmation link returns to the running app. The iOS and Android apps send `com.helloelpis.app://login-callback/`. Add any extra local port you use if the wildcard is not accepted. Keep the Site URL as `https://helloelpis.com/app/` so the website flow does not change.

## Local development

`supabase/config.toml` wires the same templates for `supabase start`. Local Auth mail is caught by the local inbox, not by Resend. Do not run `supabase db push` or dashboard writes from this repository unless the owner asks.
