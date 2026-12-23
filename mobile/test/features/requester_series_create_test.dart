import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/data/demo_store.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/request_series_create_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../test_pump.dart';

void main() {
  Future<DemoStore> launch(
    WidgetTester tester, {
    String state = 'success',
  }) async {
    SharedPreferences.setMockInitialValues({});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        key: ValueKey(state),
        initialLocation: '/screen/R-12?state=$state',
      ),
    );
    await pumpBounded(tester);
    return DemoStoreScope.of(
      tester.element(find.byType(RequestSeriesCreateScreen)),
    );
  }

  testWidgets('R-12 validates series limits and saves a local sample series', (
    tester,
  ) async {
    final store = await launch(tester, state: 'offline');
    expect(find.byType(RequestSeriesCreateScreen), findsOneWidget);
    expect(find.textContaining('Offline'), findsOneWidget);

    final fields = find.byType(TextField);
    await tester.enterText(fields.last, '53');
    await tester.scrollUntilVisible(
      find.text('Save sample series'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save sample series'));
    await pumpBounded(tester);
    expect(find.text('Choose between 1 and 52 occurrences.'), findsOneWidget);

    await tester.enterText(fields.last, '6');
    await tester.scrollUntilVisible(
      find.byType(SwitchListTile),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byType(SwitchListTile));
    await tester.scrollUntilVisible(
      find.textContaining('Choose a future date'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.textContaining('Choose a future date'));
    await pumpBounded(tester);
    await tester.tap(find.text('OK'));
    await pumpBounded(tester);
    await tester.scrollUntilVisible(
      find.text('Save sample series'),
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Save sample series'));
    await pumpBounded(tester);

    final series = store.mapValue('activeSeries');
    expect(
      find.text('Sample series saved locally; approval is pending.'),
      findsOneWidget,
    );
    expect(series['approvalStatus'], 'pending');
    expect(series['supportingDocumentAttached'], isTrue);
    expect(series['occurrences'], hasLength(6));
    expect(store.listValue('series'), hasLength(1));
  });

  testWidgets('R-12 provides loading and recoverable error states', (
    tester,
  ) async {
    await launch(tester, state: 'loading');
    expect(find.byType(LLSkeleton), findsOneWidget);

    await launch(tester, state: 'error');
    expect(
      find.text('The sample series could not be prepared. Nothing was sent.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await pumpBounded(tester);
    expect(find.text('Create a series'), findsWidgets);
  });
}
