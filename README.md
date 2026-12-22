# LifeLink

Flutter Android client for donor, requester and partner-bank workflows. English/Urdu RTL, light/dark themes and Demo mode are included.

## Android build

Requires Flutter stable, Java 17+ and the Android SDK/build tools supported by the Gradle wrapper. Create `mobile/env.json` from `mobile/env.example.json`; it may contain only `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `MAPS_KEY`, and `APP_MODE`. Leave backend values empty for Demo mode. Never add a service-role key. `env.json` is Git-ignored.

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

Set `storeFile`, `storePassword`, `keyAlias` and `keyPassword` in `key.properties`. Back up the keystore securely; never commit either file.

## Runtime notes

Demo mode uses labelled synthetic examples. Live mode uses configured Supabase URL and public anon/publishable key. SMS, push and external maps are not required to build; maps are illustrative. Phone OTP delivery requires a configured Supabase SMS provider. Keep credentials and personal data out of logs.

## Check-in QR functions

`issue-checkin-qr` and `verify-checkin-qr` require server-only `QR_SIGNING_SECRET` (at least 32 random bytes), configured in Supabase secrets or ignored `supabase/functions/.env`. Never place it in Flutter or source control. Functions use the caller's authenticated JWT and anon/publishable key, not a service-role key.

```sh
supabase secrets set QR_SIGNING_SECRET="$(openssl rand -hex 32)"
```

Set private workflow setting `qr_ttl_seconds` to **600** via `public.set_workflow_setting`; QR issuance fails closed if it is missing. `POST /functions/v1/issue-checkin-qr` accepts `{"response_id":"<uuid>"}`. `POST /functions/v1/verify-checkin-qr` accepts `{"token":"<token>","blood_bank_id":"<uuid>"}` and consumes the token once; authenticated staff must belong to that bank.

Run function unit tests with `deno test supabase/functions/_shared/qr_test.ts`; database integration tests are in `supabase/tests/database/checkin_qr.test.sql`.
