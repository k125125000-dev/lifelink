import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/app.dart';
import 'package:lifelink_mobile/catalog/widget_catalog_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('catalogue route renders shared LL widget inventory', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LifeLinkApp());
    await tester.pumpAndSettle();
    expect(find.byType(WidgetCatalogScreen), findsOneWidget);
    expect(find.textContaining('LLButton'), findsOneWidget);
  });
}
