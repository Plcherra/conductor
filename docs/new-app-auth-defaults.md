# New app auth defaults

Use this checklist when creating a new app so account screens and emails start ready.

## Show password

- Every password field on sign-up, sign-in, password reset, and password change has an eye icon.
- The icon shows and hides the password.
- The control has a localized tooltip and semantics label.
- The toggle stays usable at phone width.

## Confirmation landing

- Sign-up, magic link, and password reset pass a redirect URL from config.
- Production redirect is the published app URL.
- Localhost uses the running origin so the email link returns to the dev app.
- A valid confirmation link lets the auth client pick up the session, signs the user in, and shows a localized welcome such as "Email confirmed, welcome".
- An expired or invalid link shows a friendly localized screen with **Resend confirmation email** and **Log in**.
- Password reset includes a forgot-password link and a set-new-password screen after the reset link.

## Branded emails

- Confirm signup, magic link, reset password, change email, and invite have HTML templates.
- Templates use the app colors, a text wordmark until a logo exists, and inline CSS that works in Gmail and Outlook.
- Each template is trilingual with Go conditionals on `{{ .Data.language }}` (`pt`, `es`, `en`, default `en`).
- Sign-up writes language into user metadata and the profile row.
- Templates use `{{ .ConfirmationURL }}`, a plain-text fallback link, support email, and the privacy page.
- Subjects are localized.

## Custom SMTP

- Auth mail is sent through a custom SMTP provider, not the default Auth mailer.
- Sender name and address match the product domain.
- Dashboard Site URL and redirect URLs include production, `www`, and localhost.
- Secrets stay in the provider and the Auth dashboard. They are never committed.
