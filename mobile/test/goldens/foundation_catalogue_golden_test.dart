import 'package:flutter_test/flutter_test.dart';
import '../golden_harness.dart';

void main() {
  testWidgets('F0 catalogue EN light 1x golden harness', (tester) async {
    await LLGoldenHarness.pumpCatalogue(tester, locale: const Locale('en'), mode: ThemeMode.light);
    await expectLater(find.byType(Scrollable).first, matchesGoldenFile('goldens/f0_catalogue_en_light_1x.png'));
  }, skip: 'Golden baselines require Flutter rendering and owner visual approval; toolchain unavailable during F0 authoring.');

  testWidgets('F0 catalogue UR dark 2x golden harness', (tester) async {
    await LLGoldenHarness.pumpCatalogue(tester, locale: const Locale('ur'), mode: ThemeMode.dark, textScale: 2);
    await expectLater(find.byType(Scrollable).first, matchesGoldenFile('goldens/f0_catalogue_ur_dark_2x.png'));
  }, skip: 'Golden baselines require Flutter rendering and owner visual approval; toolchain unavailable during F0 authoring.');
}
