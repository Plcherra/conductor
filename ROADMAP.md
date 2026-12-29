# Conductor roadmap

Tomorrow is for official connections. Conductor still never asks for a third-party password.

## Done

- Language, country, and state onboarding
- Chat home with skills, services, and official-site handoff
- Plate renewal and RMV appointment prep that stop before login and payment
- Conductor accounts with email and password
- Per-user profile, chat, and session data in Supabase
- Mobile shell with Conversa, Serviços, Contas, and Conta
- Restored chats keep the original message order

## Tomorrow

1. Confirm publishing and create the GitHub repository.
2. Set the published app URL in Supabase Auth redirect settings, and decide whether new accounts must confirm email.
3. Write a short privacy policy that says what Conductor stores and what it never stores.
4. Create the Google Cloud project for Gmail and Calendar, with the smallest read-only scopes.
5. Create the Microsoft Entra app for Outlook mail and calendar.
6. Submit the Yahoo Mail access request. Yahoo does not offer self-serve mailbox access.
7. Start the Epic on FHIR patient-app registration for MyChart.
8. Ask MassHealth for Patient Access API developer access.
9. Add a backend that keeps OAuth client secrets and stores tokens against the Conductor account.
10. Keep myRMV, MyMassGov, other state DMVs, myUSCIS, and my Social Security as official-site handoff. Those services do not offer a public citizen-account connection.

## Later

- OpenAI key on the server, if the local assistant is no longer enough
- Voice input and spoken replies
- A native phone build after the mobile web shell is stable
- Custom email sender for account confirmation and password reset
