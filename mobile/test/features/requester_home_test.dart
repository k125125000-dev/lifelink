// TC-FR-REQ-003: requester home states and first-step journey entry.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/design_system/widgets/foundation_widgets.dart';
import 'package:lifelink_mobile/features/requester/requester_home_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../test_pump.dart';

void main() {
  Future<void> pumpHome(WidgetTester tester, {String state = 'success'}) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      LifeLinkApp(initialLocation: '/screen/R-01?state=$state'),
    );
    await pumpBounded(tester);
  }

  testWidgets('FR-REQ-003 R-01 shows labelled sample data and entry points', (
    tester,
  ) async {
    await pumpHome(tester);

    expect(find.text('Demo mode · Sample data'), findsOneWidget);
    expect(find.text('I need blood'), findsWidgets);
    expect(find.text('Sample Hospital 1'), findsOneWidget);
    expect(find.text('Sample Hospital 2'), findsOneWidget);
    expect(find.text('Open help centre'), findsOneWidget);
  });

  testWidgets('FR-REQ-003 R-01 shows a sample active request', (tester) async {
    await pumpHome(tester, state: 'active');

    expect(find.text('Sample request · Emergency'), findsOneWidget);
    expect(
      find.text('Waiting for sample hospital verification'),
      findsOneWidget,
    );
    expect(find.text('View request status'), findsOneWidget);
  });

  testWidgets('FR-REQ-003 R-01 limit state disables request creation', (
    tester,
  ) async {
    await pumpHome(tester, state: 'limit');

    expect(find.text('Sample request limit reached'), findsOneWidget);
    expect(find.text('View my requests'), findsOneWidget);
    final action = find.ancestor(
      of: find.byTooltip('I need blood'),
      matching: find.byType(InkWell),
    );
    expect(tester.widget<InkWell>(action).onTap, isNull);
  });

  testWidgets(
    'FR-REQ-003 R-01 provides loading, empty, error and offline states',
    (tester) async {
      await pumpHome(tester, state: 'loading');
      expect(find.byType(LLSkeleton), findsWidgets);

      await pumpHome(tester, state: 'empty');
      expect(find.text('No active request'), findsOneWidget);

      await pumpHome(tester, state: 'error');
      expect(find.text('Try again'), findsOneWidget);

      await pumpHome(tester, state: 'offline');
      expect(find.textContaining('Offline'), findsOneWidget);
    },
  );

  testWidgets('FR-REQ-003 R-01 supports 200 percent text scale', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: const LifeLinkApp(initialLocation: '/screen/R-01'),
      ),
    );
    await pumpBounded(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Sample Hospital 1'), findsOneWidget);
  });
}
