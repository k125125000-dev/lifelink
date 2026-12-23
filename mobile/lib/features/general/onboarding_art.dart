// Canvas operations are intentionally kept as individual drawing primitives.
// ignore_for_file: cascade_invocations

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_tokens.dart';

class RouteOnboardingArt extends StatelessWidget {
  const RouteOnboardingArt({super.key});

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      const Positioned.fill(child: CustomPaint(painter: _RouteArtPainter())),
      const Positioned(
        top: 18,
        child: Icon(
          Icons.favorite_rounded,
          color: LLColors.lifeRed,
          size: 42,
          shadows: [Shadow(color: LLColors.redGlowShadow, blurRadius: 24)],
        ),
      ),
      Positioned(
        bottom: 28,
        child: Container(
          width: 230,
          height: 26,
          decoration: BoxDecoration(
            border: Border.all(
              color: LLColors.pureWhite.withValues(alpha: .44),
            ),
            borderRadius: BorderRadius.circular(100),
            boxShadow: const [
              BoxShadow(color: LLColors.redGlowShadow, blurRadius: 22),
            ],
          ),
        ),
      ),
    ],
  );
}

class _RouteArtPainter extends CustomPainter {
  const _RouteArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .61);
    final base = Rect.fromCenter(
      center: Offset(center.dx, center.dy + 34),
      width: size.width * .84,
      height: size.height * .19,
    );
    canvas.drawOval(
      base,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0x994C0303), Color(0xAA190202)],
        ).createShader(base)
        ..style = PaintingStyle.fill,
    );
    canvas.drawOval(
      base,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: .52)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
    final left = Offset(size.width * .29, size.height * .62);
    final right = Offset(size.width * .71, size.height * .62);
    final arc = Path()
      ..moveTo(left.dx, left.dy)
      ..cubicTo(
        size.width * .37,
        size.height * .08,
        size.width * .63,
        size.height * .08,
        right.dx,
        right.dy,
      );
    canvas.drawPath(
      arc,
      Paint()
        ..color = LLColors.lifeRed.withValues(alpha: .36)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 20
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 16),
    );
    canvas.drawPath(
      arc,
      Paint()
        ..shader = const LinearGradient(
          colors: [LLColors.pureWhite, LLColors.lifeRed, LLColors.lifeRed],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    _drawOrb(canvas, left, LLColors.pureWhite);
    _drawOrb(canvas, right, LLColors.lifeRed);
    for (var row = 0; row < 4; row++) {
      for (var col = 0; col < 15; col++) {
        final x = size.width * (.23 + col * .039);
        final y = size.height * (.29 + row * .035);
        canvas.drawCircle(
          Offset(x, y),
          1.1,
          Paint()..color = LLColors.pureWhite.withValues(alpha: .15),
        );
      }
    }
  }

  void _drawOrb(Canvas canvas, Offset center, Color color) {
    final rect = Rect.fromCircle(center: center, radius: 26);
    canvas.drawCircle(
      center,
      28,
      Paint()
        ..color = color.withValues(alpha: .28)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(
      center,
      24,
      Paint()
        ..shader = RadialGradient(
          colors: [color, color.withValues(alpha: .1)],
        ).createShader(rect),
    );
    canvas.drawCircle(
      center.translate(-5, -7),
      5,
      Paint()..color = LLColors.pureWhite.withValues(alpha: .72),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MapOnboardingArt extends StatelessWidget {
  const MapOnboardingArt({super.key});

  Widget _chip(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: LLColors.pureWhite.withValues(alpha: .93),
      borderRadius: BorderRadius.circular(24),
      boxShadow: const [
        BoxShadow(
          color: Color(0x24170100),
          blurRadius: 16,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: LLColors.lifeRed, size: 16),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      const Positioned.fill(child: CustomPaint(painter: _MapArtPainter())),
      Positioned(
        left: 2,
        top: 54,
        child: _chip(Icons.place_outlined, 'Nearby'),
      ),
      Positioned(
        right: 0,
        bottom: 48,
        child: _chip(Icons.verified_outlined, 'Verified'),
      ),
    ],
  );
}

class _MapArtPainter extends CustomPainter {
  const _MapArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width * .5;
    final cy = size.height * .55;
    final diamond = Path()
      ..moveTo(cx, size.height * .14)
      ..lineTo(size.width * .91, cy)
      ..lineTo(cx, size.height * .93)
      ..lineTo(size.width * .09, cy)
      ..close();
    canvas.drawShadow(diamond, const Color(0x33170100), 18, true);
    canvas.drawPath(
      diamond,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.pureWhite, LLColors.pearlMist],
        ).createShader(Offset.zero & size),
    );
    final grid = Paint()
      ..color = LLColors.deepCrimson.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 1; i < 6; i++) {
      final t = i / 6;
      final row = Path()
        ..moveTo(size.width * (.09 + .82 * t), cy)
        ..lineTo(cx, size.height * (.14 + .79 * t));
      canvas.drawPath(row, grid);
      final col = Path()
        ..moveTo(cx, size.height * (.14 + .79 * t))
        ..lineTo(size.width * (.91 - .82 * t), cy);
      canvas.drawPath(col, grid);
    }
    final blocks = [
      (size.width * .25, size.height * .47, 34.0, 44.0),
      (size.width * .42, size.height * .38, 28.0, 52.0),
      (size.width * .62, size.height * .52, 38.0, 64.0),
      (size.width * .73, size.height * .41, 25.0, 38.0),
      (size.width * .36, size.height * .67, 36.0, 42.0),
    ];
    for (final (x, y, w, h) in blocks) {
      final top = Path()
        ..moveTo(x, y)
        ..lineTo(x + w / 2, y - 12)
        ..lineTo(x + w, y)
        ..lineTo(x + w / 2, y + 12)
        ..close();
      final left = Path()
        ..moveTo(x, y)
        ..lineTo(x + w / 2, y + 12)
        ..lineTo(x + w / 2, y + h)
        ..lineTo(x, y + h - 12)
        ..close();
      final right = Path()
        ..moveTo(x + w / 2, y + 12)
        ..lineTo(x + w, y)
        ..lineTo(x + w, y + h - 12)
        ..lineTo(x + w / 2, y + h)
        ..close();
      canvas.drawPath(top, Paint()..color = const Color(0xFFFFFFFF));
      canvas.drawPath(left, Paint()..color = const Color(0xFFE9DFE8));
      canvas.drawPath(right, Paint()..color = const Color(0xFFD9CCD8));
    }
    final route = Path()
      ..moveTo(size.width * .22, size.height * .35)
      ..lineTo(size.width * .38, size.height * .52)
      ..lineTo(size.width * .56, size.height * .45)
      ..lineTo(size.width * .72, size.height * .63);
    canvas.drawPath(
      route,
      Paint()
        ..color = LLColors.lifeRed
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final point in [
      Offset(size.width * .22, size.height * .35),
      Offset(size.width * .72, size.height * .63),
    ]) {
      canvas.drawCircle(point, 11, Paint()..color = LLColors.lifeRed);
      canvas.drawCircle(point, 4, Paint()..color = LLColors.pureWhite);
    }
    canvas.drawCircle(
      Offset(size.width * .56, size.height * .45),
      17,
      Paint()..color = LLColors.pureWhite,
    );
    canvas.drawCircle(
      Offset(size.width * .56, size.height * .45),
      10,
      Paint()..color = LLColors.lifeRed,
    );
    canvas.drawCircle(
      Offset(size.width * .56, size.height * .45),
      3,
      Paint()..color = LLColors.pureWhite,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DropOnboardingArt extends StatelessWidget {
  const DropOnboardingArt({super.key});

  @override
  Widget build(BuildContext context) => const Stack(
    alignment: Alignment.center,
    children: [
      Positioned.fill(child: CustomPaint(painter: _DropArtPainter())),
      Positioned(
        child: Icon(
          Icons.favorite_rounded,
          color: LLColors.pureWhite,
          size: 34,
        ),
      ),
      Positioned(
        bottom: 16,
        child: Text(
          'Free and voluntary',
          style: TextStyle(
            color: LLColors.pureWhite,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    ],
  );
}

class _DropArtPainter extends CustomPainter {
  const _DropArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .48);
    final radius = size.width * .34;
    canvas.drawCircle(
      center,
      radius + 14,
      Paint()
        ..color = LLColors.lifeRed.withValues(alpha: .32)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawCircle(
      center,
      radius + 9,
      Paint()
        ..color = LLColors.lifeRed.withValues(alpha: .58)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    final drop = Path()
      ..moveTo(center.dx, center.dy - radius * .95)
      ..cubicTo(
        center.dx - radius * .4,
        center.dy - radius * .2,
        center.dx - radius * .78,
        center.dy + radius * .38,
        center.dx - radius * .72,
        center.dy + radius * .57,
      )
      ..cubicTo(
        center.dx - radius * .62,
        center.dy + radius * 1.22,
        center.dx + radius * .62,
        center.dy + radius * 1.22,
        center.dx + radius * .72,
        center.dy + radius * .57,
      )
      ..cubicTo(
        center.dx + radius * .78,
        center.dy + radius * .38,
        center.dx + radius * .4,
        center.dy - radius * .2,
        center.dx,
        center.dy - radius * .95,
      )
      ..close();
    canvas.drawShadow(drop, LLColors.lifeRed, 18, true);
    canvas.drawPath(
      drop,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.35, -.55),
          colors: [Color(0xFFED5656), LLColors.lifeRed, LLColors.deepCrimson],
        ).createShader(Rect.fromCircle(center: center, radius: radius * 1.2)),
    );
    canvas.drawPath(
      drop,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: .9)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final shine = Path()
      ..moveTo(center.dx - radius * .36, center.dy - radius * .1)
      ..cubicTo(
        center.dx - radius * .55,
        center.dy + radius * .2,
        center.dx - radius * .55,
        center.dy + radius * .4,
        center.dx - radius * .37,
        center.dy + radius * .58,
      );
    canvas.drawPath(
      shine,
      Paint()
        ..color = LLColors.pureWhite
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
