import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/donor/donor_journey_screen.dart';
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

  testWidgets('FR-DON-007 acceptance journey preserves requester privacy', (
    tester,
  ) async {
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
    await tester.ensureVisible(slider);
    await tester.drag(slider, const Offset(360, 0));
    await pumpBounded(tester);
    expect(find.text('Declaration and accept'), findsOneWidget);

    for (final affirmation in [
      'I feel well today',
      'I can reach the centre before the deadline',
      'I understand final screening is done at the centre',
    ]) {
      await tester.ensureVisible(find.text(affirmation));
      await tester.tap(find.text(affirmation));
      await pumpBounded(tester);
    }
    await tester.ensureVisible(slider);
    await tester.drag(slider, const Offset(360, 0));
    await pumpBounded(tester);
    expect(find.text('Request accepted · Demo'), findsOneWidget);
    expect(find.textContaining('Sample ETA · not configured'), findsOneWidget);
    await tester.tap(find.text('Start navigation · Demo'));
    await pumpBounded(tester);
    expect(find.text('Travel to the blood bank'), findsOneWidget);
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

  for (final state in DonorPageState.values) {
    testWidgets('UX-008 D-10 renders ${state.name} state', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        LifeLinkApp(initialLocation: '/donor/D-10?state=${state.name}'),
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
          expect(find.text('Sample data · demonstration only'), findsOneWidget);
      }
    });
  }
}
