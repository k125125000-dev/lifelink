import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';
import 'package:material_ui/material_ui.dart';
import 'test_pump.dart';

void main() {
  test('FR-GEN-001 deep-link IDs are percent-encoded', () {
    expect(LLRoutePaths.request('abc/123'), '/request/abc%2F123');
  });

  testWidgets('FR-GEN-001 default route renders branded splash', (
    tester,
  ) async {
    await tester.pumpWidget(const LifeLinkApp());
    await pumpBounded(tester);
    expect(find.text('LifeLink'), findsOneWidget);
    expect(find.text('Connecting Humanity. Saving Lives.'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('UX-001 debug catalogue is reachable only on debug builds', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() async {
      await tester.binding.setSurfaceSize(null);
    });
    await tester.pumpWidget(
      const LifeLinkApp(initialLocation: LLRoutePaths.catalogue),
    );
    await pumpBounded(tester);
    expect(find.text('LifeLink widget catalogue'), findsOneWidget);
    expect(find.text('Need blood'), findsWidgets);
  });
}
