import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('G-20 empty state does not imply a report status', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-20'));
    await pumpBounded(tester);

    expect(find.text('No reports yet'), findsOneWidget);
    expect(find.textContaining('RESOLVED'), findsNothing);
    expect(find.textContaining('Saved locally'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('G-19 report saves locally and appears in G-20', (tester) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-19'));
    await pumpBounded(tester);

    await tester.enterText(
      find.byType(TextField).first,
      'Sample issue details',
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Submit report · Demo'));
    await pumpBounded(tester);

    final store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
    await store.flush();
    expect(store.listValue('reports'), hasLength(1));
    expect(
      store.mapValue('reportDraft')['description'],
      'Sample issue details',
    );

    await tester.tap(find.text('View my reports'));
    await pumpBounded(tester);
    expect(find.textContaining('Sample report · bug'), findsOneWidget);
    expect(find.textContaining('Saved locally in Demo'), findsOneWidget);
    expect(find.text('RESOLVED'), findsNothing);
  });
}
