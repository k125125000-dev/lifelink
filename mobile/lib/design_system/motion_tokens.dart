import 'package:flutter/animation.dart';

/// All F0 motion durations and curves are centralized here; do not hard-code
/// animation durations in screens or shared widgets.
abstract final class LLMotion {
  static const instant = Duration(milliseconds: 100);
  static const fast = Duration(milliseconds: 160);
  static const base = Duration(milliseconds: 240);
  static const slow = Duration(milliseconds: 360);
  static const hero = Duration(milliseconds: 600);

  static const standard = Cubic(0.2, 0, 0, 1);
  static const decelerate = Cubic(0, 0, 0, 1);
  static const accelerate = Cubic(0.3, 0, 1, 1);
  static const spring = Curves.easeOutBack;
}
