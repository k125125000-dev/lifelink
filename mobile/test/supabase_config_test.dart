import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/core/supabase/supabase_config.dart';

void main() {
  group('SupabaseConfig', () {
    test('requires a valid HTTPS URL and a public client key', () {
      const valid = SupabaseConfig(
        url: 'https://sample.supabase.co',
        anonKey: 'public',
      );
      const invalid = SupabaseConfig(
        url: 'http://sample.supabase.co',
        anonKey: 'public',
      );
      expect(valid.isConfigured, isTrue);
      expect(invalid.isConfigured, isFalse);
    });

    test('missing settings select Demo mode', () {
      expect(const SupabaseConfig(url: '', anonKey: '').isDemo, isTrue);
    });
  });
}
