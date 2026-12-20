# LifeLink

Flutter Android client for LifeLink donor, requester and partner-bank workflows.
The project includes English and Urdu RTL support, light/dark themes, a built-in illustrative map, and Demo mode.

## Build

Requires Flutter stable, Java 17+, and Android SDK/build tools supported by the checked-in Gradle wrapper.
Create `mobile/env.json` from `mobile/env.example.json`. It may contain only `SUPABASE_URL` and `SUPABASE_ANON_KEY` (or a publishable key in place of the anon key). Leave both values empty for Demo mode. Never add a service-role key.

```sh
cd mobile
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
flutter build apk --release --dart-define-from-file=env.json
```

Without `mobile/android/key.properties`, release builds use Android's debug signing key and are for testing only. For a distributable APK, generate a private key and create `mobile/android/key.properties`:

```sh
keytool -genkey -v -keystore ~/lifelink-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias lifelink
```

Set `storeFile` to the keystore path and add `storePassword`, `keyAlias`, and `keyPassword` in `key.properties`. Back up the keystore securely; never commit it or the properties file.

## Runtime notes

Demo mode uses clearly labelled synthetic examples. Live mode uses the configured Supabase URL and public anon/publishable key. SMS delivery, push notifications, and external map services are not required to build; push is off and maps are illustrative. Phone OTP delivery requires a configured Supabase SMS provider. Do not put credentials or personal data in logs.


## Check-in QR functions

The `issue-checkin-qr` and `verify-checkin-qr` Edge Functions require a server-only
`QR_SIGNING_SECRET` containing at least 32 random bytes. Set it through the Supabase
secret manager in deployed environments, or in the ignored local
`supabase/functions/.env` file for local development. Never place it in Flutter,
`mobile/env.json`, or source control. The functions use the caller's authenticated
JWT and the project's anon/publishable key; they do not use a service-role key.

For a deployment, generate a secret and provide it directly to the CLI (do not print
or commit it):

```sh
supabase secrets set QR_SIGNING_SECRET="$(openssl rand -hex 32)"
```

A platform admin must also set the private `qr_ttl_seconds` workflow setting, for
example to 300 seconds, using `public.set_workflow_setting`. The setting is required;
QR issuance fails closed until it exists. Function request contracts:

- `POST /functions/v1/issue-checkin-qr` with `{ "response_id": "<uuid>" }` returns a signed `token` and `expires_at`.
- `POST /functions/v1/verify-checkin-qr` with `{ "token": "<token>", "blood_bank_id": "<uuid>" }` consumes it once and marks arrival. The authenticated bank staff membership must match the request's blood bank.

Run the cryptographic unit tests with `deno test supabase/functions/_shared/qr_test.ts` when Deno is installed. Database integration tests are in `supabase/tests/database/checkin_qr.test.sql`.
