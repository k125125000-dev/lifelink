import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/request_review_screen.dart';
import 'package:lifelink_mobile/features/requester/request_status_timeline_screen.dart';
import 'package:lifelink_mobile/features/requester/verification_wait_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Map<String, Object?> sampleDraft({String urgency = 'URGENT'}) => {
    'bloodGroup': 'A+',
    'component': 'red_cells',
    'urgency': urgency,
    'requiredByChoice': 'twoHours',
    'requiredByMillis': DateTime.now()
        .add(const Duration(hours: 2))
        .millisecondsSinceEpoch,
    'hospital': 'Sample Hospital 1',
    'units': 2,
    'documentAttached': false,
    'attendantContact': 'Sample requester',
    'idempotencyKey': 'test-request-key',
  };

  Future<DemoStore> prepare(
    WidgetTester tester, {
    required String route,
    required Map<String, Object?> draft,
    Map<String, Object?>? request,
  }) async {
    disableMotionForTest();
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'requestDraft': draft,
        if (request != null) ...{
          'activeRequest': request,
          'requests': [request],
        },
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(LifeLinkApp(initialLocation: route));
    await pumpBounded(tester);
    final screen = find.byType(RequestReviewScreen).evaluate().isNotEmpty
        ? find.byType(RequestReviewScreen)
        : find.byType(VerificationWaitScreen).evaluate().isNotEmpty
        ? find.byType(VerificationWaitScreen)
        : find.byType(RequestStatusTimelineScreen);
    return DemoStoreScope.of(tester.element(screen));
  }

  testWidgets('R-05 sends locally and opens R-06 with the saved request', (
    tester,
  ) async {
    final draft = sampleDraft();
    final store = await prepare(tester, route: '/screen/R-05', draft: draft);

    expect(find.byType(RequestReviewScreen), findsOneWidget);
    expect(find.textContaining('A+'), findsOneWidget);
    expect(find.text('Sample Hospital 1'), findsOneWidget);
    expect(find.text('Document pending'), findsWidgets);
    await tester.tap(find.text('Send request'));
    await pumpBounded(tester);

    expect(find.byType(VerificationWaitScreen), findsOneWidget);
    expect(
      find.text('The sample blood bank is reviewing your request.'),
      findsWidgets,
    );
    expect(
      store.mapValue('activeRequest')['idempotencyKey'],
      'test-request-key',
    );
    expect(store.listValue('requests'), hasLength(1));
  });

  testWidgets('R-05 queues an offline request once in the local outbox', (
    tester,
  ) async {
    final store = await prepare(
      tester,
      route: '/screen/R-05?state=offline',
      draft: sampleDraft(),
    );
    await tester.tap(find.text('Send request'));
    await pumpBounded(tester);

    expect(find.byType(VerificationWaitScreen), findsOneWidget);
    expect(find.textContaining('Saved locally'), findsWidgets);
    expect(store.listValue('outbox'), hasLength(1));
    expect(store.listValue('requests'), hasLength(1));
  });

  testWidgets('R-06 shows sample verification states and no real contact', (
    tester,
  ) async {
    await prepare(
      tester,
      route: '/screen/R-06?state=more%20info',
      draft: sampleDraft(),
      request: {...sampleDraft(), 'state': 'waiting'},
    );
    expect(find.byType(VerificationWaitScreen), findsOneWidget);
    expect(find.textContaining('Sample note:'), findsWidgets);
    expect(find.textContaining('individual donor positions'), findsWidgets);

    await tester.drag(find.byType(ListView).first, const Offset(0, -460));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('Contact sample blood bank'));
    await tester.pump();
    expect(find.textContaining('no call is placed'), findsOneWidget);
  });

  testWidgets('R-06 confirms cancellation and persists it locally', (
    tester,
  ) async {
    final request = {...sampleDraft(), 'state': 'waiting'};
    final store = await prepare(
      tester,
      route: '/screen/R-06?state=waiting',
      draft: request,
      request: request,
    );
    await tester.drag(find.byType(ListView).first, const Offset(0, -500));
    await tester.pump(const Duration(milliseconds: 700));
    await tester.tap(find.text('Cancel request'));
    await tester.pump();
    await tester.tap(find.text('Yes, cancel'));
    await pumpBounded(tester);

    expect(find.text('This sample request is cancelled.'), findsWidgets);
    expect(store.mapValue('activeRequest')['state'], 'cancelled');
  });

  testWidgets('R-07 advances the SRS status timeline with sample updates', (
    tester,
  ) async {
    final request = {...sampleDraft(), 'state': 'submitted'};
    final store = await prepare(
      tester,
      route: '/screen/R-07?state=submitted',
      draft: request,
      request: request,
    );
    expect(find.byType(RequestStatusTimelineScreen), findsOneWidget);
    expect(find.text('Submitted'), findsWidgets);
    await tester.drag(find.byType(ListView).first, const Offset(0, -1200));
    await tester.pump(const Duration(milliseconds: 700));
    expect(
      find.text('Individual donor locations are not shown.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Simulate next sample update'));
    await pumpBounded(tester);

    expect(store.mapValue('activeRequest')['state'], 'verified');
    expect(find.text('Verified by sample staff'), findsWidgets);
  });

  testWidgets('R-05 emergency requires a press-and-hold affordance', (
    tester,
  ) async {
    await prepare(
      tester,
      route: '/screen/R-05',
      draft: sampleDraft(urgency: 'EMERGENCY'),
    );
    expect(find.text('Hold to send request'), findsOneWidget);
    expect(find.byType(LLBanner), findsOneWidget);
  });
}
