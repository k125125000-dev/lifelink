import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_library_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('D-16 shows labelled sample campaigns and filters them', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-16'));
    await pumpBounded(tester);

    expect(find.text('Campaigns near you'), findsOneWidget);
    expect(find.text('Community Blood Drive'), findsOneWidget);
    expect(find.text('Campus Blood Camp'), findsOneWidget);
    expect(find.text('Selected · Demo sample'), findsOneWidget);
    expect(find.text('Demo sample'), findsNWidgets(2));
    await tester.ensureVisible(find.text('This week'));
    await tester.tap(find.text('This week'));
    await pumpBounded(tester);
    expect(find.text('Community Blood Drive'), findsOneWidget);
    expect(find.text('Campus Blood Camp'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-17 books a sample slot and shows Demo check-in QR', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-17'));
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await pumpBounded(tester);
    await tester.ensureVisible(find.byType(ChoiceChip).first);
    await tester.tap(find.byType(ChoiceChip).first);
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await pumpBounded(tester);
    await tester.ensureVisible(find.text('Book this sample slot'));
    await tester.tap(find.text('Book this sample slot'));
    await pumpBounded(tester);
    expect(find.text('Your sample slot is booked'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.textContaining('not valid for live check-in'), findsOneWidget);

    await tester.ensureVisible(find.text('Cancel sample booking'));
    await tester.tap(find.text('Cancel sample booking'));
    await pumpBounded(tester);
    expect(find.text('Cancel this sample booking?'), findsOneWidget);
    await tester.tap(find.text('Keep booking'));
    await pumpBounded(tester);
    expect(find.byType(QrImageView), findsOneWidget);
  });

  testWidgets('D-18 shows only verified award records without pressure copy', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-18'));
    await pumpBounded(tester);
    expect(find.text('First Drop'), findsOneWidget);
    expect(find.text('Lifesaver'), findsOneWidget);
    expect(find.text('Hero'), findsOneWidget);
    expect(
      find.textContaining('Locked · award criteria not configured.'),
      findsNWidgets(3),
    );
    expect(find.textContaining('streak'), findsNothing);
    expect(find.textContaining('must'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'D-18 unlocks only an explicitly verified award in Urdu at 200%',
    (tester) async {
      disableMotionForTest();
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({
          'language': 'ur',
          'theme': 'dark',
          'donorHistory': [
            {
              'verified': true,
              'earnedBadges': ['first_drop'],
            },
            {
              'verified': false,
              'earnedBadges': ['hero'],
            },
          ],
        }),
      });
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/donor/D-18'),
      );
      await pumpBounded(tester);
      expect(find.text('First Drop'), findsOneWidget);
      expect(find.text('Recorded from a verified award.'), findsNothing);
      expect(find.text('تصدیق شدہ اعزاز سے درج۔'), findsOneWidget);
      expect(
        find.text('مقفل · اعزاز کے معیار ترتیب نہیں دیے گئے۔'),
        findsNWidgets(2),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('D-17 campaign detail supports Urdu RTL at 200% text', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur', 'theme': 'dark'}),
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-17'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(DonorLibraryScreen))),
      TextDirection.rtl,
    );
    expect(find.text('ڈیمو نمونہ مہم'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-17 full sample campaign joins a local waitlist', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-16'));
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await pumpBounded(tester);
    await tester.ensureVisible(find.text('Masjid Road Health Camp'));
    await tester.tap(find.text('Masjid Road Health Camp'));
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -900));
    await pumpBounded(tester);
    await tester.ensureVisible(find.byType(ChoiceChip).first);
    await tester.tap(find.byType(ChoiceChip).first);
    await pumpBounded(tester);
    await tester.drag(find.byType(ListView).last, const Offset(0, -700));
    await pumpBounded(tester);
    await tester.ensureVisible(find.text('Join waitlist'));
    await tester.tap(find.text('Join waitlist'));
    await pumpBounded(tester);
    expect(find.textContaining('local Demo waitlist'), findsOneWidget);
  });

  testWidgets('D-16 campaign cards remain usable in Urdu RTL at 200%', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur', 'theme': 'dark'}),
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-16'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(DonorLibraryScreen))),
      TextDirection.rtl,
    );
    expect(find.text('آپ کے قریب مہمات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-20 filters sample centres and shows sample stock', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-20'));
    await pumpBounded(tester);
    expect(find.text('St. Mary\'s Blood Bank'), findsWidgets);
    expect(find.textContaining('not live centre information'), findsOneWidget);
    expect(find.text('Sample blood-group stock'), findsOneWidget);

    await tester.ensureVisible(find.text('Open now'));
    await tester.tap(find.text('Open now'));
    await pumpBounded(tester);
    expect(find.text('City Donor Center'), findsNothing);
    expect(find.text('Lakeside Blood Center'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-20 states render in Urdu RTL dark mode at 200%', (
    tester,
  ) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur', 'theme': 'dark'}),
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-20'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(DonorLibraryScreen))),
      TextDirection.rtl,
    );
    expect(find.text('قریبی مراکز'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-19 persists availability and quiet-hour preferences', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-19'));
    await pumpBounded(tester);

    await tester.ensureVisible(find.text('Available for requests'));
    await tester.tap(find.text('Available for requests'));
    await pumpBounded(tester);
    await tester.ensureVisible(find.text('Save preferences'));
    await tester.tap(find.text('Save preferences'));
    await pumpBounded(tester);
    await DemoStoreScope.of(
      tester.element(find.byType(DonorLibraryScreen)),
    ).flush();
    final saved =
        jsonDecode(
              (await SharedPreferences.getInstance()).getString(
                DemoStore.storageKey,
              )!,
            )
            as Map<String, dynamic>;
    expect(saved['availability'], isTrue);
    expect(saved['quietHours'], isTrue);
    expect(saved['dailyAlertCap'], 3);

    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-19'));
    await pumpBounded(tester);
    expect(tester.widget<Switch>(find.byType(Switch).first).value, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-19 supports Urdu RTL dark mode and 200% text', (tester) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({'language': 'ur', 'theme': 'dark'}),
    });
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-19'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(DonorLibraryScreen))),
      TextDirection.rtl,
    );
    expect(find.text('دستیابی اور خاموش اوقات'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final screenId in ['D-16', 'D-17', 'D-18', 'D-19', 'D-20']) {
    for (final state in ['loading', 'empty', 'error', 'offline', 'success']) {
      testWidgets('$screenId renders $state state', (tester) async {
        disableMotionForTest();
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LifeLinkApp(initialLocation: '/donor/$screenId?state=$state'),
        );
        await pumpBounded(tester);
        expect(find.byType(DonorLibraryScreen), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }

  for (final state in [
    'locationOff',
    'noCentres',
    'stockUnverified',
    'centreClosed',
    'mapsDown',
  ]) {
    testWidgets('D-20 renders $state sample state', (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/donor/D-20?state=$state'),
      );
      await pumpBounded(tester);
      expect(find.byType(DonorLibraryScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
