// Hero-surface components matched to the PRIMARY prototype
// (LifeLink_Master_Prototype.html): G-12 `.hero.pf`, D-07 `.hero.al`.
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../design_tokens.dart';
import '../motion_preferences.dart';

/// Shades used only inside the prototype's gradients.
const _ember = Color(0xFF7C0202);
const _pressedRed = Color(0xFF9A0202);

/// Text style that keeps the Nastaliq line height in Urdu.
TextStyle llHeroText(
  BuildContext context,
  double size,
  FontWeight weight, [
  Color color = LLColors.pureWhite,
]) {
  final urdu = Localizations.localeOf(context).languageCode == 'ur';
  return Theme.of(context).textTheme.bodyMedium!.copyWith(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: urdu ? null : 1.25,
    letterSpacing: 0,
    // Drive the variable font's weight axis instead of faux bold.
    fontVariations: urdu
        ? null
        : [FontVariation('wght', weight.value.toDouble())],
  );
}

enum LLHeroKind { profile, alert }

/// Full-bleed crimson header with layered glows and an optional wave edge.
class LLHeroPanel extends StatelessWidget {
  const LLHeroPanel({
    super.key,
    required this.kind,
    required this.child,
    this.padding = EdgeInsets.zero,
  });
  final LLHeroKind kind;
  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _HeroPainter(kind, Theme.of(context).scaffoldBackgroundColor),
    child: Padding(padding: padding, child: child),
  );
}

void _glow(
  Canvas canvas,
  Size size,
  Offset center,
  Offset radii,
  Color color,
  double fadeAt,
) {
  canvas
    ..save()
    ..translate(center.dx * size.width, center.dy * size.height)
    ..scale(radii.dx * size.width, radii.dy * size.height)
    ..drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          [color, color.withValues(alpha: 0)],
          [0, fadeAt],
        ),
    )
    ..restore();
}

class _HeroPainter extends CustomPainter {
  const _HeroPainter(this.kind, this.page);
  final LLHeroKind kind;
  final Color page;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipRect(rect)
      ..drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset.zero,
            Offset(0, size.height * .88),
            [LLColors.deepCrimson, LLColors.deepShadow],
          ),
      );
    _glow(
      canvas,
      size,
      const Offset(.08, 1),
      const Offset(.8, .6),
      LLColors.deepCrimson,
      .7,
    );
    if (kind == LLHeroKind.profile) {
      _glow(
        canvas,
        size,
        const Offset(.88, .08),
        const Offset(.7, .55),
        LLColors.lifeRed.withValues(alpha: .82),
        .62,
      );
    } else {
      _glow(
        canvas,
        size,
        const Offset(.5, .22),
        const Offset(.7, .45),
        LLColors.lifeRed.withValues(alpha: .75),
        .65,
      );
    }
    // `.wv`: viewBox 390x34 wave in the page colour.
    final sx = size.width / 390;
    final top = size.height - 33;
    final wave = Path()
      ..moveTo(0, top + 22)
      ..cubicTo(60 * sx, top + 4, 120 * sx, top + 4, 195 * sx, top + 15)
      ..cubicTo(270 * sx, top + 26, 330 * sx, top + 28, 390 * sx, top + 10)
      ..lineTo(size.width, size.height + 1)
      ..lineTo(0, size.height + 1)
      ..close();
    canvas
      ..drawPath(wave, Paint()..color = page)
      ..restore();
  }

  @override
  bool shouldRepaint(_HeroPainter old) => old.kind != kind || old.page != page;
}

/// `.gl` pill used for badges on dark hero surfaces.
class LLGlassChip extends StatelessWidget {
  const LLGlassChip({super.key, required this.label, this.icon});
  final String label;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 34),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    decoration: llGlassDecoration(17),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 16, color: LLColors.pureWhite),
          const SizedBox(width: 6),
        ],
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: llHeroText(context, 13, FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}

BoxDecoration llGlassDecoration(double radius) => BoxDecoration(
  borderRadius: BorderRadius.circular(radius),
  gradient: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [
      LLColors.pureWhite.withValues(alpha: .19),
      LLColors.pureWhite.withValues(alpha: .07),
    ],
  ),
  border: Border.all(color: LLColors.pureWhite.withValues(alpha: .27)),
);

/// 48 dp square glass button (`.gbtn`).
class LLGlassButton extends StatelessWidget {
  const LLGlassButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    style: IconButton.styleFrom(
      fixedSize: const Size.square(48),
      backgroundColor: LLColors.pureWhite.withValues(alpha: .12),
      foregroundColor: LLColors.pureWhite,
      side: BorderSide(color: LLColors.pureWhite.withValues(alpha: .25)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LLRadii.button),
      ),
    ),
    icon: Icon(icon, size: 24),
  );
}

void _centeredText(Canvas canvas, String text, Offset baseline, double size) {
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: LLTypography.latin,
        fontSize: size,
        fontWeight: FontWeight.w800,
        color: LLColors.pureWhite,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    baseline -
        Offset(
          painter.width / 2,
          painter.computeDistanceToActualBaseline(TextBaseline.alphabetic),
        ),
  );
  painter.dispose();
}

/// G-12 blood-group medallion. Flips once every 16 s unless motion is off.
class LLMedallion extends StatefulWidget {
  const LLMedallion({super.key, required this.bloodGroup, this.size = 150});
  final String bloodGroup;
  final double size;

  @override
  State<LLMedallion> createState() => _LLMedallionState();
}

class _LLMedallionState extends State<LLMedallion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flip = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 16),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (LLMotionPreferences.shouldDisableAnimations(context)) {
      _flip
        ..stop()
        ..value = 0;
    } else if (!_flip.isAnimating) {
      _flip.repeat();
    }
  }

  @override
  void dispose() {
    _flip.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(
    width: widget.size,
    height: widget.size + 18,
    child: AnimatedBuilder(
      animation: _flip,
      builder: (context, child) {
        // Keyframes: rest to 34%, full turn by 48%.
        final turn = ((_flip.value - .34) / .14).clamp(0.0, 1.0);
        return Stack(
          children: [
            Positioned(
              left: widget.size * .12,
              right: widget.size * .12,
              bottom: 0,
              height: 20,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    radius: 2,
                    colors: [LLColors.redGlowShadow, Color(0x00C20303)],
                  ),
                ),
              ),
            ),
            Transform(
              alignment: Alignment.center,
              origin: const Offset(0, -9),
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0017)
                ..rotateY(turn * math.pi * 2),
              child: child,
            ),
          ],
        );
      },
      child: CustomPaint(
        size: Size.square(widget.size),
        painter: _MedallionPainter(widget.bloodGroup),
      ),
    ),
  );
}

class _MedallionPainter extends CustomPainter {
  const _MedallionPainter(this.group);
  final String group;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 200);
    const c = Offset(100, 100);
    final disc = Rect.fromCircle(center: c, radius: 97);
    canvas
      ..drawCircle(c, 97, Paint()..color = LLColors.deepCrimson)
      ..drawCircle(
        c,
        97,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(72, 57),
            175,
            [
              LLColors.pureWhite.withValues(alpha: .55),
              LLColors.redTint50.withValues(alpha: .35),
              LLColors.deepCrimson.withValues(alpha: .9),
            ],
            [0, .45, 1],
          ),
      )
      ..drawCircle(
        c,
        97,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 5
          ..shader = ui.Gradient.linear(
            disc.topLeft,
            disc.bottomRight,
            [LLColors.pureWhite, LLColors.redTint50, _ember],
            [0, .5, 1],
          ),
      )
      ..drawCircle(
        c,
        80,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = LLColors.pureWhite.withValues(alpha: .35),
      )
      ..save()
      ..translate(46, 34)
      ..scale(.55);
    final heart = Path()
      ..moveTo(100, 158)
      ..cubicTo(40, 118, 36, 78, 66, 74)
      ..cubicTo(84, 72, 96, 82, 100, 92)
      ..cubicTo(104, 82, 116, 72, 134, 74)
      ..cubicTo(164, 78, 160, 118, 100, 158)
      ..close();
    canvas
      ..save()
      ..translate(-6, -50)
      ..scale(1.1)
      ..drawPath(
        heart,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(78, 95),
            90,
            [LLColors.redTint50, LLColors.lifeRed, LLColors.deepCrimson],
            [0, .45, 1],
          ),
      )
      ..drawPath(
        heart,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = LLColors.pureWhite.withValues(alpha: .85),
      )
      ..restore();
    final beat = Path()
      ..moveTo(46, 56)
      ..relativeLineTo(26, 0)
      ..relativeLineTo(9, -20)
      ..relativeLineTo(16, 44)
      ..relativeLineTo(11, -28)
      ..relativeLineTo(6, 4)
      ..relativeLineTo(22, 0);
    canvas
      ..drawPath(
        beat,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 9
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = LLColors.pureWhite,
      )
      ..restore();
    _centeredText(canvas, group, const Offset(100, 156), 34);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MedallionPainter old) => old.group != group;
}

/// D-07 liquid drop holding the blood group (`.adrop`, 124x140).
class LLDropHero extends StatelessWidget {
  const LLDropHero({super.key, required this.bloodGroup});
  final String bloodGroup;

  @override
  Widget build(BuildContext context) => Semantics(
    label: bloodGroup,
    child: CustomPaint(
      size: const Size(124, 140),
      painter: _DropHeroPainter(bloodGroup),
    ),
  );
}

class _DropHeroPainter extends CustomPainter {
  const _DropHeroPainter(this.group);
  final String group;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 100, size.height / 112);
    canvas.drawOval(
      const Rect.fromLTWH(18, 103, 64, 11),
      Paint()
        ..color = LLColors.deepShadow.withValues(alpha: .38)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7),
    );
    final drop = Path()
      ..moveTo(50, 5)
      ..cubicTo(50, 5, 17, 45, 17, 67)
      ..arcToPoint(
        const Offset(83, 67),
        radius: const Radius.circular(33),
        clockwise: false,
      )
      ..cubicTo(83, 45, 50, 5, 50, 5)
      ..close();
    canvas
      ..drawPath(
        drop,
        Paint()
          ..color = LLColors.lifeRed.withValues(alpha: .69)
          ..maskFilter = const MaskFilter.blur(BlurStyle.outer, 14),
      )
      ..drawPath(
        drop,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .12),
      )
      ..save()
      ..clipPath(drop);
    final liquid = Path()..moveTo(-10, 12);
    for (var x = -10.0; x < 110; x += 40) {
      liquid
        ..relativeQuadraticBezierTo(10, -3.5, 20, 0)
        ..relativeQuadraticBezierTo(10, 3.5, 20, 0);
    }
    liquid
      ..lineTo(110, 130)
      ..lineTo(-10, 130)
      ..close();
    canvas
      ..drawPath(
        liquid,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 12),
            const Offset(0, 112),
            [LLColors.redTint50, LLColors.lifeRed, LLColors.deepCrimson],
            [0, .22, 1],
          ),
      )
      ..restore()
      ..drawPath(
        drop,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(40, 32),
            80,
            [
              LLColors.pureWhite.withValues(alpha: .45),
              LLColors.pureWhite.withValues(alpha: .05),
              LLColors.deepCrimson.withValues(alpha: .4),
            ],
            [0, .55, 1],
          ),
      )
      ..drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = LLColors.pureWhite.withValues(alpha: .9),
      )
      ..drawPath(
        Path()
          ..moveTo(27, 36)
          ..cubicTo(24, 44, 24, 52, 27, 59),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round
          ..color = LLColors.pureWhite.withValues(alpha: .95),
      )
      ..save()
      ..translate(41, 26)
      ..rotate(-40 * math.pi / 180)
      ..drawOval(
        Rect.fromCenter(center: Offset.zero, width: 8, height: 5),
        Paint()..color = LLColors.pureWhite.withValues(alpha: .85),
      )
      ..restore();
    canvas
      ..save()
      ..clipPath(drop)
      ..drawRect(
        const Rect.fromLTWH(0, 92, 100, 22),
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 92),
            const Offset(0, 112),
            [
              LLColors.deepShadow.withValues(alpha: 0),
              LLColors.deepShadow.withValues(alpha: .42),
            ],
          ),
      )
      ..restore();
    _centeredText(canvas, group, const Offset(52, 80), 29);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_DropHeroPainter old) => old.group != group;
}

/// EMERGENCY heartbeat (M04): 1.0 to 1.06 every 1.2 s.
class LLHeartbeat extends StatefulWidget {
  const LLHeartbeat({super.key, required this.child, required this.active});
  final Widget child;
  final bool active;

  @override
  State<LLHeartbeat> createState() => _LLHeartbeatState();
}

class _LLHeartbeatState extends State<LLHeartbeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _beat = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run =
        widget.active && !LLMotionPreferences.shouldDisableAnimations(context);
    if (run && !_beat.isAnimating) {
      _beat.repeat();
    } else if (!run) {
      _beat
        ..stop()
        ..value = 0;
    }
  }

  @override
  void dispose() {
    _beat.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.06), weight: 20),
      TweenSequenceItem(tween: Tween(begin: 1.06, end: 1), weight: 20),
      TweenSequenceItem(tween: ConstantTween(1), weight: 60),
    ]).animate(_beat),
    child: widget.child,
  );
}

/// Depleting response-window ring with a live mm:ss count (`.dl7`).
class LLCountdownRing extends StatefulWidget {
  const LLCountdownRing({
    super.key,
    required this.remaining,
    required this.total,
  });
  final Duration remaining;
  final Duration total;

  @override
  State<LLCountdownRing> createState() => _LLCountdownRingState();
}

class _LLCountdownRingState extends State<LLCountdownRing> {
  late Duration _left = widget.remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_left.inSeconds <= 0) {
        timer.cancel();
        return;
      }
      setState(() => _left -= const Duration(seconds: 1));
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final side = 96 * (1 + (scale - 1).clamp(0, 1) * .6);
    final minutes = _left.inMinutes.toString();
    final seconds = (_left.inSeconds % 60).toString().padLeft(2, '0');
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _RingPainter(
          (_left.inSeconds / math.max(1, widget.total.inSeconds)).clamp(0, 1),
        ),
        child: Center(
          child: Text(
            '$minutes:$seconds',
            textDirection: TextDirection.ltr,
            textScaler: TextScaler.noScaling,
            style: llHeroText(context, side * .2, FontWeight.w800).copyWith(
              fontFamily: LLTypography.latin,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.fraction);
  final double fraction;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 100;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: 43 * unit,
    );
    final base = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8 * unit
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      rect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8 * unit
        ..strokeCap = StrokeCap.round
        ..color = LLColors.pureWhite.withValues(alpha: .17),
    );
    if (fraction <= 0) return;
    final sweep = math.pi * 2 * fraction;
    canvas
      ..drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 11 * unit
          ..strokeCap = StrokeCap.round
          ..color = LLColors.lifeRed.withValues(alpha: .45)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 6 * unit),
      )
      ..drawArc(
        rect,
        -math.pi / 2,
        sweep,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8 * unit
          ..strokeCap = StrokeCap.round
          ..shader = ui.Gradient.sweep(
            rect.center,
            const [LLColors.redTint50, LLColors.lifeRed, LLColors.redTint25],
            const [0, .55, 1],
            TileMode.clamp,
            -math.pi / 2,
            -math.pi / 2 + sweep,
          ),
      );
    final tipAngle = -math.pi / 2 + sweep;
    final tip =
        rect.center +
        Offset(math.cos(tipAngle), math.sin(tipAngle)) * (rect.width / 2);
    canvas
      ..drawCircle(
        tip,
        6 * unit,
        Paint()
          ..color = LLColors.lifeRed.withValues(alpha: .5)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, 4 * unit),
      )
      ..drawCircle(tip, 4.4 * unit, Paint()..color = LLColors.pureWhite)
      ..drawCircle(tip, 2.8 * unit, Paint()..color = LLColors.lifeRed);
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.fraction != fraction;
}

/// Group / component / units tile (`.tl`). White in light, glass in dark.
class LLFactTile extends StatelessWidget {
  const LLFactTile({
    super.key,
    required this.label,
    required this.value,
    this.large = false,
    this.valueDirection,
  });
  final String label;
  final String value;
  final bool large;
  final TextDirection? valueDirection;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final ink = theme.colorScheme.onSurface;
    return Container(
      constraints: const BoxConstraints(minHeight: 76),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: llPanelDecoration(context, dark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: llHeroText(
              context,
              13,
              FontWeight.w500,
              ink.withValues(alpha: .77),
            ),
          ),
          Padding(
            // Sit small values on the same baseline as the large ones.
            padding: EdgeInsets.only(top: large ? 0 : 5),
            child: Text(
              value,
              textDirection: valueDirection,
              style: llHeroText(context, large ? 24 : 16, FontWeight.w800, ink),
            ),
          ),
        ],
      ),
    );
  }
}

/// Card surface shared by tiles and menu groups (`--card`, `--ln`).
BoxDecoration llPanelDecoration(BuildContext context, bool dark) =>
    BoxDecoration(
      color: dark
          ? LLColors.pureWhite.withValues(alpha: .07)
          : LLColors.pureWhite,
      borderRadius: BorderRadius.circular(LLRadii.card),
      border: Border.all(
        color: dark
            ? LLColors.pureWhite.withValues(alpha: .14)
            : LLColors.deepShadow.withValues(alpha: .09),
      ),
      boxShadow: dark
          ? null
          : [
              BoxShadow(
                color: LLColors.deepShadow.withValues(alpha: .09),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
    );

/// Schematic route card (`.mapc`). Illustrative: not a live map.
class LLMapCard extends StatelessWidget {
  const LLMapCard({
    super.key,
    required this.semanticLabel,
    this.etaLabel,
    this.distanceLabel,
  });
  final String semanticLabel;
  final String? etaLabel;
  final String? distanceLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: semanticLabel,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(LLRadii.card),
      child: AspectRatio(
        aspectRatio: 350 / 200,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _RouteMapPainter()),
            if (etaLabel != null)
              PositionedDirectional(
                top: 12,
                start: 12,
                child: _MapChip(Icons.schedule, etaLabel!),
              ),
            if (distanceLabel != null)
              PositionedDirectional(
                top: 12,
                end: 12,
                child: _MapChip(Icons.location_on_outlined, distanceLabel!),
              ),
          ],
        ),
      ),
    ),
  );
}

class _MapChip extends StatelessWidget {
  const _MapChip(this.icon, this.label);
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 32),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
    decoration: BoxDecoration(
      color: LLColors.pureWhite.withValues(alpha: .92),
      borderRadius: BorderRadius.circular(LLRadii.pill),
      boxShadow: const [
        BoxShadow(
          color: LLColors.shadowSoft,
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: LLColors.deepShadow),
        const SizedBox(width: 6),
        Text(
          label,
          style: llHeroText(context, 13, FontWeight.w700, LLColors.deepShadow),
        ),
      ],
    ),
  );
}

class _RouteMapPainter extends CustomPainter {
  const _RouteMapPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 350, size.height / 200)
      ..drawRect(
        const Rect.fromLTWH(0, 0, 350, 200),
        Paint()..color = LLColors.pearlMist,
      )
      ..drawPath(
        Path()
          ..moveTo(0, 128)
          ..cubicTo(70, 118, 110, 160, 190, 150)
          ..cubicTo(270, 140, 300, 110, 350, 124)
          ..lineTo(350, 200)
          ..lineTo(0, 200)
          ..close(),
        Paint()..color = LLColors.deepCrimson.withValues(alpha: .06),
      );
    void road(Offset a, Offset b, double width) => canvas.drawLine(
      a,
      b,
      Paint()
        ..color = LLColors.pureWhite
        ..strokeWidth = width,
    );
    road(const Offset(-10, 70), const Offset(360, 70), 12);
    road(const Offset(-10, 150), const Offset(360, 150), 10);
    road(const Offset(96, -10), const Offset(96, 210), 12);
    road(const Offset(214, -10), const Offset(214, 210), 10);
    road(const Offset(30, -10), const Offset(190, 210), 6);
    road(const Offset(300, -10), const Offset(300, 210), 6);
    const blocks = [
      Rect.fromLTWH(112, 84, 44, 52),
      Rect.fromLTWH(164, 88, 38, 46),
      Rect.fromLTWH(228, 84, 56, 50),
      Rect.fromLTWH(18, 86, 64, 48),
      Rect.fromLTWH(110, 14, 86, 44),
      Rect.fromLTWH(228, 14, 58, 44),
      Rect.fromLTWH(18, 14, 64, 44),
      Rect.fromLTWH(112, 162, 88, 28),
      Rect.fromLTWH(228, 164, 60, 26),
    ];
    for (final block in blocks) {
      final shape = RRect.fromRectAndRadius(block, const Radius.circular(8));
      canvas
        ..drawRRect(
          shape.shift(const Offset(0, 3)),
          Paint()
            ..color = LLColors.deepCrimson.withValues(alpha: .16)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
        )
        ..drawRRect(shape, Paint()..color = LLColors.pureWhite);
    }
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, 350, 200),
      Paint()
        ..shader = ui.Gradient.radial(
          const Offset(175, 100),
          210,
          [
            LLColors.deepCrimson.withValues(alpha: 0),
            LLColors.deepCrimson.withValues(alpha: .12),
          ],
          const [.5, 1],
        ),
    );
    final route = Path()
      ..moveTo(62, 156)
      ..cubicTo(104, 158, 98, 128, 148, 124)
      ..cubicTo(198, 120, 214, 124, 248, 110);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        route,
        line
          ..strokeWidth = 14
          ..color = LLColors.pureWhite.withValues(alpha: .95),
      )
      ..drawPath(
        route,
        line
          ..strokeWidth = 12
          ..color = LLColors.lifeRed.withValues(alpha: .28),
      )
      ..drawPath(
        route,
        line
          ..strokeWidth = 5
          ..color = LLColors.lifeRed,
      )
      ..drawCircle(
        const Offset(62, 156),
        22,
        Paint()..color = LLColors.lifeRed.withValues(alpha: .14),
      )
      ..drawCircle(
        const Offset(62, 156),
        9,
        Paint()..color = LLColors.pureWhite,
      )
      ..drawCircle(
        const Offset(62, 156),
        9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.5
          ..color = LLColors.lifeRed,
      )
      ..drawCircle(
        const Offset(62, 156),
        3.5,
        Paint()..color = LLColors.lifeRed,
      )
      ..translate(248, 112);
    final pin = Path()
      ..moveTo(0, 0)
      ..cubicTo(-10, -14, -17, -22, -17, -31)
      ..arcToPoint(const Offset(17, -31), radius: const Radius.circular(17))
      ..cubicTo(17, -22, 10, -14, 0, 0)
      ..close();
    canvas
      ..drawPath(
        pin,
        Paint()
          ..shader = ui.Gradient.radial(
            const Offset(-4, -36),
            36,
            [LLColors.redTint50, LLColors.lifeRed, _ember],
            [0, .5, 1],
          ),
      )
      ..drawCircle(
        const Offset(0, -31),
        11,
        Paint()..color = LLColors.pureWhite,
      )
      ..drawRect(
        const Rect.fromLTWH(-2.5, -38, 5, 14),
        Paint()..color = LLColors.lifeRed,
      )
      ..drawRect(
        const Rect.fromLTWH(-7, -33.5, 14, 5),
        Paint()..color = LLColors.lifeRed,
      )
      ..restore();
  }

  @override
  bool shouldRepaint(_RouteMapPainter old) => false;
}

/// Bottom-docked primary action and text action over a page fade (`.acts`).
class LLDockedActions extends StatelessWidget {
  const LLDockedActions({
    super.key,
    required this.primaryLabel,
    required this.onPrimary,
    required this.secondaryLabel,
    required this.onSecondary,
  });
  final String primaryLabel;
  final VoidCallback onPrimary;
  final String secondaryLabel;
  final VoidCallback onSecondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final page = theme.scaffoldBackgroundColor;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [page.withValues(alpha: 0), page],
          stops: const [0, .38],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 34, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(32),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [LLColors.lifeRed, _pressedRed],
                ),
                boxShadow: const [
                  BoxShadow(
                    color: LLColors.redGlowShadow,
                    blurRadius: 24,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: FilledButton(
                onPressed: onPrimary,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  foregroundColor: LLColors.pureWhite,
                  minimumSize: const Size.fromHeight(LLSpacing.emergencyTarget),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  primaryLabel,
                  textAlign: TextAlign.center,
                  style: llHeroText(context, 17, FontWeight.w800),
                ),
              ),
            ),
            TextButton(
              onPressed: onSecondary,
              style: TextButton.styleFrom(
                minimumSize: const Size(107, LLSpacing.touchTarget),
                foregroundColor: theme.colorScheme.onSurface,
              ),
              child: Text(
                secondaryLabel,
                style: llHeroText(
                  context,
                  16,
                  FontWeight.w700,
                  theme.colorScheme.onSurface,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
