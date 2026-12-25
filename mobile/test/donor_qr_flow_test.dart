import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_qr_token.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  testWidgets('D-11 scans cached QR once and offers neutral outcomes', (
    tester,
  ) async {
    disableMotionForTest();
    final request = {
      'id': 'qr-request-1',
      'state': 'on_the_way',
      'bloodGroup': 'A+',
      'units': 1,
      'hospital': 'Sample Hospital',
      'sample': true,
    };
    final token = DemoQrToken.issue(requestId: 'qr-request-1');
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeDonorRequestId': 'qr-request-1',
        'activeRequest': request,
        'requests': [request],
        'demoQr': token.toMap(),
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: '/donor/D-11?state=offline'),
    );
    await pumpBounded(tester);

    expect(find.text('Demo QR, simulate staff scan'), findsOneWidget);
    expect(find.textContaining('Offline'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Simulate staff scan'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Simulate staff scan'));
    await pumpBounded(tester);
    expect(find.text('Donated'), findsOneWidget);
    expect(find.text('Deferred'), findsOneWidget);

    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    await store.flush();
    expect(store.mapValue('demoQr')['used'], isTrue);
    expect(store.mapValue('activeRequest')['state'], 'arrived');
    expect(store.listValue('requests').single['state'], 'arrived');
  });

  testWidgets('D-11 expired cached QR can be refreshed offline', (
    tester,
  ) async {
    disableMotionForTest();
    final expiredToken = DemoQrToken.issue(
      requestId: 'expired-request',
      now: DateTime.now().toUtc().subtract(const Duration(minutes: 11)),
    );
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeDonorRequestId': 'expired-request',
        'demoQr': expiredToken.toMap(),
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: '/donor/D-11?state=offline'),
    );
    await pumpBounded(tester);
    expect(find.textContaining('Demo QR expired'), findsOneWidget);
    expect(find.byType(QrImageView), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Refresh Demo QR'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('Refresh Demo QR'));
    await pumpBounded(tester);
    expect(find.byType(QrImageView), findsOneWidget);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorJourneyScreen)),
    );
    final refreshed = DemoQrToken.fromMap(store.mapValue('demoQr'));
    expect(refreshed?.verify(), isTrue);
  });
}
