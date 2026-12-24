import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:lifelink_mobile/features/donor/health_question_set.dart';
import 'package:lifelink_mobile/features/requester/request_closure_screen.dart';
import 'package:lifelink_mobile/features/requester/request_status_timeline_screen.dart';
import 'package:lifelink_mobile/features/requester/verification_wait_screen.dart';
import 'package:lifelink_mobile/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  for (final language in ['en', 'ur']) {
    testWidgets('J1 donor accepts and completes donation: $language, 200%', (
      tester,
    ) async {
      disableMotionForTest();
      final donorRequest = <String, Object?>{
        'id': 'journey-j1-$language',
        'state': 'waiting',
        'bloodGroup': 'A+',
        'component': 'Whole blood',
        'units': 1,
        'hospital': 'Sample Hospital 1',
        'sample': true,
      };
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({
          'language': language,
          'theme': 'dark',
          'activeDonorRequestId': donorRequest['id'],
          'activeRequest': donorRequest,
          'requests': [donorRequest],
          'profile': {
            'healthAnswers': {
              for (final question in HealthQuestionSet.demoSample.questions)
                question.id: false,
            },
            'gender': 'Not set',
          },
        }),
      });
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/donor/D-07'),
      );
      await pumpBounded(tester);

      String text(String en, String ur) => language == 'ur' ? ur : en;
      Future<void> reveal(Finder target) async {
        await tester.scrollUntilVisible(
          target,
          220,
          scrollable: find.byType(Scrollable).first,
        );
        await pumpBounded(tester);
      }

      final review = text('Review request', 'درخواست دیکھیں');
      await reveal(find.text(review));
      await tester.tap(find.text(review));
      await pumpBounded(tester);

      final affirmations = [
        text(
          'I have reviewed and reconfirm these answers for this request.',
          'میں نے اس درخواست کے لیے ان جوابات کا جائزہ لے کر دوبارہ تصدیق کی '
              'ہے۔',
        ),
        text('I feel well today', 'میں آج خود کو ٹھیک محسوس کر رہا/رہی ہوں'),
        text(
          'I can reach the centre before the deadline',
          'میں آخری وقت سے پہلے مرکز پہنچ سکتا/سکتی ہوں',
        ),
        text(
          'I understand final screening is done at the centre',
          'میں سمجھتا/سمجھتی ہوں کہ حتمی اسکریننگ مرکز پر ہوگی',
        ),
      ];
      for (final affirmation in affirmations) {
        final checkbox = find.widgetWithText(CheckboxListTile, affirmation);
        await reveal(checkbox);
        await tester.tap(checkbox);
        await pumpBounded(tester);
      }
      final slider = find.byKey(const ValueKey('donor-accept-slider'));
      await reveal(slider);
      final rect = tester.getRect(slider);
      await tester.tapAt(
        Offset(
          language == 'ur' ? rect.left + 8 : rect.right - 8,
          rect.center.dy,
        ),
      );
      await pumpBounded(tester);
      expect(find.text(text('Accepted · Demo', 'قبول · ڈیمو')), findsOneWidget);

      final startNavigation = text(
        'Start navigation · Demo',
        'نیویگیشن شروع کریں · ڈیمو',
      );
      await reveal(find.text(startNavigation));
      await tester.tap(find.text(startNavigation));
      await pumpBounded(tester);
      expect(find.byType(DonorJourneyScreen), findsOneWidget);

      final arrived = text('I have arrived', 'میں پہنچ گیا/گئی ہوں');
      await reveal(find.text(arrived));
      await tester.tap(find.text(arrived));
      await pumpBounded(tester);
      final scanLabel = text('Simulate staff scan', 'اسٹاف اسکین کی نقل کریں');
      await reveal(find.text(scanLabel));
      await tester.tap(find.text(scanLabel));
      await pumpBounded(tester);
      await tester.tap(find.text(text('Donated', 'عطیہ کیا')));
      await pumpBounded(tester);

      expect(
        find.text(text('Thank you for showing up', 'آنے کا شکریہ')),
        findsOneWidget,
      );
      final store = DemoStoreScope.of(
        tester.element(find.byType(DonorJourneyScreen)),
      );
      await store.flush();
      expect(store.mapValue('activeRequest')['state'], 'fulfilled');
      expect(store.listValue('donorHistory'), hasLength(1));
      expect(tester.takeException(), isNull);
    });
  }

  for (final language in ['en', 'ur']) {
    testWidgets(
      'J2 requester create-to-closure journey: $language, 200% text',
      (tester) async {
        disableMotionForTest();
        final draft = <String, Object?>{
          'bloodGroup': 'A+',
          'component': 'red_cells',
          'urgency': 'URGENT',
          'requiredByChoice': 'twoHours',
          'requiredByMillis': DateTime.now()
              .add(const Duration(hours: 2))
              .millisecondsSinceEpoch,
          'hospital': 'Sample Hospital 1',
          'units': 2,
          'documentAttached': false,
          'attendantContact': 'Sample requester',
          'idempotencyKey': 'journey-j2-$language',
        };
        SharedPreferences.setMockInitialValues({
          DemoStore.storageKey: jsonEncode({
            'language': language,
            'theme': 'dark',
            'requestDraft': draft,
          }),
        });
        tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
        addTearDown(
          tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
        );
        await tester.binding.setSurfaceSize(const Size(390, 844));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(
          const LifeLinkApp(initialLocation: '/screen/R-05'),
        );
        await pumpBounded(tester);

        String text(String key) => AppLocalizations.of(
          tester.element(find.byType(Scaffold).first),
        ).text(key);

        Future<void> tapVisible(String label) async {
          for (var attempt = 0; attempt < 5; attempt++) {
            if (find.byType(Scrollable).evaluate().isNotEmpty) break;
            await pumpBounded(tester);
          }
          expect(find.byType(Scrollable), findsWidgets);
          final target = find.text(label);
          await tester.scrollUntilVisible(
            target,
            220,
            scrollable: find.byType(Scrollable).first,
          );
          await pumpBounded(tester);
          await tester.tap(target);
          await pumpBounded(tester);
        }

        await tapVisible(text('sendRequest'));
        expect(find.byType(VerificationWaitScreen), findsOneWidget);
        final store = DemoStoreScope.of(
          tester.element(find.byType(VerificationWaitScreen)),
        );
        expect(store.listValue('requests'), hasLength(1));
        GoRouter.of(
          tester.element(find.byType(VerificationWaitScreen)),
        ).go('/screen/R-07?state=submitted');
        await pumpBounded(tester);
        expect(find.byType(RequestStatusTimelineScreen), findsOneWidget);

        const transitions = [
          ('verified', 'statusVerified'),
          ('searching', 'statusSearching'),
          ('donors_alerted', 'statusDonorsAlerted'),
          ('accepted', 'statusAccepted'),
          ('on_the_way', 'statusOnTheWay'),
          ('arrived', 'statusArrived'),
          ('fulfilled', 'statusFulfilled'),
        ];
        for (final (state, labelKey) in transitions) {
          final updated = {...store.mapValue('activeRequest'), 'state': state};
          store
            ..setValue('activeRequest', updated)
            ..setValue('requests', [
              for (final request in store.listValue('requests'))
                if (request['idempotencyKey'] == updated['idempotencyKey'])
                  {...request, 'state': state}
                else
                  request,
            ]);
          GoRouter.of(
            tester.element(find.byType(RequestStatusTimelineScreen)),
          ).go('/screen/R-07?state=$state');
          await pumpBounded(tester);
          expect(find.text(text(labelKey)), findsWidgets);
        }
        await tapVisible(text('closeRequestFeedback'));
        expect(find.byType(RequestClosureScreen), findsOneWidget);
        await tapVisible(text('outcomeFulfilled'));
        await tapVisible(text('submitOutcome'));

        expect(find.text(text('closureSaved')), findsOneWidget);
        expect(store.mapValue('activeRequest')['state'], 'fulfilled');
        expect(store.mapValue('activeRequest')['closureSubmitted'], isTrue);
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final language in ['en', 'ur']) {
    testWidgets('J4 requester cancellation: $language, 200% text', (
      tester,
    ) async {
      disableMotionForTest();
      final request = <String, Object?>{
        'id': 'journey-j4-$language',
        'idempotencyKey': 'journey-j4-$language',
        'state': 'waiting',
        'bloodGroup': 'A+',
        'component': 'red_cells',
        'urgency': 'URGENT',
        'units': 2,
        'hospital': 'Sample Hospital 1',
        'sample': true,
      };
      SharedPreferences.setMockInitialValues({
        DemoStore.storageKey: jsonEncode({
          'language': language,
          'theme': 'dark',
          'activeRequest': request,
          'requestDraft': request,
          'requests': [request],
        }),
      });
      tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
      );
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/screen/R-06?state=waiting'),
      );
      await pumpBounded(tester);

      String text(String key) => AppLocalizations.of(
        tester.element(find.byType(Scaffold).first),
      ).text(key);
      final cancelLabel = text('cancelRequest');
      await tester.scrollUntilVisible(
        find.text(cancelLabel),
        220,
        scrollable: find.byType(Scrollable).first,
      );
      await pumpBounded(tester);
      await tester.tap(find.text(cancelLabel));
      await pumpBounded(tester);
      expect(find.text(text('cancelRequestQuestion')), findsOneWidget);
      await tester.tap(find.text(text('confirmCancelRequest')));
      await pumpBounded(tester);

      final store = DemoStoreScope.of(
        tester.element(find.byType(VerificationWaitScreen)),
      );
      expect(store.mapValue('activeRequest')['state'], 'cancelled');
      expect(store.listValue('outbox'), hasLength(1));
      expect(find.byType(VerificationWaitScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
