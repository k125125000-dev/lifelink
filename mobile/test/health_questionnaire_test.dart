import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/donor/health_question_set.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sample question set is bilingual, config-backed, and 8–10 items', () {
    const sample = HealthQuestionSet.demoSample;
    expect(sample.questions.length, inInclusiveRange(8, 10));
    final restored = HealthQuestionSet.fromConfiguration(sample.toMap());
    expect(restored.version, sample.version);
    expect(
      restored.questions.map((item) => item.id),
      sample.questions.map((item) => item.id),
    );
    expect(
      restored.questions.every(
        (item) => item.english.isNotEmpty && item.urdu.isNotEmpty,
      ),
      isTrue,
    );
  });

  testWidgets(
    'D-03 saves each response, resumes, and a Yes does not block setup',
    (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/donor/D-03'),
      );
      await pumpBounded(tester);

      expect(
        find.text('Sample questions, medical review pending (OQ-03)'),
        findsOneWidget,
      );
      expect(find.textContaining('Question 1 of 9'), findsOneWidget);
      await tester.tap(find.text('Yes'));
      await pumpBounded(tester);
      expect(
        find.textContaining('does not block Demo registration'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Next'),
        140,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Next'));
      await pumpBounded(tester);

      var store = DemoStoreScope.of(
        tester.element(find.byType(DonorRegistrationScreen)),
      );
      await store.flush();
      expect(
        store.mapValue('profile')['healthAnswers'],
        containsPair('health_concern', true),
      );
      expect(store.mapValue('profile')['healthQuestionIndex'], 1);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/donor/D-03'),
      );
      await pumpBounded(tester);
      expect(find.textContaining('Question 2 of 9'), findsOneWidget);
      expect(find.text('No'), findsOneWidget);

      for (
        var index = 1;
        index < HealthQuestionSet.demoSample.questions.length;
        index++
      ) {
        await tester.ensureVisible(find.text('No'));
        await tester.tap(find.text('No'));
        await pumpBounded(tester);
        final advanceLabel = index == 8 ? 'Review answers' : 'Next';
        await tester.scrollUntilVisible(
          find.text(advanceLabel),
          140,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(find.text(advanceLabel));
        await pumpBounded(tester);
      }
      expect(
        find.textContaining('Final summary · 9 of 9 answered'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.text('Complete and continue'),
        160,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Complete and continue'));
      await pumpBounded(tester);
      expect(find.text('Your location, your choice'), findsOneWidget);
      store = DemoStoreScope.of(
        tester.element(find.byType(DonorRegistrationScreen)),
      );
      expect(
        store.mapValue('profile')['healthAnswersConfirmedAt'],
        isA<String>(),
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('D-03 Urdu RTL at 200 percent remains readable in dark mode', (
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
    await tester.pumpWidget(const LifeLinkApp(initialLocation: '/donor/D-03'));
    await pumpBounded(tester);
    expect(
      Directionality.of(tester.element(find.byType(DonorRegistrationScreen))),
      TextDirection.rtl,
    );
    expect(
      find.text('نمونہ سوالات، طبی جائزہ باقی ہے (OQ-03)'),
      findsOneWidget,
    );
    expect(find.text('ہاں'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final state in ['loading', 'empty', 'error', 'offline', 'success']) {
    testWidgets('D-03 renders $state state', (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/donor/D-03?state=$state'),
      );
      await pumpBounded(tester);
      expect(find.byType(DonorRegistrationScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
