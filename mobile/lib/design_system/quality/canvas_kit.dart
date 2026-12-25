import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../design_tokens.dart';

/// Shape, brush and texture helpers for LifeLink's hand-painted surfaces.
///
/// Everything here is deterministic: the same size and colour always produce
/// the same pixels, so goldens stay stable and painters can be cached.
abstract final class LLPath {
  /// A Catmull-Rom spline through [points], expressed as cubic segments.
  ///
  /// Straight polylines read as "chart widget"; the spline reads as a drawn
  /// trace, which is what the prototype's illustration style calls for.
  static Path through(
    List<Offset> points, {
    double tension = .5,
    bool close = false,
  }) {
    final path = Path();
    if (points.isEmpty) return path;
    path.moveTo(points.first.dx, points.first.dy);
    if (points.length < 3) {
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      if (close) path.close();
      return path;
    }
    for (var i = 0; i < points.length - 1; i++) {
      final previous = points[i == 0 ? 0 : i - 1];
      final current = points[i];
      final next = points[i + 1];
      final after = points[i + 2 >= points.length ? points.length - 1 : i + 2];
      final firstControl = current + (next - previous) * (tension / 3);
      final secondControl = next - (after - current) * (tension / 3);
      path.cubicTo(
        firstControl.dx,
        firstControl.dy,
        secondControl.dx,
        secondControl.dy,
        next.dx,
        next.dy,
      );
    }
    if (close) path.close();
    return path;
  }

  /// A teardrop with a plump belly and a sharp tip, in the given [rect].
  static Path drop(Rect rect) {
    final w = rect.width;
    final h = rect.height;
    final left = rect.left;
    final top = rect.top;
    final tip = rect.center.dx;
    return Path()
      ..moveTo(tip, top)
      ..cubicTo(
        tip,
        top,
        left + w * .12,
        top + h * .46,
        left + w * .12,
        top + h * .66,
      )
      ..cubicTo(
        left + w * .12,
        top + h * .87,
        left + w * .3,
        top + h,
        tip,
        top + h,
      )
      ..cubicTo(
        left + w * .7,
        top + h,
        left + w * .88,
        top + h * .87,
        left + w * .88,
        top + h * .66,
      )
      ..cubicTo(
        left + w * .88,
        top + h * .46,
        tip,
        top,
        tip,
        top,
      )
      ..close();
  }
}

/// Pre-tuned brushes so painters share the same edge weights.
abstract final class LLBrush {
  static Paint fill(Color color) => Paint()..color = color;

  static Paint stroke(
    Color color,
    double width, {
    StrokeCap cap = StrokeCap.round,
    StrokeJoin join = StrokeJoin.round,
  }) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = cap
    ..strokeJoin = join
    ..color = color;

  static Paint glow(Color color, double sigma) => Paint()
    ..color = color
    ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

  static Paint linear(Rect rect, List<Color> colors, {List<double>? stops}) =>
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
          stops: stops,
        ).createShader(rect);

  static Paint radial(
    Rect rect,
    List<Color> colors, {
    Alignment center = Alignment.center,
    double radius = .8,
    List<double>? stops,
  }) => Paint()
    ..shader = RadialGradient(
      center: center,
      radius: radius,
      colors: colors,
      stops: stops,
    ).createShader(rect);

  static Paint sweep(
    Rect rect,
    List<Color> colors, {
    Alignment center = Alignment.center,
    List<double>? stops,
  }) => Paint()
    ..shader = SweepGradient(
      center: center,
      colors: colors,
      stops: stops,
    ).createShader(rect);
}

/// Cached procedural textures. Generated once per size and colour, then blitted
/// as a single picture, so a full-screen grain costs one draw call per frame.
abstract final class LLTexture {
  static final Map<int, ui.Picture> _grain = <int, ui.Picture>{};

  /// Fine film grain: breaks up flat gradients the way the prototype's
  /// noise layer does, without shipping a bitmap.
  static ui.Picture grain({required Size size, required Color color}) {
    final key = Object.hash(
      size.width.round(),
      size.height.round(),
      color.toARGB32(),
      _grainSeed,
    );
    final cached = _grain[key];
    if (cached != null) return cached;
    final recorder = ui.PictureRecorder();
    final bounds = Offset.zero & size;
    final canvas = Canvas(recorder, bounds);
    final random = math.Random(_grainSeed);
    final count = (size.width * size.height * .0022).round().clamp(320, 5200);
    final paint = Paint();
    for (var i = 0; i < count; i++) {
      final strength = .18 + random.nextDouble() * .55;
      paint.color = color.withValues(alpha: color.a * strength);
      canvas.drawCircle(
        Offset(
          size.width * random.nextDouble(),
          size.height * random.nextDouble(),
        ),
        .35 + random.nextDouble() * .7,
        paint,
      );
    }
    final picture = recorder.endRecording();
    _grain[key] = picture;
    return picture;
  }

  static const _grainSeed = 20251224;
}

/// Draws [LLTexture.grain] over its parent's box.
class LLGrainOverlay extends StatelessWidget {
  const LLGrainOverlay({
    super.key,
    this.color,
    this.opacity = 1,
  });

  /// Defaults to white on dark themes and deep shadow on light themes.
  final Color? color;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final tint =
        color ??
        (dark ? LLColors.pureWhite : LLColors.deepShadow).withValues(
          alpha: .055 * opacity,
        );
    return IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _GrainPainter(tint),
        ),
      ),
    );
  }
}

class _GrainPainter extends CustomPainter {
  const _GrainPainter(this.tint);

  final Color tint;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    canvas.drawPicture(LLTexture.grain(size: size, color: tint));
  }

  @override
  bool shouldRepaint(_GrainPainter oldDelegate) => oldDelegate.tint != tint;
}
