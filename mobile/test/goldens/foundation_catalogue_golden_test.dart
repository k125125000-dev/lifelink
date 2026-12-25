import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import '../golden_harness.dart';

void main() {
  testWidgets('F0 catalogue EN light 1x golden harness', (tester) async {
    await LLGoldenHarness.pumpCatalogue(
      tester,
      locale: const Locale('en'),
      mode: ThemeMode.light,
    );
    await expectLater(
      find.byType(Scrollable).first,
      matchesGoldenFile('goldens/f0_catalogue_en_light_1x.png'),
    );
  });

  testWidgets('F0 catalogue UR dark 2x golden harness', (tester) async {
    await LLGoldenHarness.pumpCatalogue(
      tester,
      locale: const Locale('ur'),
      mode: ThemeMode.dark,
      textScale: 2,
    );
    await expectLater(
      find.byType(Scrollable).first,
      matchesGoldenFile('goldens/f0_catalogue_ur_dark_2x.png'),
    );
  });
}
