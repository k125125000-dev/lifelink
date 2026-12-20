/// Compile-time configuration only. Never put a service-role key in the app.
/// Values are supplied with --dart-define-from-file=env.json.
class SupabaseConfig {
  const SupabaseConfig({required this.url, required this.anonKey});

  factory SupabaseConfig.fromEnvironment() {
    const url = String.fromEnvironment('SUPABASE_URL');
    const anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
    const publishableKey = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
    return SupabaseConfig(
      url: url,
      anonKey: anonKey.isNotEmpty ? anonKey : publishableKey,
    );
  }

  final String url;
  final String anonKey;

  bool get isConfigured => url.startsWith('https://') && anonKey.isNotEmpty;
  bool get isDemo => !isConfigured;
}
