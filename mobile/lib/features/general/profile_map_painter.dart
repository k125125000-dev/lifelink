import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_tokens.dart';

/// FR-DON-001: decorative profile-card map, not a real location.
class ProfileMapPainter extends CustomPainter {
  const ProfileMapPainter({required this.darkMode});

  final bool darkMode;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(bounds, const Radius.circular(LLRadii.card)),
      Paint()
        ..color = darkMode ? const Color(0xFF293630) : const Color(0xFFE8F0E8),
    );
    final park = Paint()
      ..color = darkMode ? const Color(0xFF354C3B) : const Color(0xFFD1E3D0);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .07,
            size.height * .12,
            size.width * .23,
            size.height * .52,
          ),
          const Radius.circular(18),
        ),
        park,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .72,
            size.height * .28,
            size.width * .2,
            size.height * .55,
          ),
          const Radius.circular(18),
        ),
        park,
      );
    final road = Paint()
      ..color = darkMode ? const Color(0xFF68766E) : const Color(0xFFFAFCF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 13
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(-8, size.height * .74)
      ..cubicTo(
        size.width * .28,
        size.height * .48,
        size.width * .54,
        size.height * .9,
        size.width + 8,
        size.height * .25,
      );
    canvas
      ..drawPath(path, road)
      ..drawLine(
        Offset(size.width * .37, -4),
        Offset(size.width * .6, size.height + 4),
        road..strokeWidth = 6,
      );
    final point = Offset(size.width * .5, size.height * .48);
    canvas
      ..drawCircle(point, 13, Paint()..color = LLColors.lifeRed)
      ..drawCircle(point, 5, Paint()..color = LLColors.pureWhite);
    for (var i = 0; i < 3; i++) {
      final x = size.width * (.18 + i * .32);
      final y = size.height * (.26 + math.sin(i * 1.7) * .1);
      canvas.drawCircle(
        Offset(x, y),
        2,
        Paint()..color = LLColors.deepCrimson.withValues(alpha: .45),
      );
    }
  }

  @override
  bool shouldRepaint(covariant ProfileMapPainter oldDelegate) =>
      darkMode != oldDelegate.darkMode;
}
