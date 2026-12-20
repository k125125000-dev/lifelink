# LifeLink Android

Flutter Android app and the minimum Supabase project. Source UI, SRS and brand files remain in the owner's Drive; only app-used assets are copied here.

## Local build

Requires Flutter 3.50.3 stable, Java 17+, Android SDK API 36, and Android build tools 36.0.0.

```sh
cd mobile
flutter pub get
dart run tool/generate_tokens.dart
dart run build_runner build --delete-conflicting-outputs
flutter gen-l10n
dart format --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build apk --release --split-per-abi
flutter build apk --release
```

With no Supabase URL and anon key, the app defaults to Demo mode. The current milestone provides the foundation; Demo journeys arrive in the next milestone.

## GitHub Actions secrets

Add secrets under **Settings → Secrets and variables → Actions**. `SUPABASE_URL` and `SUPABASE_ANON_KEY` enable live configuration; omit either for Demo mode. For release signing, add `KEYSTORE_BASE64`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, and `KEY_PASSWORD`. The workflow falls back to Flutter's debug signing key when any signing secret is absent. Never commit a keystore or service-role key.

The APK workflow uploads the universal and ABI-split APKs as a workflow artifact.
