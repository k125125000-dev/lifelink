import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/donor/health_question_set.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('FR-DON-001 registration links keep setup screen IDs explicit', () {
    expect(LLRoutePaths.donorJourney('D-01'), '/donor/D-01');
    expect(LLRoutePaths.donorJourney('D-06'), '/donor/D-06');
  });

  test('FR-DON-010 journey links keep screen IDs explicit', () {
    expect(LLRoutePaths.donorJourney('D-10'), '/donor/D-10');
    expect(LLRoutePaths.donorJourney('D-14'), '/donor/D-14');
    expect(LLRoutePaths.donorJourney('D-15'), '/donor/D-15');
    expect(LLRoutePaths.donorJourney('D-20'), '/donor/D-20');
  });

  for (final state in ['closed', 'taken']) {
    testWidgets('D-07 $state alert is terminal in Urdu at 200% text', (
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
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/donor/D-07?state=$state'),
      );
      await pumpBounded(tester);

      expect(find.text('درخواست دیکھیں'), findsNothing);
      expect(find.text('عطیہ دہندہ کے صفحے پر واپس'), findsOneWidget);
      expect(tester.takeException(), isNull);
      final homeAction = find.text('عطیہ دہندہ کے صفحے پر واپس');
      await tester.ensureVisible(homeAction);
      await pumpBounded(tester);
      await tester.tap(homeAction);
      await pumpBounded(tester);
      expect(
        tester
            .widget<DonorRegistrationScreen>(
              find.byType(DonorRegistrationScreen),
            )
            .screenId,
        'D-06',
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
    'accepted donor can cancel the sample visit and receives a neutral state',
    (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/donor/D-09'),
      );
      await pumpBounded(tester);

      final cancelAction = find.text('Cancel visit');
      await tester.ensureVisible(cancelAction);
      await pumpBounded(tester);
      await tester.tap(cancelAction);
      await pumpBounded(tester);
      expect(find.text('Cancel this visit?'), findsOneWidget);
      expect(
        find.textContaining('No contact details are shared.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel visit').last);
      await pumpBounded(tester);
      expect(find.text('This demo visit is cancelled'), findsOneWidget);
      expect(find.text('Cancel visit'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('FR-DON-007 acceptance journey preserves requester privacy', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'profile': {
          'healthAnswers': {
            for (final question in HealthQuestionSet.demoSample.questions)
              question.id: false,
          },
        },
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-07'));
    await pumpBounded(tester);

    await tester.ensureVisible(find.text('Review request'));
    await pumpBounded(tester);
    await tester.tap(find.text('Review request'));
    await pumpBounded(tester);
    expect(
      find.textContaining('No patient name or requester phone'),
      findsOneWidget,
    );
    expect(find.text('Declaration and accept'), findsOneWidget);
    expect(find.text('Slide to accept · Demo'), findsOneWidget);

    final slider = find.byKey(const ValueKey('donor-accept-slider'));
    expect(find.byType(CheckboxListTile), findsNWidgets(4));

    await tester.drag(find.byType(ListView).first, const Offset(0, -1000));
    await pumpBounded(tester);
    for (final affirmation in [
      'I feel well today',
      'I can reach the centre before the deadline',
      'I understand final screening is done at the centre',
      'I have reviewed and reconfirm these answers for this request.',
    ]) {
      final checkbox = find.widgetWithText(CheckboxListTile, affirmation);
      await tester.ensureVisible(checkbox);
      await pumpBounded(tester);
      await tester.tap(checkbox);
      await pumpBounded(tester);
    }
    await tester.ensureVisible(slider);
    await pumpBounded(tester);
    await tester.drag(slider, const Offset(300, 0));
    await pumpBounded(tester);
    expect(find.text('Accepted · Demo'), findsOneWidget);
    expect(find.textContaining('Sample ETA · not configured'), findsOneWidget);
    await tester.tap(find.text('Start navigation · Demo'));
    await pumpBounded(tester);
    expect(find.text('Travel to the blood bank'), findsOneWidget);
  });

  testWidgets('D-10 marker and ETA progress advance together', (tester) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeDonorRequestId': 'eta-test',
        'requests': [
          {'id': 'eta-test', 'state': 'accepted', 'etaSeconds': 60},
        ],
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-10'));
    await pumpBounded(tester);
    expect(find.textContaining('Sample ETA · 01:00'), findsOneWidget);

    await tester.pump(const Duration(seconds: 15));
    await tester.pump();
    expect(find.textContaining('Sample ETA · 00:45'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Demo route progress 25 percent')),
      findsOneWidget,
    );
  });

  testWidgets('D-09 route map and destination adapt to Urdu at 200% text', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-09'));
    await pumpBounded(tester);

    expect(find.text('منزل'), findsOneWidget);
    expect(find.textContaining('ڈیمو'), findsWidgets);
    expect(find.text('نیویگیشن شروع کریں · ڈیمو'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-14 eligibility remains a sample in Urdu at 200% text', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-14'));
    await pumpBounded(tester);
    expect(find.text('اہلیت اور وقفہ'), findsOneWidget);
    expect(find.textContaining('طبی فیصلہ نہیں'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-13 deferral stores optional reminder preference locally', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-13'));
    await pumpBounded(tester);
    expect(find.text('آج عطیہ ممکن نہیں'), findsNWidgets(2));
    final reminderSwitch = find.byType(Switch);
    await tester.drag(find.byType(ListView).last, const Offset(0, -1100));
    await tester.pumpAndSettle();
    await tester.ensureVisible(reminderSwitch);
    await tester.tap(reminderSwitch);
    await tester.pump();
    expect(
      DemoStoreScope.of(
        tester.element(find.byType(DonorJourneyScreen)),
      ).boolValue('notifyReeligible'),
      isTrue,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-12 thank-you avoids inventing a donation record', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-12'));
    await pumpBounded(tester);
    expect(find.text('آنے کا شکریہ'), findsOneWidget);
    expect(find.textContaining('عطیہ ریکارڈ نہیں بنایا گیا'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('D-11 arrival QR remains readable in Urdu at 200% text', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.text('چیک اِن کوڈ'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('FR-DON-010 arrival screen displays a signed Demo QR', (
    tester,
  ) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-11'));
    await pumpBounded(tester);

    expect(find.text('Demo QR, simulate staff scan'), findsOneWidget);
    expect(find.byType(QrImageView), findsOneWidget);
    expect(find.textContaining('Demo key only'), findsOneWidget);
  });

  testWidgets('FR-DON-010 arrival action advances to D-11', (tester) async {
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-10'));
    await pumpBounded(tester);

    await tester.scrollUntilVisible(
      find.text('I have arrived'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    await tester.tap(find.text('I have arrived'));
    await pumpBounded(tester);
    expect(find.text('Demo QR, simulate staff scan'), findsOneWidget);
  });

  testWidgets('UX-008 donor deferral does not expose a medical reason', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-13'));
    await pumpBounded(tester);

    expect(find.text('Not able to donate today'), findsWidgets);
    expect(find.textContaining('No reason is needed'), findsOneWidget);
    expect(find.textContaining('illness'), findsNothing);
  });

  for (final screenId in ['D-09', 'D-10', 'D-11', 'D-12', 'D-13', 'D-14']) {
    for (final state in DonorPageState.values) {
      testWidgets('$screenId renders ${state.name} state', (tester) async {
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          LifeLinkApp(initialLocation: '/donor/$screenId?state=${state.name}'),
        );
        await pumpBounded(tester);
        expect(find.byType(DonorJourneyScreen), findsOneWidget);
        switch (state) {
          case DonorPageState.loading:
            expect(find.byType(LLSkeleton), findsWidgets);
          case DonorPageState.empty:
            expect(find.text('No active visit'), findsOneWidget);
          case DonorPageState.error:
            expect(find.text('Try again'), findsOneWidget);
          case DonorPageState.offline:
            expect(find.textContaining('Offline.'), findsOneWidget);
          case DonorPageState.success:
            if (screenId == 'D-09' || screenId == 'D-11') {
              expect(find.textContaining('Demo'), findsWidgets);
            } else {
              expect(
                find.text('Sample data · demonstration only'),
                findsOneWidget,
              );
            }
        }
      });
    }
  }
}
