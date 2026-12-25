// TEMPORARY diagnostic. Deleted once the regression is understood.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('diagnostic: review sample alert tap', (tester) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-06'));
    await pumpBounded(tester);

    final store = DemoStoreScope.of(
      tester.element(find.byType(Scaffold).first),
    )..setValue('activeDonorRequestId', 'request-cross-01')
     ..setValue('requests', [
       {
         'id': 'request-cross-01',
         'state': 'waiting',
         'bloodGroup': 'B+',
         'component': 'Sample component',
         'units': '2 units',
         'hospital': 'Sample Hospital',
         'urgency': 'urgent',
         'sample': true,
       },
     ]);
    expect(store, isNotNull);
    await pumpBounded(tester);

    final list = find.byType(ListView).first;
    await tester.drag(list, const Offset(0, -700));
    await pumpBounded(tester);

    final finder = find.text('Review sample alert');
    final found = finder.evaluate().length;
    final rect = found == 0 ? Rect.zero : tester.getRect(finder);
    await tester.tap(finder, warnIfMissed: false);
    await pumpBounded(tester);
    final exception = tester.takeException();

    expect(
      'found=$found rect=$rect '
      'exception=$exception '
      'journey=${find.text('2 units').evaluate().length}',
      'diagnostic',
    );
  });
}
