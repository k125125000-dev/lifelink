import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../design_system/design_tokens.dart';
import '../design_system/motion_preferences.dart';
import '../design_system/motion_tokens.dart';
import '../design_system/widgets/foundation_widgets.dart';
import '../l10n/app_localizations.dart';
import 'app_routes.dart';

/// FR-GEN-001: branded, calm entry. Full onboarding is built in Milestone 2.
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
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.45),
            radius: 1.2,
            colors: [LLColors.deepCrimson, LLColors.deepShadow],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(LLSpacing.screen),
              child: FadeTransition(
                opacity: CurvedAnimation(
                  parent: _controller,
                  curve: LLMotion.decelerate,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Semantics(
                      image: true,
                      label: l10n.text('appName'),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(LLRadii.card),
                        child: Image.asset(
                          'assets/brand/lifelink-logo.webp',
                          width: 240,
                          height: 240,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: LLSpacing.cardGap),
                    Text(
                      l10n.text('appName'),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: LLColors.pureWhite,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: LLSpacing.unit),
                    Text(
                      l10n.text('tagline'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: LLColors.pureWhite,
                      ),
                    ),
                    if (kDebugMode) ...[
                      const SizedBox(height: LLSpacing.cardGap),
                      TextButton(
                        onPressed: () => context.go(LLRoutePaths.catalogue),
                        child: Text(l10n.text('debugCatalogue')),
                      ),
                    ],
                    const SizedBox(height: LLSpacing.unit),
                    const SizedBox(height: 20),
                    LLButton(
                      label: _isUrdu(context) ? 'جاری رکھیں' : 'Continue',
                      onPressed: () =>
                          context.go(LLRoutePaths.mobileScreen('G-02')),
                    ),
                    TextButton(
                      onPressed: () =>
                          context.go(LLRoutePaths.mobileScreen('G-04')),
                      child: Text(
                        _isUrdu(context)
                            ? 'ڈیمو بطور مہمان دیکھیں'
                            : 'Continue as guest · Demo',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
