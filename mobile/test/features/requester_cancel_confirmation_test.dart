import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/request_cancel_confirmation_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Map<String, Object?> sampleRequest({String state = 'on_the_way'}) => {
    'idempotencyKey': 'cancel-sample-key',
    'bloodGroup': 'A+',
    'component': 'red_cells',
    'units': 2,
    'hospital': 'Sample Hospital 1',
    'state': state,
    'sample': true,
  };

  Future<DemoStore> launch(
    WidgetTester tester, {
    String state = 'success',
    Map<String, Object?>? request,
  }) async {
    final current = request ?? <String, Object?>{};
    SharedPreferences.setMockInitialValues({
      DemoStore.storageKey: jsonEncode({
        'activeRequest': current,
        'requests': request == null ? <Object?>[] : [request],
      }),
    });
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        key: ValueKey(state),
        initialLocation: '/screen/R-14?state=$state',
      ),
    );
    await pumpBounded(tester);
    return DemoStoreScope.of(
      tester.element(find.byType(RequestCancelConfirmationScreen)),
    );
  }

  testWidgets('R-14 confirmation keeps or cancels locally without notifying', (
    tester,
  ) async {
    final store = await launch(tester, request: sampleRequest());

    expect(find.byType(RequestCancelConfirmationScreen), findsOneWidget);
    expect(find.text('Sample Hospital 1'), findsOneWidget);
    await tester.tap(find.text('Review cancellation'));
    await pumpBounded(tester);
    expect(
      find.textContaining('accepted donors are notified within 60 seconds'),
      findsOneWidget,
    );
    expect(
      find.textContaining('No donor is notified and no message is sent.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Keep request'));
    await pumpBounded(tester);
    expect(store.mapValue('activeRequest')['state'], 'on_the_way');

    await tester.tap(find.text('Review cancellation'));
    await pumpBounded(tester);
    await tester.tap(find.text('Confirm cancellation'));
    await pumpBounded(tester);

    expect(
      find.textContaining('Request cancelled in this Demo'),
      findsOneWidget,
    );
    expect(store.mapValue('activeRequest')['state'], 'cancelled');
    expect(store.listValue('requests').single['state'], 'cancelled');
    expect(store.listValue('outbox'), isEmpty);
  });

  testWidgets(
    'R-14 prevents cancellation after fulfillment and has other states',
    (tester) async {
      await launch(tester, request: sampleRequest(state: 'fulfilled'));
      expect(
        find.text('Only a request that is not fulfilled can be cancelled.'),
        findsOneWidget,
      );
      expect(find.text('Review cancellation'), findsNothing);

      await launch(tester, state: 'loading');
      expect(find.byType(LLSkeleton), findsOneWidget);

      await launch(tester, state: 'empty');
      expect(find.text('No open sample request'), findsOneWidget);

      await launch(tester, state: 'error');
      expect(
        find.text('The sample request could not be updated. Nothing was sent.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Try again'));
      await pumpBounded(tester);
      expect(find.text('No open sample request'), findsOneWidget);
    },
  );
}
