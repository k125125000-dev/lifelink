import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_tokens.dart';
import '../design_system/motion_preferences.dart';
import '../design_system/motion_tokens.dart';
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
            const Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 156,
              child: CustomPaint(painter: _SplashWavePainter()),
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
                                boxShadow: const [
                                  BoxShadow(
                                    color: LLColors.redGlowShadow,
                                    blurRadius: 40,
                                    spreadRadius: 5,
                                  ),
                                  BoxShadow(
                                    color: Color(0x99000000),
                                    blurRadius: 28,
                                    offset: Offset(0, 18),
                                  ),
                                ],
                              ),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  const Icon(
                                    Icons.favorite_rounded,
                                    size: 77,
                                    color: LLColors.lifeRed,
                                    shadows: [
                                      Shadow(
                                        color: LLColors.redGlowShadow,
                                        blurRadius: 20,
                                      ),
                                    ],
                                  ),
                                  Positioned(
                                    bottom: 22,
                                    child: Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: LLColors.pureWhite,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: LLColors.deepCrimson,
                                          width: 2,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.monitor_heart_outlined,
                                        color: LLColors.lifeRed,
                                        size: 25,
                                      ),
                                    ),
                                  ),
                                  const Positioned(
                                    top: 25,
                                    right: 24,
                                    child: Icon(
                                      Icons.bloodtype_rounded,
                                      color: LLColors.deepCrimson,
                                      size: 22,
                                    ),
                                  ),
                                ],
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
                          const SizedBox(
                            width: 120,
                            height: 28,
                            child: CustomPaint(
                              painter: _SplashHeartbeatPainter(),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            isUrdu ? 'ڈیمو سیشن تیار ہے' : 'Demo session ready',
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: LLColors.pureWhite.withValues(
                                    alpha: .8,
                                  ),
                                ),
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
                            onPressed: () =>
                                context.go(LLRoutePaths.mobileScreen('G-02')),
                          ),
                          TextButton(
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
  const _SplashHeartbeatPainter();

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
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
    canvas.drawPath(
      wave,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x88C20303), Color(0xFFF00000)],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
