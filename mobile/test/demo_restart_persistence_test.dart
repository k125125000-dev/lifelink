import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/core/permissions/permission_service.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/features/general/general_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'test_pump.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets(
    'notification state and requester/report form drafts survive app restart',
    (tester) async {
      disableMotionForTest();
      final permissions = FakePermissionService()
        ..notificationState = PermissionOutcome.granted;
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        LifeLinkApp(
          initialLocation: '/screen/G-19',
          permissionService: permissions,
        ),
      );
      await pumpBounded(tester);

      var store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
      store
        ..setMapValue('requestDraft', {
          'bloodGroup': 'O-',
          'component': 'Whole blood',
          'units': 2,
          'hospital': 'Sample Hospital 3',
          'notes': 'Restart-check sample draft',
        })
        ..setMapValue('reportDraft', {
          'category': 'privacy issue',
          'description': 'Restart-check report draft',
          'submitted': false,
        })
        ..setValue('notificationsEnabled', true)
        ..setValue(
          'inbox',
          store.listValue('inbox').map((item) {
            if (item['id'] == 'sample-update-01') {
              return {...item, 'read': true};
            }
            return item;
          }).toList(),
        );
      await store.flush();

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
      await tester.pumpWidget(
        const LifeLinkApp(
          key: ValueKey('app-restart'),
          initialLocation: '/screen/G-19',
        ),
      );
      await pumpBounded(tester);

      store = DemoStoreScope.of(tester.element(find.byType(GeneralScreen)));
      expect(store.boolValue('notificationsEnabled'), isTrue);
      expect(
        store.mapValue('requestDraft')['notes'],
        'Restart-check sample draft',
      );
      expect(
        store.mapValue('reportDraft')['description'],
        'Restart-check report draft',
      );
      expect(
        store
            .listValue('inbox')
            .firstWhere((item) => item['id'] == 'sample-update-01')['read'],
        isTrue,
      );
      expect(
        tester.widget<TextField>(find.byType(TextField).first).controller?.text,
        'Restart-check report draft',
      );

      GoRouter.of(
        tester.element(find.byType(GeneralScreen)),
      ).go('/screen/G-09');
      await pumpBounded(tester);
      await tester.scrollUntilVisible(
        find.text('Alerts allowed'),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Alerts allowed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
