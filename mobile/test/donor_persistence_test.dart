import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/donor/donor_registration_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<void> pumpDonor(WidgetTester tester, String id) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LifeLinkApp(initialLocation: '/donor/$id'));
    await pumpBounded(tester);
  }

  testWidgets('D-01 and D-02 save sample profile edits locally', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpDonor(tester, 'D-01');
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Demo Donor');
    await tester.enterText(fields.at(1), '04/1992');
    await tester.enterText(fields.at(2), 'Woman');
    await tester.enterText(fields.at(3), '65');
    await tester.enterText(fields.at(4), 'Sample area');
    await tester.drag(find.byType(ListView).first, const Offset(0, -900));
    await pumpBounded(tester);
    await tester.tap(find.text('Continue'));
    await pumpBounded(tester);

    await tester.tap(find.text('O+'));
    await pumpBounded(tester);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await store.flush();
    final profile = store.mapValue('profile');
    expect(profile['name'], 'Demo Donor');
    expect(profile['birthMonth'], '04');
    expect(profile['birthYear'], '1992');
    expect(profile['gender'], 'Woman');
    expect(profile['bloodGroup'], 'O+');
  });

  testWidgets('D-06 persists availability on this device', (tester) async {
    disableMotionForTest();
    await pumpDonor(tester, 'D-06');
    await tester.tap(find.text('Available for requests'));
    await pumpBounded(tester);
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await store.flush();
    expect(store.boolValue('availability'), isTrue);
  });

  testWidgets('D-06 shows sample alert, campaign and submitted request', (
    tester,
  ) async {
    disableMotionForTest();
    await pumpDonor(tester, 'D-06');
    final store = DemoStoreScope.of(
      tester.element(find.byType(DonorRegistrationScreen)),
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -700));
    await pumpBounded(tester);
    expect(find.text('Sample donor alert'), findsOneWidget);
    expect(find.text('Sample donor campaign'), findsOneWidget);

    store.setValue('requests', [
      {
        'id': 'sample-request-from-requester',
        'state': 'waiting',
        'bloodGroup': 'B+',
        'units': '2 units',
        'hospital': 'Sample Hospital',
        'sample': true,
      },
    ]);
    await pumpBounded(tester);
    expect(find.text('Requester-submitted sample request'), findsOneWidget);
    expect(
      find.textContaining('Sample request · B+ · 2 units · Sample Hospital'),
      findsOneWidget,
    );
    await tester.tap(find.text('Review sample alert'));
    await pumpBounded(tester);
    expect(find.byType(DonorRegistrationScreen), findsNothing);
    expect(
      store.stringValue('activeDonorRequestId'),
      'sample-request-from-requester',
    );
  });
}
