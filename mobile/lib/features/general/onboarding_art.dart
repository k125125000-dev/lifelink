// Canvas operations are intentionally kept as individual drawing primitives.
// ignore_for_file: cascade_invocations

import 'package:material_ui/material_ui.dart';

import '../../design_system/design_tokens.dart';
import '../../design_system/icons/ll_vector_icon.dart';

/// The wordmark glyph from the design: a filled drop with a pulse line cut
/// through it (white drop, red pulse on dark scenes; the reverse on light).
class LifeLinkLogoMark extends StatelessWidget {
  const LifeLinkLogoMark({
    required this.fill,
    required this.pulse,
    this.size = 26,
    super.key,
  });

  final Color fill;
  final Color pulse;
  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _LogoMarkPainter(fill, pulse)),
    ),
  );
}

class _LogoMarkPainter extends CustomPainter {
  const _LogoMarkPainter(this.fill, this.pulse);

  final Color fill;
  final Color pulse;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    canvas
      ..save()
      ..scale(scale);
    final drop = Path()
      ..moveTo(50, 5)
      ..cubicTo(50, 5, 17, 45, 17, 67)
      ..cubicTo(17, 85, 31, 100, 50, 100)
      ..cubicTo(69, 100, 83, 85, 83, 67)
      ..cubicTo(83, 45, 50, 5, 50, 5)
      ..close();
    canvas.drawPath(drop, Paint()..color = fill);
    final pulseLine = Path()
      ..moveTo(27, 64)
      ..lineTo(39, 64)
      ..lineTo(45, 50)
      ..lineTo(55, 76)
      ..lineTo(62, 60)
      ..lineTo(65, 64)
      ..lineTo(73, 64);
    canvas.drawPath(
      pulseLine,
      Paint()
        ..color = pulse
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LogoMarkPainter old) =>
      old.fill != fill || old.pulse != pulse;
}

/// The design's heartbeat progress line: a 120x26 track whose filled share
/// grows with the current slide (33 / 66 / 100 in the prototype).
class EcgProgress extends StatelessWidget {
  const EcgProgress({
    required this.fraction,
    required this.fillColor,
    required this.trackColor,
    super.key,
  });

  final double fraction;
  final Color fillColor;
  final Color trackColor;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 120,
    height: 26,
    child: CustomPaint(
      painter: _EcgProgressPainter(fraction, fillColor, trackColor),
    ),
  );
}

class _EcgProgressPainter extends CustomPainter {
  const _EcgProgressPainter(this.fraction, this.fillColor, this.trackColor);

  final double fraction;
  final Color fillColor;
  final Color trackColor;

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 120;
    final scaleY = size.height / 26;
    final path = Path()
      ..moveTo(2 * scaleX, 13 * scaleY)
      ..lineTo(38 * scaleX, 13 * scaleY)
      ..lineTo(43 * scaleX, 5 * scaleY)
      ..lineTo(50 * scaleX, 21 * scaleY)
      ..lineTo(55 * scaleX, 13 * scaleY)
      ..lineTo(118 * scaleX, 13 * scaleY);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * scaleX
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, stroke..color = trackColor);
    final clamped = fraction.clamp(0.0, 1.0);
    for (final metric in path.computeMetrics()) {
      canvas.drawPath(
        metric.extractPath(0, metric.length * clamped),
        stroke..color = fillColor,
      );
    }
  }

  @override
  bool shouldRepaint(_EcgProgressPainter old) =>
      old.fraction != fraction ||
      old.fillColor != fillColor ||
      old.trackColor != trackColor;
}

class RouteOnboardingArt extends StatelessWidget {
  const RouteOnboardingArt({super.key});

  @override
  Widget build(BuildContext context) => const Stack(
    children: [
      Positioned.fill(child: CustomPaint(painter: _PawnScenePainter())),
      Positioned(
        top: 26,
        left: 0,
        right: 0,
        child: Center(
          child: Icon(
            Icons.favorite_rounded,
            color: LLColors.lifeRed,
            size: 42,
            shadows: [Shadow(color: LLColors.redGlowShadow, blurRadius: 24)],
          ),
        ),
      ),
    ],
  );
}

/// Slide 1 scene from the design: two pawn figures (donor and patient) on a
/// glass disc, dotted halos behind them and a heart above.
class _PawnScenePainter extends CustomPainter {
  const _PawnScenePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w / 2;
    // Warm glow behind the disc.
    canvas.drawCircle(
      Offset(cx, h * .58),
      w * .44,
      Paint()
        ..shader =
            RadialGradient(
              colors: [
                LLColors.lifeRed.withValues(alpha: .34),
                LLColors.lifeRed.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(cx, h * .58), radius: w * .44),
            ),
    );
    _dotHalo(canvas, Offset(w * .24, h * .48), w * .20);
    _dotHalo(canvas, Offset(w * .72, h * .48), w * .20);
    final disc = Rect.fromCenter(
      center: Offset(cx, h * .665),
      width: w * .87,
      height: h * .21,
    );
    canvas.drawOval(
      disc.shift(const Offset(0, 14)),
      Paint()
        ..color = const Color(0xFF000000).withValues(alpha: .30)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 14),
    );
    canvas.drawOval(
      disc,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF571010), Color(0xFF1C0202)],
        ).createShader(disc),
    );
    final inner = Rect.fromCenter(
      center: disc.center,
      width: disc.width * .72,
      height: disc.height * .62,
    );
    canvas.drawOval(
      inner,
      Paint()
        ..shader = RadialGradient(
          colors: [
            LLColors.lifeRed.withValues(alpha: .45),
            LLColors.lifeRed.withValues(alpha: 0),
          ],
        ).createShader(inner),
    );
    _pawn(canvas, size, w * .27, urgent: false);
    _pawn(canvas, size, w * .70, urgent: true);
    // Blurred reflections of the pawns under the glass disc.
    for (final (x, color) in [
      (w * .27, LLColors.pureWhite.withValues(alpha: .22)),
      (w * .70, LLColors.lifeRed.withValues(alpha: .34)),
    ]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, h * .815),
          width: w * .20,
          height: h * .09,
        ),
        Paint()
          ..color = color
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    // Bright front rim of the disc, drawn over the pawn bases.
    canvas.drawArc(
      disc,
      .12 * 3.14159,
      .76 * 3.14159,
      false,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: .85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawArc(
      disc,
      1.12 * 3.14159,
      .76 * 3.14159,
      false,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: .35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  void _dotHalo(Canvas canvas, Offset center, double radius) {
    final paint = Paint()..color = LLColors.pureWhite.withValues(alpha: .13);
    const step = 17.0;
    for (var x = center.dx - radius; x <= center.dx + radius; x += step) {
      for (var y = center.dy - radius; y <= center.dy + radius; y += step) {
        if ((Offset(x, y) - center).distance <= radius) {
          canvas.drawCircle(Offset(x, y), 1.8, paint);
        }
      }
    }
  }

  void _pawn(Canvas canvas, Size size, double cx, {required bool urgent}) {
    final w = size.width;
    final h = size.height;
    final baseY = h * .715;
    final bodyTop = h * .40;
    final bodyH = baseY - bodyTop;
    final bw = w * .255;
    final body = Path()
      ..moveTo(cx - bw / 2, baseY)
      ..cubicTo(
        cx - bw / 2,
        bodyTop + bodyH * .45,
        cx - bw * .30,
        bodyTop,
        cx,
        bodyTop,
      )
      ..cubicTo(
        cx + bw * .30,
        bodyTop,
        cx + bw / 2,
        bodyTop + bodyH * .45,
        cx + bw / 2,
        baseY,
      )
      ..close();
    canvas.drawShadow(body, const Color(0xFF000000), 16, true);
    final bodyRect = Rect.fromLTWH(cx - bw / 2, bodyTop, bw, bodyH);
    canvas.drawPath(
      body,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: urgent
              ? const [Color(0xFFED3B3B), LLColors.lifeRed, Color(0xFF6E0202)]
              : const [Color(0xFFFFFFFF), Color(0xFFF4EBF2), Color(0xFFD8B9C9)],
        ).createShader(bodyRect),
    );
    canvas.save();
    canvas.clipPath(body);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx - bw * .22, bodyTop + bodyH * .34),
        width: bw * .34,
        height: bodyH * .52,
      ),
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: urgent ? .28 : .55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 9),
    );
    canvas.restore();
    final headCenter = Offset(cx, h * .34);
    final headR = w * .061;
    canvas.drawCircle(
      headCenter,
      headR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-.35, -.4),
          colors: urgent
              ? const [Color(0xFFF05656), Color(0xFF8F0202)]
              : const [Color(0xFFFFFFFF), Color(0xFFEADAE6)],
        ).createShader(Rect.fromCircle(center: headCenter, radius: headR)),
    );
    final chest = Offset(cx, bodyTop + bodyH * .38);
    final chestR = w * .027;
    canvas.drawCircle(
      chest,
      chestR * 1.45,
      Paint()
        ..color = (urgent ? LLColors.pureWhite : LLColors.lifeRed).withValues(
          alpha: .35,
        )
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );
    canvas.drawCircle(
      chest,
      chestR,
      Paint()..color = urgent ? const Color(0xFFFF8A7A) : LLColors.lifeRed,
    );
    final shine = Path()
      ..moveTo(cx - bw * .33, bodyTop + bodyH * .30)
      ..quadraticBezierTo(
        cx - bw * .42,
        bodyTop + bodyH * .48,
        cx - bw * .36,
        bodyTop + bodyH * .62,
      );
    canvas.drawPath(
      shine,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: urgent ? .75 : .4)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class MapOnboardingArt extends StatelessWidget {
  const MapOnboardingArt({super.key});

  // The design's glass chips: 75% white, 14 radius, 13/700 label, 14 icon.
  Widget _chip(String icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    decoration: BoxDecoration(
      color: LLColors.pureWhite.withValues(alpha: .8),
      border: Border.all(color: LLColors.pureWhite),
      borderRadius: BorderRadius.circular(14),
      boxShadow: const [
        BoxShadow(
          color: Color(0x26170100),
          blurRadius: 22,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LLVectorIcon(icon, color: LLColors.lifeRed, size: 14, strokeWidth: 2.2),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            height: 1.38,
            fontWeight: FontWeight.w700,
            color: LLColors.deepShadow,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final h = constraints.maxHeight;
      return Stack(
        children: [
          const Positioned.fill(child: CustomPaint(painter: _MapArtPainter())),
          Positioned(left: 22, top: h * .19, child: _chip('pin', 'Nearby')),
          Positioned(right: 22, top: h * .70, child: _chip('shd', 'Verified')),
        ],
      );
    },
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
    // The design's orbit ellipse and donor pins over the map.
    canvas
      ..save()
      ..translate(cx, cy)
      ..rotate(-.1)
      ..scale(1, .62);
    canvas.drawCircle(
      Offset.zero,
      size.width * .34,
      Paint()
        ..color = LLColors.lifeRed.withValues(alpha: .45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.restore();
    for (final point in [
      Offset(size.width * .22, size.height * .35),
      Offset(size.width * .56, size.height * .45),
      Offset(size.width * .72, size.height * .63),
    ]) {
      final marker = point.translate(0, -48);
      canvas.drawLine(
        point,
        marker.translate(0, 10),
        Paint()
          ..color = LLColors.lifeRed
          ..strokeWidth = 2.5,
      );
      canvas.drawCircle(
        marker,
        12,
        Paint()
          ..color = LLColors.pureWhite
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5,
      );
      canvas.drawCircle(
        marker.translate(0, -3),
        3,
        Paint()..color = LLColors.lifeRed,
      );
      canvas.drawArc(
        Rect.fromCenter(center: marker.translate(0, 3), width: 11, height: 9),
        3.14159,
        3.14159,
        true,
        Paint()..color = LLColors.lifeRed,
      );
      canvas.drawCircle(point, 4, Paint()..color = LLColors.lifeRed);
    }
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
      Padding(
        padding: EdgeInsets.only(top: 34),
        child: Icon(
          Icons.favorite_rounded,
          color: LLColors.pureWhite,
          size: 30,
        ),
      ),
    ],
  );
}

class _DropArtPainter extends CustomPainter {
  const _DropArtPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * .5);
    final radius = size.width * .25;
    // The design's progress ring around the drop (240 px on a 390 frame).
    final ring = radius * 1.28;
    canvas.drawCircle(
      center,
      ring,
      Paint()
        ..color = LLColors.lifeRed.withValues(alpha: .3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 7
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
    canvas.drawCircle(
      center,
      ring,
      Paint()
        ..color = LLColors.lifeRed.withValues(alpha: .55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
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
