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
