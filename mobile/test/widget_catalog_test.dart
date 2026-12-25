import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/app/app_routes.dart';
import 'package:lifelink_mobile/catalog/widget_catalog_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'test_pump.dart';

void main() {
  testWidgets('catalogue route renders shared LL widget inventory', (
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
    expect(find.byType(WidgetCatalogScreen), findsOneWidget);
    expect(find.textContaining('LLButton'), findsOneWidget);
  });
}
