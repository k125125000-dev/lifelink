import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  testWidgets('D-09 to D-10 moves the sample marker '
      'and counts configured ETA', (tester) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeDonorRequestId': 'navigation-sample',
        'activeRequest': {
          'id': 'navigation-sample',
          'state': 'accepted',
          'etaSeconds': 60,
          'hospital': 'Sample Hospital',
          'sample': true,
        },
        'requests': [
          {
            'id': 'navigation-sample',
            'state': 'accepted',
            'etaSeconds': 60,
            'hospital': 'Sample Hospital',
            'sample': true,
          },
        ],
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-09'));
    await pumpBounded(tester);
    expect(find.textContaining('01:00'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Start navigation · Demo'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Start navigation · Demo'));
    await pumpBounded(tester);
    expect(find.byType(DonorJourneyScreen), findsOneWidget);
    expect(find.textContaining('01:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(find.textContaining('00:45'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Demo route progress 25 percent; '
        'schematic marker only, no device location.',
      ),
      findsOneWidget,
    );
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    expect(store.mapValue('activeRequest')['state'], 'on_the_way');
  });
}
