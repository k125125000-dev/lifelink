import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../supabase/supabase_config.dart';
import 'lifelink_api.dart';

/// Selected once from public compile-time configuration. Live feature adapters
/// are injected as their backend contracts are implemented; Demo stays usable.
final appModeProvider = Provider<AppMode>(
  (ref) => SupabaseConfig.fromEnvironment().isConfigured
      ? AppMode.live
      : AppMode.demo,
);

enum AppMode { demo, live }

final lifeLinkApiProvider = Provider<LifeLinkApi>((ref) {
  return const MockLifeLinkApi();
});
