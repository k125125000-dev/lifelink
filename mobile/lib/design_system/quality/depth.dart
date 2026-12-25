import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../design_tokens.dart';
import 'canvas_kit.dart';

/// Layered depth presets. One soft ambient shadow plus one tight contact
/// shadow reads as real elevation; a single big blur reads as a sticker.
abstract final class LLElevation {
  static List<BoxShadow> get card => const [
    BoxShadow(
      color: LLColors.shadowSoft,
      blurRadius: 18,
      spreadRadius: -6,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: LLColors.shadowSoft,
      blurRadius: 3,
      offset: Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get raised => const [
    BoxShadow(
      color: LLColors.shadowSoft,
      blurRadius: 32,
      spreadRadius: -8,
      offset: Offset(0, 16),
    ),
    BoxShadow(
      color: LLColors.shadowSoft,
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static List<BoxShadow> glow(
    Color color, {
    double opacity = .34,
    double blur = 24,
    Offset offset = const Offset(0, 10),
    double spread = -4,
  }) => [
    BoxShadow(
      color: color.withValues(alpha: opacity),
      blurRadius: blur,
      spreadRadius: spread,
      offset: offset,
    ),
  ];

  /// The red key light the prototype puts behind hero art and the centre
  /// action.
  static List<BoxShadow> get heroGlow => const [
    BoxShadow(
      color: LLColors.redGlowShadow,
      blurRadius: 28,
      spreadRadius: 2,
      offset: Offset(0, 10),
    ),
    BoxShadow(
      color: LLColors.shadowSoft,
      blurRadius: 10,
      offset: Offset(0, 4),
    ),
  ];
}

/// A 1px rim light that follows the top-left light source and warms to red on
/// the bottom-right. This is what makes glass panels read as glass.
class LLRimBorder extends StatelessWidget {
  const LLRimBorder({
    super.key,
    required this.child,
    this.radius = LLRadii.card,
    this.strength = 1,
  });

  final Widget child;
  final double radius;
  final double strength;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      child,
      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(
            painter: _RimPainter(
              radius: radius,
              strength: strength,
              dark: Theme.of(context).brightness == Brightness.dark,
            ),
          ),
        ),
      ),
    ],
  );
}

class _RimPainter extends CustomPainter {
  const _RimPainter({
    required this.radius,
    required this.strength,
    required this.dark,
  });

  final double radius;
  final double strength;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      bounds.deflate(.5),
      Radius.circular(radius),
    );
    final shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        LLColors.pureWhite.withValues(alpha: (dark ? .22 : .55) * strength),
        LLColors.pureWhite.withValues(alpha: .02 * strength),
        LLColors.lifeRed.withValues(alpha: (dark ? .28 : .16) * strength),
      ],
      stops: const [0, .45, 1],
    ).createShader(bounds);
    canvas.drawRRect(
      rrect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..shader = shader,
    );
  }

  @override
  bool shouldRepaint(_RimPainter oldDelegate) =>
      oldDelegate.strength != strength ||
      oldDelegate.dark != dark ||
      oldDelegate.radius != radius;
}

/// Cinematic ambient light for the whole app: a warm top glow, a soft vignette
/// and fine grain. Painted above the screen so it also warms surfaces that set
/// their own background.
class LLAtmosphere extends StatelessWidget {
  const LLAtmosphere({super.key, required this.child, this.strength = 1});

  final Widget child;
  final double strength;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        IgnorePointer(
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _AtmospherePainter(
                tint: theme.colorScheme.primary,
                shadow: LLColors.deepShadow,
                dark: theme.brightness == Brightness.dark,
                strength: strength,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _AtmospherePainter extends CustomPainter {
  const _AtmospherePainter({
    required this.tint,
    required this.shadow,
    required this.dark,
    required this.strength,
  });

  final Color tint;
  final Color shadow;
  final bool dark;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final bounds = Offset.zero & size;
    final topGlow = ui.Gradient.radial(
      Offset(size.width * .5, -size.height * .18),
      size.width * 1.05,
      [
        tint.withValues(alpha: (dark ? .20 : .09) * strength),
        tint.withValues(alpha: 0),
      ],
    );
    canvas.drawRect(bounds, Paint()..shader = topGlow);

    final vignette = ui.Gradient.radial(
      Offset(size.width * .5, size.height * .45),
      size.longestSide * .78,
      [
        shadow.withValues(alpha: 0),
        shadow.withValues(alpha: .01 * strength),
        shadow.withValues(alpha: (dark ? .22 : .07) * strength),
      ],
      const [0, .62, 1],
    );
    canvas.drawRect(bounds, Paint()..shader = vignette);

    canvas.drawPicture(
      LLTexture.grain(
        size: size,
        color: (dark ? LLColors.pureWhite : LLColors.deepShadow).withValues(
          alpha: (dark ? .05 : .035) * strength,
        ),
      ),
    );
  }

  @override
  bool shouldRepaint(_AtmospherePainter oldDelegate) =>
      oldDelegate.dark != dark ||
      oldDelegate.strength != strength ||
      oldDelegate.tint != tint;
}
