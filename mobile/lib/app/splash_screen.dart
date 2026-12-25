import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_tokens.dart';
import '../design_system/motion_preferences.dart';
import '../design_system/motion_tokens.dart';
import '../design_system/quality/canvas_kit.dart';
import '../design_system/quality/depth.dart';
import '../design_system/quality/motion_widgets.dart';
import '../design_system/widgets/foundation_widgets.dart';
import '../l10n/app_localizations.dart';
import 'app_routes.dart';

/// FR-GEN-001: branded, calm entry with an explicit Demo path.
class LifeLinkSplashScreen extends StatefulWidget {
  const LifeLinkSplashScreen({super.key});

  @override
  State<LifeLinkSplashScreen> createState() => _LifeLinkSplashScreenState();
}

class _LifeLinkSplashScreenState extends State<LifeLinkSplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: LLMotion.hero,
  );
  bool _hasStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (LLMotionPreferences.shouldDisableAnimations(context)) {
      _controller.value = 1;
      _hasStarted = true;
    } else if (!_hasStarted) {
      _hasStarted = true;
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isUrdu(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ur';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isUrdu = _isUrdu(context);
    return Scaffold(
      backgroundColor: LLColors.deepShadow,
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -.38),
            radius: 1.3,
            colors: [LLColors.deepCrimson, LLColors.deepShadow],
          ),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: const Alignment(0, -.55),
                      radius: .95,
                      colors: [
                        LLColors.lifeRed.withValues(alpha: .2),
                        LLColors.lifeRed.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const Positioned.fill(child: LLGrainOverlay()),
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 156,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: LLColors.redGlowShadow,
                      blurRadius: 34,
                      spreadRadius: 4,
                      offset: Offset(0, -6),
                    ),
                  ],
                ),
                child: CustomPaint(painter: _SplashWavePainter()),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: LLSpacing.screen,
                    vertical: 24,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: FadeTransition(
                      opacity: CurvedAnimation(
                        parent: _controller,
                        curve: LLMotion.decelerate,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Semantics(
                            image: true,
                            label: l10n.text('appName'),
                            child: Container(
                              width: 136,
                              height: 136,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                gradient: const LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    LLColors.pureWhite,
                                    LLColors.pearlMist,
                                  ],
                                ),
                                border: Border.all(
                                  color: LLColors.pureWhite.withValues(
                                    alpha: .8,
                                  ),
                                  width: 1.5,
                                ),
                                boxShadow: [
                                  const BoxShadow(
                                    color: LLColors.redGlowShadow,
                                    blurRadius: 40,
                                    spreadRadius: 5,
                                  ),
                                  BoxShadow(
                                    color: LLColors.deepShadow.withValues(
                                      alpha: .6,
                                    ),
                                    blurRadius: 28,
                                    offset: const Offset(0, 18),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(30),
                                child: Image.asset(
                                  'assets/brand/lifelink-logo.webp',
                                  fit: BoxFit.cover,
                                  excludeFromSemantics: true,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 26),
                          Text.rich(
                            const TextSpan(
                              children: [
                                TextSpan(
                                  text: 'Life',
                                  style: TextStyle(color: LLColors.lifeRed),
                                ),
                                TextSpan(
                                  text: 'Link',
                                  style: TextStyle(color: LLColors.pureWhite),
                                ),
                              ],
                            ),
                            style: Theme.of(context).textTheme.displaySmall
                                ?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1.4,
                                  height: 1,
                                ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.text('tagline'),
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: LLColors.pureWhite.withValues(
                                    alpha: .9,
                                  ),
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                          const SizedBox(height: 24),
                          SizedBox(
                            width: 120,
                            height: 28,
                            child: AnimatedBuilder(
                              animation: _controller,
                              builder: (context, _) => CustomPaint(
                                painter: _SplashHeartbeatPainter(
                                  progress: Curves.easeOutCubic.transform(
                                    _controller.value,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          _SplashStatusChip(
                            label: isUrdu
                                ? 'ڈیمو سیشن تیار ہے'
                                : 'Demo session ready',
                          ),
                          if (kDebugMode) ...[
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () =>
                                  context.go(LLRoutePaths.catalogue),
                              child: Text(l10n.text('debugCatalogue')),
                            ),
                          ],
                          const SizedBox(height: 20),
                          LLButton(
                            label: isUrdu ? 'جاری رکھیں' : 'Continue',
                            icon: Icons.arrow_forward_rounded,
                            // Nastaliq ink reaches outside its line box.
                            padding: isUrdu
                                ? const EdgeInsets.symmetric(
                                    horizontal: 24,
                                    vertical: 14,
                                  )
                                : null,
                            onPressed: () =>
                                context.go(LLRoutePaths.mobileScreen('G-02')),
                          ),
                          if (isUrdu) const SizedBox(height: 12),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: LLColors.pureWhite.withValues(
                                alpha: .88,
                              ),
                            ),
                            onPressed: () =>
                                context.go(LLRoutePaths.mobileScreen('G-04')),
                            child: Text(
                              isUrdu
                                  ? 'ڈیمو بطور مہمان دیکھیں'
                                  : 'Continue as guest · Demo',
                              style: const TextStyle(color: LLColors.pureWhite),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SplashHeartbeatPainter extends CustomPainter {
  const _SplashHeartbeatPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * .55)
      ..lineTo(size.width * .32, size.height * .55)
      ..lineTo(size.width * .39, size.height * .28)
      ..lineTo(size.width * .48, size.height * .84)
      ..lineTo(size.width * .56, size.height * .48)
      ..lineTo(size.width, size.height * .48);
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .38)
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..drawPath(
        path,
        Paint()
          ..color = LLColors.pureWhite
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    if (progress <= 0 || progress >= 1) return;
    final metrics = path.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * progress),
      Paint()
        ..color = LLColors.lifeRed
        ..strokeWidth = 3.4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_SplashHeartbeatPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _SplashWavePainter extends CustomPainter {
  const _SplashWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final wave = Path()
      ..moveTo(0, size.height * .24)
      ..cubicTo(
        size.width * .24,
        size.height * .08,
        size.width * .36,
        size.height * .36,
        size.width * .58,
        size.height * .22,
      )
      ..cubicTo(
        size.width * .78,
        size.height * .08,
        size.width * .85,
        size.height * .32,
        size.width,
        size.height * .2,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        wave,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              LLColors.lifeRed.withValues(alpha: .55),
              LLColors.lifeRed,
              LLColors.deepCrimson,
            ],
            stops: const [0, .55, 1],
          ).createShader(Offset.zero & size),
      )
      ..drawPath(
        Path()
          ..moveTo(0, size.height * .24)
          ..cubicTo(
            size.width * .24,
            size.height * .08,
            size.width * .36,
            size.height * .36,
            size.width * .58,
            size.height * .22,
          )
          ..cubicTo(
            size.width * .78,
            size.height * .08,
            size.width * .85,
            size.height * .32,
            size.width,
            size.height * .2,
          ),
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.4,
      );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Frosted status pill with a live dot, used on the splash screen.
class _SplashStatusChip extends StatelessWidget {
  const _SplashStatusChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.pill),
      color: LLColors.pureWhite.withValues(alpha: .08),
    ),
    child: LLRimBorder(
      radius: LLRadii.pill,
      strength: 1.6,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LLSpacing.cardGap,
          vertical: 6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            LLPulse(
              amount: .25,
              child: Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: LLColors.lifeRed,
                  boxShadow: [
                    BoxShadow(
                      color: LLColors.redGlowShadow,
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: LLColors.pureWhite.withValues(alpha: .86),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
