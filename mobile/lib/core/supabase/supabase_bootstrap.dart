import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

/// Optional bootstrap: configured public credentials enable Live mode; absent
/// or invalid credentials leave Demo mode available without network setup.
abstract final class SupabaseBootstrap {
  static Future<bool> initializeIfConfigured({SupabaseConfig? config}) async {
    final value = config ?? SupabaseConfig.fromEnvironment();
    if (!value.isConfigured) return false;
    await Supabase.initialize(url: value.url, publishableKey: value.anonKey);
    return true;
  }
}
