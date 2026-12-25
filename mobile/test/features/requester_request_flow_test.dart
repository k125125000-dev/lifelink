import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/hospital_map_screen.dart';
import 'package:lifelink_mobile/features/requester/need_blood_screen.dart';
import 'package:lifelink_mobile/features/requester/requisition_upload_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Future<void> prepare(WidgetTester tester, String route) async {
    SharedPreferences.setMockInitialValues({});
    disableMotionForTest();
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LifeLinkApp(initialLocation: route));
    await pumpBounded(tester);
  }

  testWidgets('R-02 exposes required blood-request inputs and Demo notices', (
    tester,
  ) async {
    await prepare(tester, '/screen/R-02');

    expect(find.byType(NeedBloodScreen), findsOneWidget);
    expect(find.text('Need blood'), findsNWidgets(2));
    expect(find.text('Demo mode · Sample data'), findsOneWidget);
    for (final label in [
      'Blood group',
      'Component',
      'Units',
      'Hospital',
      'Required by',
      'Medical disclaimer',
    ]) {
      await tester.scrollUntilVisible(
        find.text(label),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('R-02 provides field-level validation before continuing', (
    tester,
  ) async {
    await prepare(tester, '/screen/R-02');
    await tester.tap(find.text('Continue to requisition'));
    await pumpBounded(tester);

    for (final error in [
      'Select a blood group.',
      'Select a component.',
      'Select a sample hospital.',
      'Choose a time in the future and within the allowed window.',
    ]) {
      await tester.scrollUntilVisible(
        find.text(error),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pump();
      expect(find.text(error), findsOneWidget);
    }
  });

  testWidgets('R-02 dock and field errors remain usable at 200 percent', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );
    await prepare(tester, '/screen/R-02');
    await tester.tap(find.text('Continue to requisition'));
    await pumpBounded(tester);
    await tester.scrollUntilVisible(
      find.text('Select a blood group.'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await pumpBounded(tester);
    expect(find.text('Select a blood group.'), findsOneWidget);
    expect(find.text('Continue to requisition'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'R-02 persists a request draft and R-03 confirms sample hospital',
    (tester) async {
      await prepare(tester, '/screen/R-02');
      await tester.scrollUntilVisible(
        find.text('A+'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('A+'));
      await tester.scrollUntilVisible(
        find.text('Platelets'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await pumpBounded(tester);
      await tester.tap(find.text('Platelets'));
      await pumpBounded(tester);
      await tester.scrollUntilVisible(
        find.textContaining('Platelets and plasma requests'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.textContaining('Platelets and plasma requests'),
        findsOneWidget,
      );

      await tester.scrollUntilVisible(
        find.text('Choose hospital'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Choose hospital'));
      await pumpBounded(tester);
      await tester.tap(find.text('Search on sample map'));
      await pumpBounded(tester);
      expect(find.byType(HospitalMapScreen), findsOneWidget);

      await tester.tap(find.text('Sample Hospital 1'));
      await tester.tap(find.text('Confirm hospital'));
      await pumpBounded(tester);
      expect(find.byType(NeedBloodScreen), findsOneWidget);
      expect(find.text('Sample Hospital 1'), findsOneWidget);

      final store = DemoStoreScope.of(
        tester.element(find.byType(NeedBloodScreen)),
      );
      expect(store.mapValue('requestDraft')['bloodGroup'], 'A+');
      expect(store.mapValue('requestDraft')['hospital'], 'Sample Hospital 1');
    },
  );

  testWidgets('R-04 reads the saved requester draft', (tester) async {
    await prepare(tester, '/screen/R-02');
    final store = DemoStoreScope.of(
      tester.element(find.byType(NeedBloodScreen)),
    );
    await (store..setMapValue('requestDraft', {
          'bloodGroup': 'B+',
          'component': 'whole_blood',
          'units': 2,
          'hospital': 'Sample Hospital 2',
          'documentAttached': false,
        }))
        .flush();
    GoRouter.of(
      tester.element(find.byType(NeedBloodScreen)),
    ).go('/screen/R-04');
    await pumpBounded(tester);

    expect(find.byType(RequisitionUploadScreen), findsOneWidget);
    expect(
      find.textContaining('\u2066B+\u2069 · Whole blood · 2 Units'),
      findsOneWidget,
    );
    expect(find.text('Sample Hospital 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'R-04 clearly labels local sample attachment and privacy boundary',
    (tester) async {
      await prepare(tester, '/screen/R-04');

      expect(find.byType(RequisitionUploadScreen), findsOneWidget);
      expect(find.byType(LLBanner), findsOneWidget);
      expect(
        find.textContaining('Only the verifying blood-bank staff'),
        findsOneWidget,
      );
      expect(
        find.text('Demo mode: no real document is uploaded or shared.'),
        findsOneWidget,
      );

      final attachSample = find.text('Attach labelled sample document');
      await tester.drag(find.byType(ListView).first, const Offset(0, -500));
      await pumpBounded(tester);
      await tester.ensureVisible(attachSample);
      await pumpBounded(tester);
      await tester.tap(attachSample);
      await pumpBounded(tester);
      expect(find.text('Sample document attached'), findsWidgets);
      final store = DemoStoreScope.of(
        tester.element(find.byType(RequisitionUploadScreen)),
      );
      expect(store.mapValue('requestDraft')['documentAttached'], isTrue);
    },
  );
}
