import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../design_tokens.dart';
import '../motion_preferences.dart';

enum Batch3BHeroKind { shield, bell, map, donor, bloodGroup }

/// Dark crimson illustration header used by the five Batch 3B screens.
/// Artwork is drawn in Flutter so it stays crisp, local and theme-independent.
class Batch3BHero extends StatefulWidget {
  const Batch3BHero({
    super.key,
    required this.kind,
    required this.title,
    required this.subtitle,
    this.step,
    this.onBack,
    this.height = 392,
    this.artTop,
    this.showContinuityDrop = true,
    this.readProgress = 0,
    this.areaEnabled = false,
    this.liveEnabled = false,
    this.initials = '',
    this.bloodGroup,
  });

  final Batch3BHeroKind kind;
  final String title;
  final String subtitle;
  final String? step;
  final VoidCallback? onBack;
  final double height;
  final double? artTop;
  final bool showContinuityDrop;
  final double readProgress;
  final bool areaEnabled;
  final bool liveEnabled;
  final String initials;
  final String? bloodGroup;

  @override
  State<Batch3BHero> createState() => _Batch3BHeroState();
}

class _Batch3BHeroState extends State<Batch3BHero>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ambient;

  @override
  void initState() {
    super.initState();
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
  }

  @override
  void didUpdateWidget(covariant Batch3BHero oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kind != widget.kind) _syncMotion();
  }

  void _syncMotion() {
    final reduced = LLMotionPreferences.shouldDisableAnimations(context);
    if (widget.kind == Batch3BHeroKind.bell && !reduced) {
      _ambient.repeat();
    } else {
      _ambient
        ..stop()
        ..value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void dispose() {
    _ambient.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final darkText = Theme.of(context).textTheme;
    final objectSize = switch (widget.kind) {
      Batch3BHeroKind.shield => const Size(176, 185),
      Batch3BHeroKind.bell => const Size(180, 180),
      Batch3BHeroKind.map => const Size(270, 189),
      Batch3BHeroKind.donor => const Size(250, 142),
      Batch3BHeroKind.bloodGroup => const Size(150, 168),
    };
    final artTop = widget.artTop ?? widget.height - 25 - objectSize.height;
    return SizedBox(
      height: widget.height,
      child: ClipRect(
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(0.82, -0.85),
              radius: 1.05,
              colors: [
                LLColors.lifeRed,
                LLColors.deepCrimson,
                LLColors.deepShadow,
              ],
              stops: [0, .34, 1],
            ),
          ),
          child: Stack(
            children: [
              const Positioned.fill(
                child: CustomPaint(painter: _DustPainter()),
              ),
              Positioned(
                top: 8,
                left: 14,
                right: 14,
                child: Row(
                  children: [
                    if (widget.onBack != null)
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: IconButton(
                          tooltip:
                              Localizations.localeOf(context).languageCode ==
                                  'ur'
                              ? 'واپس'
                              : 'Back',
                          onPressed: widget.onBack,
                          style: IconButton.styleFrom(
                            foregroundColor: LLColors.pureWhite,
                            backgroundColor: LLColors.pureWhite.withValues(
                              alpha: .12,
                            ),
                            side: BorderSide(
                              color: LLColors.pureWhite.withValues(alpha: .26),
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          icon: const Icon(Icons.arrow_back_ios_new, size: 18),
                        ),
                      )
                    else
                      const SizedBox(width: 44, height: 44),
                    const Spacer(),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: LLColors.pureWhite.withValues(alpha: .13),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: LLColors.pureWhite.withValues(alpha: .22),
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Text(
                          'Demo',
                          style: TextStyle(
                            color: LLColors.pureWhite,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (widget.step != null)
                Positioned(
                  top: 48,
                  left: 72,
                  right: 20,
                  child: Text(
                    widget.step!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: darkText.labelSmall?.copyWith(
                      color: LLColors.pureWhite.withValues(alpha: .9),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              Positioned(
                top: 100,
                left: 20,
                right: 20,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.showContinuityDrop) ...[
                      _ContinuityDrop(
                        fill: widget.kind == Batch3BHeroKind.bloodGroup,
                      ),
                      const SizedBox(width: 14),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: darkText.titleLarge?.copyWith(
                              color: LLColors.pureWhite,
                              fontWeight: FontWeight.w800,
                              height:
                                  Localizations.localeOf(
                                        context,
                                      ).languageCode ==
                                      'ur'
                                  ? 1.75
                                  : 1.15,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: darkText.bodySmall?.copyWith(
                              color: LLColors.pureWhite.withValues(alpha: .84),
                              height:
                                  Localizations.localeOf(
                                        context,
                                      ).languageCode ==
                                      'ur'
                                  ? 1.8
                                  : 1.35,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: artTop,
                left: 0,
                right: 0,
                child: Center(
                  child: SizedBox.fromSize(
                    size: objectSize,
                    child: AnimatedBuilder(
                      animation: _ambient,
                      builder: (context, child) => CustomPaint(
                        painter: _HeroObjectPainter(
                          kind: widget.kind,
                          phase: _ambient.value,
                          readProgress: widget.readProgress.clamp(0, 1),
                          areaEnabled: widget.areaEnabled,
                          liveEnabled: widget.liveEnabled,
                          initials: widget.initials,
                          bloodGroup: widget.bloodGroup,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: 30,
                child: CustomPaint(painter: _BottomWavePainter()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ContinuityDrop extends StatelessWidget {
  const _ContinuityDrop({required this.fill});
  final bool fill;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 52,
    height: 70,
    child: CustomPaint(painter: _DropPainter(progress: fill ? 1 : .38)),
  );
}

class _DustPainter extends CustomPainter {
  const _DustPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final points = <Offset>[
      Offset(size.width * .12, size.height * .19),
      Offset(size.width * .72, size.height * .15),
      Offset(size.width * .91, size.height * .3),
      Offset(size.width * .52, size.height * .44),
      Offset(size.width * .16, size.height * .61),
      Offset(size.width * .84, size.height * .72),
    ];
    final paint = Paint()..color = LLColors.pureWhite.withValues(alpha: .36);
    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(points[i], i.isEven ? 1.1 : .7, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DustPainter oldDelegate) => false;
}

class _BottomWavePainter extends CustomPainter {
  const _BottomWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * .42)
      ..cubicTo(
        size.width * .18,
        0,
        size.width * .38,
        size.height * .12,
        size.width * .5,
        size.height * .48,
      )
      ..cubicTo(
        size.width * .69,
        size.height * .92,
        size.width * .84,
        size.height * .86,
        size.width,
        size.height * .25,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = LLColors.pearlMist);
  }

  @override
  bool shouldRepaint(covariant _BottomWavePainter oldDelegate) => false;
}

class _DropPainter extends CustomPainter {
  const _DropPainter({required this.progress});
  final double progress;

  static Path _drop(Rect r) => Path()
    ..moveTo(r.center.dx, r.top)
    ..cubicTo(
      r.left + r.width * .3,
      r.height * .34 + r.top,
      r.left,
      r.top + r.height * .58,
      r.left,
      r.top + r.height * .68,
    )
    ..cubicTo(
      r.left,
      r.bottom,
      r.right,
      r.bottom,
      r.right,
      r.top + r.height * .68,
    )
    ..cubicTo(
      r.right,
      r.top + r.height * .58,
      r.left + r.width * .7,
      r.top + r.height * .34 + r.top,
      r.center.dx,
      r.top,
    )
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final path = _drop(bounds.deflate(3));
    final y = size.height * (1 - progress.clamp(0, 1));
    final fill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [LLColors.redTint50, LLColors.lifeRed, LLColors.deepCrimson],
      ).createShader(bounds);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = LLColors.pureWhite.withValues(alpha: .88);
    canvas
      ..drawPath(
        path,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .2),
      )
      ..save()
      ..clipPath(path)
      ..drawRect(Rect.fromLTWH(0, y, size.width, size.height - y), fill)
      ..restore()
      ..drawPath(path, stroke)
      ..drawLine(
        Offset(size.width * .28, size.height * .35),
        Offset(size.width * .2, size.height * .58),
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .85)
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round,
      );
  }

  @override
  bool shouldRepaint(covariant _DropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _HeroObjectPainter extends CustomPainter {
  _HeroObjectPainter({
    required this.kind,
    required this.phase,
    required this.readProgress,
    required this.areaEnabled,
    required this.liveEnabled,
    required this.initials,
    required this.bloodGroup,
  });

  final Batch3BHeroKind kind;
  final double phase;
  final double readProgress;
  final bool areaEnabled;
  final bool liveEnabled;
  final String initials;
  final String? bloodGroup;

  @override
  void paint(Canvas canvas, Size size) {
    switch (kind) {
      case Batch3BHeroKind.shield:
        _shield(canvas, size);
      case Batch3BHeroKind.bell:
        _bell(canvas, size);
      case Batch3BHeroKind.map:
        _map(canvas, size, areaEnabled: areaEnabled, liveEnabled: liveEnabled);
      case Batch3BHeroKind.donor:
        _donor(canvas, size);
      case Batch3BHeroKind.bloodGroup:
        _blood(canvas, size);
    }
  }

  void _shield(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) * .43;
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..color = LLColors.pureWhite.withValues(alpha: .26);
    canvas.drawCircle(c, radius, ring);
    final progressPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 3.2
      ..color = LLColors.pureWhite.withValues(alpha: .92);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: radius),
      -math.pi / 2,
      math.pi * 2 * readProgress,
      false,
      progressPaint,
    );
    final shield = Path()
      ..moveTo(c.dx, size.height * .13)
      ..lineTo(size.width * .78, size.height * .26)
      ..lineTo(size.width * .76, size.height * .56)
      ..quadraticBezierTo(
        size.width * .72,
        size.height * .8,
        c.dx,
        size.height * .92,
      )
      ..quadraticBezierTo(
        size.width * .28,
        size.height * .8,
        size.width * .24,
        size.height * .56,
      )
      ..lineTo(size.width * .22, size.height * .26)
      ..close();
    final shieldFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0x99FCF7FC), Color(0x337C5B5B), Color(0x66370101)],
      ).createShader(Offset.zero & size);
    final shieldStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = LLColors.pureWhite.withValues(alpha: .82);
    canvas
      ..drawShadow(shield, LLColors.deepShadow, 12, true)
      ..drawPath(shield, shieldFill)
      ..drawPath(shield, shieldStroke);
    final badge = Path()
      ..moveTo(c.dx, size.height * .38)
      ..cubicTo(
        size.width * .44,
        size.height * .48,
        size.width * .38,
        size.height * .57,
        c.dx,
        size.height * .66,
      )
      ..cubicTo(
        size.width * .62,
        size.height * .57,
        size.width * .56,
        size.height * .48,
        c.dx,
        size.height * .38,
      )
      ..close();
    canvas
      ..drawPath(badge, Paint()..color = LLColors.lifeRed)
      ..drawPath(
        badge,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4
          ..color = LLColors.pureWhite,
      );
    final ecg = Path()
      ..moveTo(size.width * .41, size.height * .53)
      ..lineTo(size.width * .47, size.height * .53)
      ..lineTo(size.width * .5, size.height * .48)
      ..lineTo(size.width * .54, size.height * .58)
      ..lineTo(size.width * .58, size.height * .53)
      ..lineTo(size.width * .62, size.height * .53);
    canvas.drawPath(
      ecg,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = LLColors.pureWhite,
    );
  }

  void _bell(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * .59);
    for (var i = 0; i < 3; i++) {
      final t = (phase + i / 3) % 1;
      canvas.drawCircle(
        c.translate(0, -size.height * .08),
        size.width * (.25 + t * .28),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.3
          ..color = LLColors.pureWhite.withValues(alpha: (1 - t) * .35),
      );
    }
    final bell = Path()
      ..moveTo(size.width * .5, size.height * .13)
      ..cubicTo(
        size.width * .27,
        size.height * .13,
        size.width * .24,
        size.height * .37,
        size.width * .24,
        size.height * .54,
      )
      ..cubicTo(
        size.width * .24,
        size.height * .66,
        size.width * .18,
        size.height * .72,
        size.width * .17,
        size.height * .78,
      )
      ..lineTo(size.width * .83, size.height * .78)
      ..cubicTo(
        size.width * .82,
        size.height * .72,
        size.width * .76,
        size.height * .66,
        size.width * .76,
        size.height * .54,
      )
      ..cubicTo(
        size.width * .76,
        size.height * .37,
        size.width * .73,
        size.height * .13,
        size.width * .5,
        size.height * .13,
      )
      ..close();
    final bellFill = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF9B7779), Color(0xFF4B3438), Color(0xFF241719)],
      ).createShader(Offset.zero & size);
    final bellStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = LLColors.pureWhite.withValues(alpha: .92);
    final clapper = Offset(size.width * .5, size.height * .82);
    canvas
      ..drawShadow(bell, LLColors.deepShadow, 15, true)
      ..drawPath(bell, bellFill)
      ..drawPath(bell, bellStroke)
      ..drawCircle(clapper, size.width * .07, Paint()..color = LLColors.lifeRed)
      ..drawCircle(
        clapper,
        size.width * .07,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = LLColors.pureWhite,
      )
      ..drawCircle(
        Offset(size.width * .5, size.height * .12),
        4,
        Paint()..color = LLColors.pureWhite,
      );
  }

  void _map(
    Canvas canvas,
    Size size, {
    required bool areaEnabled,
    required bool liveEnabled,
  }) {
    final c = Offset(size.width / 2, size.height * .58);
    final plate = Path()
      ..moveTo(c.dx, size.height * .12)
      ..lineTo(size.width * .94, c.dy)
      ..lineTo(c.dx, size.height * .96)
      ..lineTo(size.width * .06, c.dy)
      ..close();
    final edge = Path()
      ..moveTo(size.width * .06, c.dy)
      ..lineTo(c.dx, size.height * .96)
      ..lineTo(size.width * .94, c.dy)
      ..lineTo(size.width * .94, c.dy + 8)
      ..lineTo(c.dx, size.height * .99)
      ..lineTo(size.width * .06, c.dy + 8)
      ..close();
    canvas
      ..drawPath(edge, Paint()..color = LLColors.lifeRed)
      ..drawShadow(plate, LLColors.deepShadow, 12, true)
      ..drawPath(plate, Paint()..color = LLColors.pureWhite);
    final grid = Paint()
      ..color = LLColors.pearlMist
      ..strokeWidth = 1;
    for (var i = 0; i < 4; i++) {
      final x = size.width * (.2 + .16 * i);
      canvas.drawLine(
        Offset(x, c.dy),
        Offset(c.dx, size.height * (.29 + .16 * i)),
        grid,
      );
    }
    for (var i = 0; i < 4; i++) {
      final x = size.width * (.8 - .16 * i);
      canvas.drawLine(
        Offset(c.dx, size.height * (.29 + .16 * i)),
        Offset(x, c.dy),
        grid,
      );
    }
    final blocks = <Offset>[
      Offset(size.width * .3, c.dy - 8),
      Offset(size.width * .43, c.dy - 26),
      Offset(size.width * .62, c.dy - 8),
      Offset(size.width * .69, c.dy + 14),
      Offset(size.width * .39, c.dy + 18),
    ];
    for (var i = 0; i < blocks.length; i++) {
      final p = blocks[i];
      final h = i == 1 ? 13.0 : 8.0;
      final cube = Path()
        ..moveTo(p.dx, p.dy)
        ..lineTo(p.dx + 7, p.dy - 4)
        ..lineTo(p.dx + 15, p.dy)
        ..lineTo(p.dx + 8, p.dy + 4)
        ..close();
      final side = Path()
        ..moveTo(p.dx + 8, p.dy)
        ..lineTo(p.dx + 15, p.dy - 4)
        ..lineTo(p.dx + 15, p.dy + h - 4)
        ..lineTo(p.dx + 8, p.dy + h)
        ..close();
      canvas
        ..drawPath(cube, Paint()..color = const Color(0xFFF4EBF2))
        ..drawRect(
          Rect.fromLTWH(p.dx, p.dy, 8, h),
          Paint()..color = const Color(0xFFE7DCE6),
        )
        ..drawPath(side, Paint()..color = const Color(0xFFD7C3D4));
    }
    if (areaEnabled) {
      canvas.drawCircle(
        c.translate(0, -size.height * .2),
        26,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8
          ..color = LLColors.lifeRed.withValues(alpha: .5),
      );
    }
    if (liveEnabled) {
      final pin = Path()
        ..moveTo(c.dx, c.dy - 38)
        ..cubicTo(c.dx - 15, c.dy - 38, c.dx - 14, c.dy - 18, c.dx, c.dy - 8)
        ..cubicTo(c.dx + 14, c.dy - 18, c.dx + 15, c.dy - 38, c.dx, c.dy - 38)
        ..close();
      canvas
        ..drawShadow(pin, LLColors.deepShadow, 5, true)
        ..drawPath(pin, Paint()..color = LLColors.lifeRed)
        ..drawCircle(
          c.translate(0, -30),
          3,
          Paint()..color = LLColors.pureWhite,
        );
    }
  }

  void _donor(Canvas canvas, Size size) {
    const dropRect = Rect.fromLTWH(8, 4, 88, 120);
    final drop = _bloodDropPath(dropRect);
    canvas
      ..drawPath(
        drop,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .18),
      )
      ..save()
      ..clipPath(drop)
      ..drawRect(
        Rect.fromLTWH(
          dropRect.left,
          dropRect.top + dropRect.height * .58,
          dropRect.width,
          dropRect.height * .45,
        ),
        Paint()
          ..shader = const LinearGradient(
            colors: [
              LLColors.redTint50,
              LLColors.lifeRed,
              LLColors.deepCrimson,
            ],
          ).createShader(dropRect),
      )
      ..restore();
    final dropStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = LLColors.pureWhite.withValues(alpha: .9);
    canvas.drawPath(drop, dropStroke);
    final label = initials.isEmpty ? '•••' : initials;
    _drawText(
      canvas,
      label,
      const Offset(25, 55),
      22,
      LLColors.pureWhite,
      bold: true,
    );
    // The map alone is transformed; initials must stay anchored in the drop.
    canvas
      ..save()
      ..translate(size.width * .48, 14);
    _map(
      canvas,
      Size(size.width * .52, size.height * .72),
      areaEnabled: false,
      liveEnabled: false,
    );
    canvas.restore();
  }

  void _blood(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(18, 4, size.width - 36, size.height - 8);
    final drop = _bloodDropPath(rect);
    canvas
      ..drawShadow(drop, LLColors.deepShadow, 14, true)
      ..drawPath(
        drop,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .13),
      );
    if (bloodGroup != null) {
      canvas
        ..save()
        ..clipPath(drop);
      final liquid = Path()
        ..moveTo(rect.left, rect.top + rect.height * .61)
        ..quadraticBezierTo(
          rect.left + rect.width * .32,
          rect.top + rect.height * .48,
          rect.center.dx,
          rect.top + rect.height * .59,
        )
        ..quadraticBezierTo(
          rect.right - rect.width * .3,
          rect.top + rect.height * .7,
          rect.right,
          rect.top + rect.height * .54,
        )
        ..lineTo(rect.right, rect.bottom)
        ..lineTo(rect.left, rect.bottom)
        ..close();
      canvas
        ..drawPath(
          liquid,
          Paint()
            ..shader = const LinearGradient(
              colors: [
                LLColors.redTint50,
                LLColors.lifeRed,
                LLColors.deepCrimson,
              ],
            ).createShader(rect),
        )
        ..restore();
    }
    canvas
      ..drawPath(
        drop,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = LLColors.pureWhite.withValues(alpha: .9),
      )
      ..drawLine(
        Offset(rect.left + 24, rect.top + rect.height * .34),
        Offset(rect.left + 18, rect.top + rect.height * .52),
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .9)
          ..strokeWidth = 2.5
          ..strokeCap = StrokeCap.round,
      );
    _drawText(
      canvas,
      bloodGroup ?? '?',
      Offset(rect.center.dx, rect.top + rect.height * .6),
      bloodGroup == null ? 40 : 28,
      LLColors.pureWhite,
      centered: true,
      bold: true,
    );
  }

  Path _bloodDropPath(Rect rect) => Path()
    ..moveTo(rect.center.dx, rect.top)
    ..cubicTo(
      rect.left + rect.width * .35,
      rect.top + rect.height * .34,
      rect.left,
      rect.top + rect.height * .55,
      rect.left,
      rect.top + rect.height * .68,
    )
    ..cubicTo(
      rect.left,
      rect.bottom,
      rect.right,
      rect.bottom,
      rect.right,
      rect.top + rect.height * .68,
    )
    ..cubicTo(
      rect.right,
      rect.top + rect.height * .55,
      rect.left + rect.width * .65,
      rect.top + rect.height * .34,
      rect.center.dx,
      rect.top,
    )
    ..close();

  void _drawText(
    Canvas canvas,
    String text,
    Offset position,
    double size,
    Color color, {
    bool centered = false,
    bool bold = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: size,
          fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
          fontFamily: 'Plus Jakarta Sans',
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: centered ? TextAlign.center : TextAlign.start,
    )..layout();
    painter.paint(
      canvas,
      centered ? position.translate(-painter.width / 2, 0) : position,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroObjectPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.phase != phase ||
      oldDelegate.readProgress != readProgress ||
      oldDelegate.areaEnabled != areaEnabled ||
      oldDelegate.liveEnabled != liveEnabled ||
      oldDelegate.initials != initials ||
      oldDelegate.bloodGroup != bloodGroup;
}
