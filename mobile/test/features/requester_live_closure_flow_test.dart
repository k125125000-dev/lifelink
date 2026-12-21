import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/requester/donor_contact_screen.dart';
import 'package:lifelink_mobile/features/requester/request_closure_screen.dart';
import 'package:lifelink_mobile/features/requester/request_live_map_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Map<String, Object?> sampleRequest({String state = 'accepted'}) => {
    'bloodGroup': 'A+',
    'component': 'red_cells',
    'urgency': 'URGENT',
    'requiredByMillis': DateTime.now()
        .add(const Duration(hours: 2))
        .millisecondsSinceEpoch,
    'hospital': 'Sample Hospital 1',
    'units': 2,
    'state': state,
    'idempotencyKey': 'sample-request-key',
    'sample': true,
  };

  Future<DemoStore> prepare(
    WidgetTester tester, {
    required String route,
    required Map<String, Object?> request,
  }) async {
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeRequest': request,
        'requestDraft': request,
        'requests': [request],
        'profile': {'name': 'Sample donor', 'bloodGroup': 'A+'},
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LifeLinkApp(initialLocation: route));
    await pumpBounded(tester);
    final screen = find.byType(RequestLiveMapScreen).evaluate().isNotEmpty
        ? find.byType(RequestLiveMapScreen)
        : find.byType(DonorContactScreen).evaluate().isNotEmpty
        ? find.byType(DonorContactScreen)
        : find.byType(RequestClosureScreen);
    return DemoStoreScope.of(tester.element(screen));
  }

  testWidgets(
    'R-08 shows sample map, stock states and consent-gated coarse dot',
    (tester) async {
      final store = await prepare(
        tester,
        route: '/screen/R-08?state=accepted',
        request: sampleRequest(),
      );

      expect(find.byType(RequestLiveMapScreen), findsOneWidget);
      expect(find.text('Schematic sample map · not to scale'), findsWidgets);
      expect(find.text('Sample stock · unverified'), findsOneWidget);
      expect(find.text('No live stock data in Demo'), findsOneWidget);
      expect(find.text('Sample alerts: 3 · simulated'), findsOneWidget);
      expect(
        find.text('Donor alerts are simulated; no real donors were contacted.'),
        findsOneWidget,
      );
      expect(find.text('Sample donor · Demo profile'), findsNothing);

      await tester.scrollUntilVisible(
        find.byType(SwitchListTile),
        260,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.byType(SwitchListTile));
      await pumpBounded(tester);
      expect(store.boolValue('demoDonorLocationConsent'), isTrue);
      expect(find.textContaining('rounded to about 100 m'), findsOneWidget);
    },
  );

  testWidgets('R-08 never shows donor marker before acceptance', (
    tester,
  ) async {
    await prepare(
      tester,
      route: '/screen/R-08?state=searching',
      request: sampleRequest(state: 'searching'),
    );

    expect(find.byType(RequestLiveMapScreen), findsOneWidget);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text('Accepted sample donors: 1'), findsNothing);
    expect(find.text('Sample donor · Demo profile'), findsNothing);
  });

  testWidgets('R-09 discloses contact only after acceptance and never calls', (
    tester,
  ) async {
    await prepare(
      tester,
      route: '/screen/R-09?state=on_the_way',
      request: sampleRequest(state: 'on_the_way'),
    );

    expect(find.byType(DonorContactScreen), findsOneWidget);
    expect(find.text('Sample donor · Demo profile'), findsOneWidget);
    expect(find.textContaining('Sample-verified blood group'), findsOneWidget);
    expect(find.text('Call sample donor'), findsOneWidget);
    expect(find.text('Message sample donor'), findsOneWidget);

    await tester.tap(find.text('Call sample donor'));
    await tester.pump();
    expect(find.textContaining('no call or message is sent'), findsWidgets);
  });

  testWidgets('R-09 hides contact details after donor cancellation', (
    tester,
  ) async {
    await prepare(
      tester,
      route: '/screen/R-09?state=on_the_way',
      request: sampleRequest(state: 'cancelled'),
    );

    expect(
      find.textContaining('Contact details are available only'),
      findsOneWidget,
    );
    expect(find.text('Sample donor · Demo profile'), findsNothing);
    expect(find.text('Call sample donor'), findsNothing);
  });

  testWidgets('R-10 stores outcome, private rating and feedback only once', (
    tester,
  ) async {
    final request = sampleRequest(state: 'fulfilled');
    final store = await prepare(
      tester,
      route: '/screen/R-10?state=fulfilled',
      request: request,
    );

    expect(find.byType(RequestClosureScreen), findsOneWidget);
    await tester.tap(find.text('Part of the request was fulfilled'));
    await tester.tap(find.byTooltip('4'));
    await tester.enterText(
      find.byType(TextField),
      'Sample feedback for this Demo.',
    );
    await tester.tap(find.text('Save outcome'));
    await pumpBounded(tester);

    expect(find.text('Outcome saved in Demo'), findsOneWidget);
    expect(store.mapValue('activeRequest')['outcome'], 'partially_fulfilled');
    expect(store.mapValue('activeRequest')['rating'], 4);
    expect(
      store.mapValue('activeRequest')['feedback'],
      'Sample feedback for this Demo.',
    );
    expect(store.mapValue('activeRequest')['closureSubmitted'], isTrue);
    expect(store.listValue('outbox'), isEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: '/screen/R-10?state=fulfilled'),
    );
    await pumpBounded(tester);
    expect(find.text('Outcome saved in Demo'), findsOneWidget);
    expect(find.text('Part of the request was fulfilled'), findsNothing);
  });
}
