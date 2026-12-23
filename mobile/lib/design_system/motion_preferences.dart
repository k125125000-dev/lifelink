import 'package:flutter/widgets.dart';

/// Runtime reduced-motion policy shared by motion-bearing widgets.
abstract final class LLMotionPreferences {
  /// Test-only override, reset to false in each test's tearDown.
  static bool disableAnimationsForTest = false;

  static bool shouldDisableAnimations(BuildContext context) {
    if (disableAnimationsForTest) return true;
    return MediaQuery.maybeOf(context)?.disableAnimations ?? false;
  }
}
