import 'package:flutter_test/flutter_test.dart';
import 'package:lifelink_mobile/design_system/design_tokens.dart';
import 'package:lifelink_mobile/design_system/motion_tokens.dart';

void main() {
  test('logo palette and layout tokens are the agreed source', () {
    expect(LLColors.lifeRed.toARGB32(), 0xFFC20303);
    expect(LLColors.deepCrimson.toARGB32(), 0xFF370101);
    expect(LLColors.deepShadow.toARGB32(), 0xFF170100);
    expect(LLColors.pureWhite.toARGB32(), 0xFFFCF7FC);
    expect(LLSpacing.touchTarget, 48);
    expect(LLSpacing.emergencyTarget, 64);
    expect(LLRadii.card, 24);
  });

  test('motion durations are centralized at the Design Bible values', () {
    expect(LLMotion.instant.inMilliseconds, 100);
    expect(LLMotion.fast.inMilliseconds, 160);
    expect(LLMotion.base.inMilliseconds, 240);
    expect(LLMotion.slow.inMilliseconds, 360);
    expect(LLMotion.hero.inMilliseconds, 600);
  });
}
