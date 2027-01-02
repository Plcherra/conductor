# iOS TestFlight release

This is the first iOS build path for Elpis. Pedro builds on a Mac with Xcode and an **individual** Apple Developer account, then uploads to TestFlight.

The repository does not upload to App Store Connect. Do these steps after this change is merged, or from this branch if you are testing the pull request.

## What this change already did

- Bundle ID: `com.helloelpis.app`
- Display name: `Elpis`
- App icons from the Horizon kit, 1024×1024 marketing icon with **no alpha**
- Launch screen with the Horizon mark on white
- Custom URL scheme `com.helloelpis.app://login-callback/`
- Associated Domains entitlement for `helloelpis.com` and `www.helloelpis.com`
- Permission strings in English, with Portuguese and Spanish `InfoPlist.strings`
- `PrivacyInfo.xcprivacy`
- `ITSAppUsesNonExemptEncryption` = false
- In-app **Settings → Delete account**

## One-time Apple setup

1. Enroll at [https://developer.apple.com/programs/enroll/](https://developer.apple.com/programs/enroll/) with the individual account.
2. In [Certificates, Identifiers & Profiles](https://developer.apple.com/account/resources/identifiers/list), create an App ID:
   - Description: `Elpis`
   - Bundle ID: Explicit, `com.helloelpis.app`
   - Capabilities: Associated Domains
3. In [App Store Connect](https://appstoreconnect.apple.com), create the app:
   - Platform: iOS
   - Name: `Elpis`
   - Primary language: English (U.S.)
   - Bundle ID: `com.helloelpis.app`
   - SKU: `elpis-ios`
   - User Access: Full Access
4. Team ID is `7N42NS8B9B`. Confirm it on the Apple Developer membership page if needed.

## Universal Links (optional for the first TestFlight, required later)

Custom-scheme redirects work for TestFlight without this. Universal Links need the Team ID on the live site.

1. `site/well-known/apple-app-site-association` already uses `7N42NS8B9B.com.helloelpis.app`. The Vercel build copies that file to `public/.well-known/apple-app-site-association`.
2. Deploy the marketing site so this URL returns JSON with **Content-Type `application/json`** and **no redirect**:
   - `https://helloelpis.com/.well-known/apple-app-site-association`
   - `vercel.json` already sets that Content-Type header. The `/app` rewrites do not apply to this path.
3. In Xcode, confirm Runner → Signing & Capabilities uses Team `7N42NS8B9B` (`DEVELOPMENT_TEAM` is set on Debug, Release, and Profile) and Associated Domains lists:
   - `applinks:helloelpis.com`
   - `applinks:www.helloelpis.com`

## Supabase Auth redirect URLs

In Supabase, open **Authentication → URL Configuration**. Keep the Site URL as `https://helloelpis.com/app/`.

Add these Redirect URLs if they are not already there:

- `https://helloelpis.com/app/**`
- `https://www.helloelpis.com/app/**`
- `https://helloelpis.com/auth/callback`
- `https://www.helloelpis.com/auth/callback`
- `com.helloelpis.app://login-callback/`
- `com.helloelpis.app://login-callback/**`
- `http://localhost:*/**`

The iOS app sends `emailRedirectTo` / `redirectTo` as `com.helloelpis.app://login-callback/`. The website still uses `https://helloelpis.com/app/`.

## Backend that account deletion and Calendar need

Apply migrations and deploy functions after merge. This repository does not write to the live project.

```bash
supabase db push --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-oauth-start --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-oauth-callback --project-ref pkowdlmebkayaapdcrnn --no-verify-jwt
supabase functions deploy delete-account --project-ref pkowdlmebkayaapdcrnn
```

`delete-account` needs the service role, which Supabase injects. Do not put that key in the Flutter app.

## Build on a Mac

You need Flutter 3.50.4, Xcode, and CocoaPods if Xcode asks for it.

```bash
git clone https://github.com/Plcherra/elpis.git
cd elpis
flutter pub get
cd ios
open Runner.xcworkspace
```

In Xcode:

1. Select the **Runner** target.
2. Open **Signing & Capabilities**.
3. Check **Automatically manage signing**.
4. Team: `7N42NS8B9B` (the individual Apple Developer team).
5. Bundle Identifier: `com.helloelpis.app`.
6. Confirm Associated Domains is present. If Xcode asks to enable it, accept.

Then:

1. Connect an iPhone or pick **Any iOS Device (arm64)**.
2. Product → Scheme → Runner.
3. Product → Destination → Any iOS Device.
4. Product → Archive.
5. When the Organizer opens, select the archive → **Distribute App**.
6. Choose **App Store Connect** → **Upload**.
7. Keep the default signing options. Upload.

If Archive is greyed out, the destination is still a simulator. Switch to Any iOS Device.

Command-line alternative after signing is set:

```bash
flutter build ipa --release
```

Then upload `build/ios/ipa/*.ipa` with the Transporter app, or with:

```bash
xcrun altool --upload-app --type ios --file build/ios/ipa/*.ipa --apiKey YOUR_KEY --apiIssuer YOUR_ISSUER
```

The Xcode Organizer path is enough for the first TestFlight.

## TestFlight

1. In App Store Connect, open Elpis → **TestFlight**.
2. Wait until the build finishes processing. Apple emails when it is ready. This can take 10–30 minutes.
3. Answer the export-compliance question. This app sets `ITSAppUsesNonExemptEncryption` to false, so choose that it does not use non-exempt encryption.
4. Add yourself as an internal tester.
5. Install **TestFlight** on the iPhone, open the invite, and install Elpis.

## First-build checks

- Home screen name is **Elpis** and the icon is the green Horizon mark.
- Create an account, open the confirmation email on the iPhone, and confirm that Elpis opens.
- Use **Forgot my password** and confirm the reset link returns to the app.
- Connect Google Calendar and confirm the browser returns to Elpis.
- Open Account → **Delete account**, confirm, and check that the account can no longer sign in.

## Privacy answers for App Store Connect

When Apple asks for the privacy nutrition labels, the app collects:

- Email address, used for the account
- Name, used for the profile
- Other user content, the chat messages
- User ID

None of that is used for tracking. The camera, microphone, speech recognition, and photo library strings are already in the binary for the features landing in parallel TestFlight builds.
