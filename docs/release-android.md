# Android Play internal and closed testing

This is the first Play Console path for Elpis. Build a signed App Bundle on a machine with Flutter and the Android SDK, then upload it to an internal or closed test.

The repository does not create the Play Console app and does not upload the bundle.

## What this change already did

- Application ID and namespace: `com.helloelpis.app`
- Display name: `Elpis`
- Launcher icons from the Horizon kit, including adaptive icons
- Launch screen with the Horizon mark on white
- Custom URL scheme `com.helloelpis.app://login-callback/`
- App Links intent filters for `https://helloelpis.com/app` and `/auth/callback`
- `INTERNET`, microphone, camera, and photo permissions
- Release signing reads `android/key.properties` when that file exists

## Create an upload key

Do this once. Keep the keystore and passwords out of git, chat, and email.

```bash
keytool -genkey -v \
  -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -alias elpis
```

Move `upload-keystore.jks` to a private folder, for example `~/keys/elpis-upload-keystore.jks`.

Copy the example file and fill in the real values:

```bash
cp android/key.properties.example android/key.properties
```

`android/key.properties`:

```
storePassword=YOUR_STORE_PASSWORD
keyPassword=YOUR_KEY_PASSWORD
keyAlias=elpis
storeFile=/absolute/path/to/elpis-upload-keystore.jks
```

`android/key.properties` and `*.jks` are gitignored.

Print the upload certificate SHA-256. Play App Links need this value, and later the Play App Signing value too:

```bash
keytool -list -v -keystore ~/keys/elpis-upload-keystore.jks -alias elpis
```

Copy the `SHA256:` line.

## Play Console

1. Open [https://play.google.com/console](https://play.google.com/console) and create the app:
   - Name: `Elpis`
   - Default language: English (United States)
   - App or game: App
   - Free or paid: Free
2. Complete the dashboard declarations that Play requires before a test track: privacy policy `https://helloelpis.com/privacy`, ads, content rating, target audience, news app, COVID, data safety, government apps.
3. Data safety: Elpis collects email, name, and chat messages for app functionality. It does not sell data. Users can delete the account in the app.
4. Create a closed testing track, or use internal testing first:
   - **Testing → Internal testing** for a fast install on your own devices
   - **Testing → Closed testing** for a named list of testers
5. Add tester emails or a Google Group.

## App Links (optional for the first closed test)

Custom-scheme redirects work without Digital Asset Links. Verified App Links need the fingerprints on the live site.

1. Edit `site/well-known/assetlinks.json`.
2. Replace `REPLACE_WITH_UPLOAD_KEY_SHA256` with the upload certificate SHA-256, without the `SHA256:` prefix, keeping the colons.
3. After the first Play upload, open **Setup → App integrity → App signing** and copy the **App signing key certificate** SHA-256. Put that in `REPLACE_WITH_PLAY_APP_SIGNING_SHA256`.
4. Deploy the site and confirm:
   - `https://helloelpis.com/.well-known/assetlinks.json`

Until those values are real, Android may open the https link in the browser. The custom scheme still returns to the app.

## Supabase Auth redirect URLs

Same list as iOS. In **Authentication → URL Configuration**, keep Site URL `https://helloelpis.com/app/` and add:

- `https://helloelpis.com/app/**`
- `https://www.helloelpis.com/app/**`
- `https://helloelpis.com/auth/callback`
- `https://www.helloelpis.com/auth/callback`
- `com.helloelpis.app://login-callback/`
- `com.helloelpis.app://login-callback/**`
- `http://localhost:*/**`

The Android app sends `com.helloelpis.app://login-callback/`. The website still uses `https://helloelpis.com/app/`.

## Backend

```bash
supabase db push --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-oauth-start --project-ref pkowdlmebkayaapdcrnn
supabase functions deploy google-oauth-callback --project-ref pkowdlmebkayaapdcrnn --no-verify-jwt
supabase functions deploy delete-account --project-ref pkowdlmebkayaapdcrnn
```

## Build the App Bundle

```bash
flutter pub get
flutter build appbundle --release
```

The file is `build/app/outputs/bundle/release/app-release.aab`.

If `android/key.properties` is missing, Gradle still signs with the debug key so a local release run works. Play will reject that bundle. Create the upload key before the Play upload.

Confirm the package name:

```bash
bundletool dump manifest --bundle build/app/outputs/bundle/release/app-release.aab | head
```

`package` must be `com.helloelpis.app`.

## Upload

1. Play Console → Elpis → **Testing → Internal testing** or **Closed testing**.
2. **Create new release**.
3. Upload `app-release.aab`.
4. Release name: `1.0.0 (1)` or the current `version` from `pubspec.yaml`.
5. Review and start the rollout to the test track.
6. Open the testers’ opt-in link on the phone and install Elpis.

Internal testing is the fastest first install. Closed testing is the usual next step before production.

## First-build checks

- Launcher name is **Elpis** and the icon is the green Horizon mark.
- Create an account, open the confirmation email on the phone, and confirm Elpis opens.
- Reset the password from the email link.
- Connect Google Calendar and return to the app.
- Account → **Delete account** removes the account.

## Version bumps

`pubspec.yaml` has `version: 1.0.0+1`. The number after `+` is `versionCode`. Increase it for every Play upload, for example `1.0.0+2`.
