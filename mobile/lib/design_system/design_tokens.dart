import 'package:flutter/material.dart';

/// The logo-only palette and spacing contract from the LifeLink Design Bible.
abstract final class LLColors {
  static const lifeRed = Color(0xFFC20303);
  static const redTint25 = Color(0xFFD14041);
  static const redTint50 = Color(0xFFDF7D7F);
  static const deepCrimson = Color(0xFF370101);
  static const deepShadow = Color(0xFF170100);
  static const pureWhite = Color(0xFFFCF7FC);
  static const pearlMist = Color(0xFFF4EBF2);
}

abstract final class LLSpacing {
  static const double unit = 4;
  static const double screen = 20;
  static const double cardGap = 12;
  static const double touchTarget = 48;
  static const double emergencyTarget = 64;
}

abstract final class LLRadii {
  static const double card = 24;
  static const double button = 16;
  static const double sheetTop = 32;
  static const double input = 14;
  static const double pill = 999;
}
