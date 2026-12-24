import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/need_blood_screen.dart';
import 'package:lifelink_mobile/features/requester/request_activity_screen.dart';
import 'package:lifelink_mobile/features/requester/request_status_timeline_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Map<String, Object?> request({String state = 'waiting'}) => {
    'idempotencyKey': 'activity-sample-request',
    'bloodGroup': 'A+',
    'component': 'red_cells',
    'units': 2,
    'unitsReceived': 1,
    'hospital': 'Sample Hospital 1',
    'requiredByMillis': DateTime.now()
        .add(const Duration(hours: 5))
        .millisecondsSinceEpoch,
    'createdAt': DateTime.now().toUtc().toIso8601String(),
    'state': state,
    'sample': true,
  };

  Future<void> launch(
    WidgetTester tester, {
    String state = 'success',
    List<Map<String, Object?>> requests = const [],
    Map<String, Object?>? activeRequest,
  }) async {
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'requests': requests,
        'activeRequest': activeRequest ?? <String, Object?>{},
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        key: ValueKey(state),
        initialLocation: '/screen/R-11?state=$state',
      ),
    );
    await pumpBounded(tester);
  }

  testWidgets('R-11 renders saved active requests and opens their timeline', (
    tester,
  ) async {
    final sample = request();
    await launch(tester, requests: [sample], activeRequest: sample);

    expect(find.byType(RequestActivityScreen), findsOneWidget);
    expect(find.text('Activity'), findsWidgets);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('2 Units · Red cells'), findsOneWidget);
    expect(find.text('Sample Hospital 1'), findsOneWidget);
    expect(find.text('Pending verification'), findsOneWidget);
    expect(find.text('1 / 2 Units'), findsOneWidget);

    await tester.tap(find.text('Closed'));
    await pumpBounded(tester);
    expect(find.text('No closed requests'), findsOneWidget);

    await tester.tap(find.text('Active'));
    await pumpBounded(tester);
    await tester.tap(find.text('2 Units · Red cells'));
    await pumpBounded(tester);
    expect(find.byType(RequestStatusTimelineScreen), findsOneWidget);
  });

  testWidgets('R-11 has loading, offline and error states', (tester) async {
    await launch(tester, state: 'loading');
    expect(find.byType(RequestActivityScreen), findsOneWidget);
    expect(find.byType(LLSkeleton), findsWidgets);

    await launch(tester, state: 'offline', requests: [request()]);
    expect(find.textContaining('offline'), findsOneWidget);
    expect(find.text('Pending verification'), findsOneWidget);

    await launch(tester, state: 'error');
    expect(find.text('We could not load your activity.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await pumpBounded(tester);
    expect(find.text('No active requests'), findsOneWidget);
  });

  testWidgets('R-11 empty active state links to request creation', (
    tester,
  ) async {
    await launch(tester);

    expect(find.text('No active requests'), findsOneWidget);
    expect(
      find.text(
        'When you need blood, create a request and follow its progress here.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Create a request'));
    await pumpBounded(tester);
    expect(find.byType(NeedBloodScreen), findsOneWidget);
  });
}
