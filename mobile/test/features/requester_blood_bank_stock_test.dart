import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/request_blood_bank_stock_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../test_pump.dart';

void main() {
  Future<void> launch(WidgetTester tester, {String state = 'success'}) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(
        key: ValueKey(state),
        initialLocation: '/screen/R-15?state=$state',
      ),
    );
    await pumpBounded(tester);
  }

  testWidgets('R-15 shows sample-only bank statuses and safe call affordance', (
    tester,
  ) async {
    await launch(tester);

    expect(find.byType(RequestBloodBankStockScreen), findsOneWidget);
    expect(find.text('Blood bank stock'), findsWidgets);
    expect(find.textContaining('not live bank inventory'), findsOneWidget);
    expect(find.text('Sample partner bank A'), findsOneWidget);
    expect(find.text('Sample partner bank B'), findsOneWidget);
    expect(find.text('OK · sample'), findsWidgets);
    expect(find.text('LOW · sample'), findsWidgets);
    expect(find.text('OUT · sample'), findsWidgets);
    expect(find.text('Unverified · sample'), findsOneWidget);
    expect(find.textContaining('older than 24 hours'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Call sample bank').first,
      220,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Call sample bank').first);
    await pumpBounded(tester);
    expect(
      find.textContaining('no call is placed and no real bank phone number'),
      findsOneWidget,
    );
  });

  testWidgets('R-15 provides loading, empty, error and offline states', (
    tester,
  ) async {
    await launch(tester, state: 'loading');
    expect(find.byType(LLSkeleton), findsOneWidget);

    await launch(tester, state: 'empty');
    expect(find.text('No sample banks listed'), findsOneWidget);

    await launch(tester, state: 'error');
    expect(
      find.text('Sample stock status could not be loaded.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Try again'));
    await pumpBounded(tester);
    expect(find.text('Sample partner bank A'), findsOneWidget);

    await launch(tester, state: 'offline');
    expect(find.textContaining('showing sample status only'), findsOneWidget);
    expect(find.text('Sample partner bank A'), findsOneWidget);
  });
}
