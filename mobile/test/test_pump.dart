import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/design_system/motion_preferences.dart';

/// Disables ambient/looping motion before a LifeLink app is first pumped.
void disableMotionForTest() {
  LLMotionPreferences.disableAnimationsForTest = true;
  addTearDown(() => LLMotionPreferences.disableAnimationsForTest = false);
}

/// Advances finite route and entrance transitions without waiting on tickers
/// that may be intentionally perpetual in production widgets.
Future<void> pumpBounded(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}
