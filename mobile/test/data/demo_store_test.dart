// TC-FR-GEN-017: local Demo settings and journey data survive reload.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'FR-GEN-017 persists preferences, requester drafts and outbox',
    () async {
      SharedPreferences.setMockInitialValues({});
      final preferences = await SharedPreferences.getInstance();
      final store = DemoStore(preferences: preferences);
      await store.load();

      store
        ..setValue('language', 'ur')
        ..setValue('theme', 'dark')
        ..setValue('largeText', true)
        ..setMapValue('requestDraft', {
          'bloodGroup': 'A+',
          'component': 'Red cells',
          'units': 2,
        })
        ..enqueue('request.submit.sample');
      await store.flush();

      final reloaded = DemoStore(preferences: preferences);
      await reloaded.load();

      expect(reloaded.stringValue('language'), 'ur');
      expect(reloaded.stringValue('theme'), 'dark');
      expect(reloaded.boolValue('largeText'), isTrue);
      expect(reloaded.mapValue('requestDraft')['units'], 2);
      expect(reloaded.listValue('outbox'), hasLength(1));
      expect(reloaded.listValue('inbox').first['title'], 'Sample donor alert');
    },
  );
}
