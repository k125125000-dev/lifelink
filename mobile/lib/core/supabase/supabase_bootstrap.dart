import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

/// Optional bootstrap. F0 defaults to the OpenAPI fake until public project
/// configuration is supplied; service-role credentials are never accepted here.
abstract final class SupabaseBootstrap {
  static Future<bool> initializeIfConfigured({SupabaseConfig? config}) async {
    final value = config ?? SupabaseConfig.fromEnvironment();
    if (!value.isConfigured) return false;
    await Supabase.initialize(url: value.url, publishableKey: value.anonKey);
    return true;
  }
}
