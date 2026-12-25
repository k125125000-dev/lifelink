import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('G-22 detects offline and displays persisted queued actions', (
    tester,
  ) async {
    disableMotionForTest();
    final originalProbe = DemoStore.connectivityProbe;
    DemoStore.connectivityProbe = () async => false;
    addTearDown(() => DemoStore.connectivityProbe = originalProbe);
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'outbox': [
          {
            'id': 'demo-outbox-1',
            'action': 'request.create',
            'state': 'queued',
            'payload': {'sample': true},
          },
        ],
      }),
    });

    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/screen/G-22'));
    await pumpBounded(tester);
    await pumpBounded(tester);

    expect(find.byType(GeneralScreen), findsOneWidget);
    expect(find.text('You are offline'), findsOneWidget);
    expect(find.textContaining('Queued actions · 1'), findsOneWidget);
    expect(find.text('request.create'), findsOneWidget);
    expect(find.textContaining('awaiting a live backend'), findsOneWidget);
  });
}
