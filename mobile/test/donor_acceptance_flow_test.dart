import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/hero_widgets.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:lifelink_mobile/features/donor/health_question_set.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'requester sample alert details and acceptance update both sides',
    (tester) async {
      disableMotionForTest();
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        const LifeLinkApp(initialLocation: '/donor/D-06'),
      );
      await pumpBounded(tester);

      final store =
          DemoStoreScope.of(
              tester.element(find.byType(DonorRegistrationScreen)),
            )
            ..setValue('activeDonorRequestId', 'request-cross-01')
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
      await pumpBounded(tester);

      await tester.drag(find.byType(ListView).first, const Offset(0, -700));
      await pumpBounded(tester);
      expect(find.text('Requester-submitted sample request'), findsOneWidget);
      // Park the card above the docked navigation before tapping it.
      await tester.ensureVisible(find.text('Review sample alert'));
      await pumpBounded(tester);
      await tester.tap(find.text('Review sample alert'));
      await pumpBounded(tester);
      expect(find.byType(DonorJourneyScreen), findsOneWidget);
      // The group shows in the hero drop (painted) and in the Group tile.
      expect(
        tester.widget<LLDropHero>(find.byType(LLDropHero)).bloodGroup,
        'B+',
      );
      expect(find.text('B+'), findsOneWidget);

      await tester.drag(find.byType(ListView).first, const Offset(0, -900));
      await pumpBounded(tester);
      await tester.tap(find.text('Accept'));
      await pumpBounded(tester);
      expect(find.text('Sample component'), findsOneWidget);
      expect(find.text('Sample Hospital'), findsWidgets);

      store.setMapValue('profile', {
        'healthAnswers': {
          for (final question in HealthQuestionSet.demoSample.questions)
            question.id: false,
        },
      });
      await pumpBounded(tester);
      await tester.drag(find.byType(ListView).first, const Offset(0, -1100));
      await pumpBounded(tester);
      for (final affirmation in [
        'I have reviewed and reconfirm these answers for this request.',
        'I feel well today',
        'I can reach the centre before the deadline',
        'I understand final screening is done at the centre',
      ]) {
        await tester.ensureVisible(find.text(affirmation));
        await tester.tap(find.text(affirmation));
        await pumpBounded(tester);
      }
      final acceptSlider = find.byKey(const ValueKey('donor-accept-slider'));
      await tester.ensureVisible(acceptSlider);
      await tester.drag(acceptSlider, const Offset(360, 0));
      await pumpBounded(tester);

      expect(find.text('Accepted · Demo'), findsOneWidget);
      await store.flush();
      expect(store.mapValue('activeRequest')['state'], 'accepted');
      expect(store.listValue('requests').single['state'], 'accepted');
      expect(store.listValue('requests').single['acceptedByDemoDonor'], isTrue);
    },
  );
}
