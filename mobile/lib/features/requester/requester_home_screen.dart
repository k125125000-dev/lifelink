import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../core/text/sample_copy.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-003: requester landing screen and first step of the sample journey.
class RequesterHomeScreen extends StatefulWidget {
  const RequesterHomeScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequesterHomeScreen> createState() => _RequesterHomeScreenState();
}

class _RequesterHomeScreenState extends State<RequesterHomeScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: LLMotion.hero,
  );
  late String _state = widget.state;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (LLMotionPreferences.shouldDisableAnimations(context)) {
      _pulse
        ..stop()
        ..value = 0;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLoading = _state == 'loading';
    final isError = _state == 'error';
    final isOffline = _state == 'offline';
    final isEmpty = _state == 'empty';
    final isLimited = _state == 'limit';
    final hasActiveRequest = _state == 'active';

    final store = DemoStoreScope.of(context);
    final isUrdu = Localizations.localeOf(context).languageCode == 'ur';
    final profileName = store.mapValue('profile')['name'] as String? ?? '';
    final displayName = localizedSample(profileName, urdu: isUrdu);
    final greetingWord = l10n.text('requesterGreetingWord');
    final greeting = displayName.isEmpty
        ? greetingWord
        : isUrdu
        ? '$greetingWord، $displayName'
        : '$greetingWord, $displayName';
    final ink = Theme.of(context).colorScheme.onSurface;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: isLoading
            ? _loadingBody(l10n)
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  LLSpacing.screen,
                  24,
                  LLSpacing.screen,
                  LLSpacing.screen,
                ),
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              greeting,
                              textScaler: TextScaler.linear(
                                MediaQuery.textScalerOf(context)
                                    .scale(1)
                                    .clamp(1, 1.35),
                              ),
                              style: TextStyle(
                                color: ink,
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                                height: isUrdu ? 2 : 1.35,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.text('requesterHomeIntro'),
                              textScaler: TextScaler.linear(
                                MediaQuery.textScalerOf(context)
                                    .scale(1)
                                    .clamp(1, 1.4),
                              ),
                              style: TextStyle(
                                color: ink.withValues(alpha: .78),
                                fontSize: 15,
                                height: isUrdu ? 1.9 : 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.text('inbox'),
                        onPressed: () =>
                            context.go(LLRoutePaths.mobileScreen('G-11')),
                        icon: const Icon(Icons.notifications_none),
                      ),
                    ],
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  LLBanner(
                    message: l10n.text('requesterSampleLabel'),
                    kind: LLBannerKind.info,
                  ),
                  if (isOffline) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    LLBanner(
                      message: l10n.text('requesterOffline'),
                      kind: LLBannerKind.offline,
                    ),
                  ],
                  if (isError) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    LLBanner(
                      message: l10n.text('error'),
                      kind: LLBannerKind.error,
                    ),
                    const SizedBox(height: LLSpacing.cardGap),
                    LLButton(
                      label: l10n.text('requesterTryAgain'),
                      icon: Icons.refresh,
                      variant: LLButtonVariant.outline,
                      onPressed: () => setState(() => _state = 'success'),
                    ),
                  ],
                  const SizedBox(height: LLSpacing.cardGap),
                  _hero(l10n, enabled: !isLimited),
                  const SizedBox(height: LLSpacing.cardGap),
                  if (isLimited)
                    _limitCard(l10n)
                  else if (hasActiveRequest)
                    _activeRequestCard(l10n)
                  else if (isEmpty)
                    LLEmptyState(
                      title: l10n.text('requesterNoRequests'),
                      message: l10n.text('requesterNoRequestsBody'),
                      icon: Icons.bloodtype_outlined,
                    ),
                  if (!isLimited) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    _recentCard(l10n, showHospitals: !isEmpty),
                  ],
                ],
              ),
      ),
      bottomNavigationBar: LLBottomNav(
        selectedIndex: 0,
        labels: [
          l10n.text('home'),
          l10n.text('activity'),
          l10n.text('needBlood'),
          l10n.text('inbox'),
          l10n.text('profile'),
        ],
        onDestinationSelected: _openTab,
      ),
    );
  }

  Widget _loadingBody(AppLocalizations l10n) => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      Semantics(
        liveRegion: true,
        label: l10n.text('loading'),
        child: const LLSkeleton(height: 56, radius: LLRadii.card),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      const LLSkeleton(height: 220, radius: LLRadii.card),
      const SizedBox(height: LLSpacing.cardGap),
      const LLSkeleton(height: 116, radius: LLRadii.card),
      const SizedBox(height: LLSpacing.cardGap),
      const LLSkeleton(height: 56, radius: LLRadii.card),
    ],
  );

  Widget _hero(AppLocalizations l10n, {required bool enabled}) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final dropSize = textScale >= 1.5 ? 232.0 : LLSpacing.heroLarge;
    return Container(
      height: 390,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const RadialGradient(
          center: Alignment(0, -.3),
          radius: .95,
          colors: [LLColors.lifeRed, LLColors.deepCrimson, LLColors.deepShadow],
          stops: [0, .65, 1],
        ),
        border: Border.all(color: LLColors.pureWhite.withValues(alpha: .18)),
        boxShadow: [
          BoxShadow(
            color: LLColors.deepCrimson.withValues(alpha: .33),
            blurRadius: 36,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Center(
        child: AnimatedBuilder(
          animation: _pulse,
          builder: (context, child) =>
              Transform.scale(scale: 1 + (_pulse.value * 0.04), child: child),
          child: _RequesterDropButton(
            label: l10n.text('requesterNeedBlood'),
            dimension: dropSize,
            enabled: enabled,
            onTap: enabled
                ? () => context.go(LLRoutePaths.mobileScreen('R-02'))
                : null,
          ),
        ),
      ),
    );
  }

  Widget _activeRequestCard(AppLocalizations l10n) => LLCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.hourglass_top, color: LLColors.lifeRed),
            const SizedBox(width: LLSpacing.unit),
            Expanded(
              child: Text(
                l10n.text('requesterSampleActive'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: LLSpacing.unit),
        Text(
          isolateValueRuns(l10n.text('requesterActiveDetails')),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: LLSpacing.unit),
        Text(
          l10n.text('requesterPendingVerification'),
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: LLSpacing.cardGap),
        LLButton(
          label: l10n.text('requesterViewRequest'),
          icon: Icons.timeline,
          variant: LLButtonVariant.outline,
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-06')),
        ),
      ],
    ),
  );

  Widget _limitCard(AppLocalizations l10n) => LLCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.info_outline, color: LLColors.deepCrimson),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Text(
                l10n.text('requesterLimitTitle'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
        const SizedBox(height: LLSpacing.unit),
        Text(l10n.text('requesterLimitBody')),
        const SizedBox(height: LLSpacing.cardGap),
        LLButton(
          label: l10n.text('requesterViewRequests'),
          icon: Icons.list_alt,
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-11')),
        ),
      ],
    ),
  );

  /// The design's bottom card: recent hospitals as pills, the help row and
  /// the medical disclaimer link in one 24-radius glass card.
  Widget _recentCard(AppLocalizations l10n, {required bool showHospitals}) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onSurface;
    final dark = theme.brightness == Brightness.dark;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget hospitalChip(String label) => Material(
      color: ink.withValues(alpha: dark ? .14 : .06),
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: () => context.go(LLRoutePaths.mobileScreen('R-02')),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              color: ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: LLColors.pureWhite.withValues(alpha: dark ? .08 : .93),
        border: Border.all(color: ink.withValues(alpha: .12)),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: LLColors.deepCrimson.withValues(alpha: .15),
            blurRadius: 26,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showHospitals)
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${l10n.text('requesterRecentLabel')}:',
                  style: TextStyle(color: ink, fontSize: 15),
                ),
                hospitalChip(l10n.text('requesterSampleHospital1')),
                hospitalChip(l10n.text('requesterSampleHospital2')),
              ],
            ),
          if (showHospitals) const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => context.go(LLRoutePaths.mobileScreen('G-17')),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  const Icon(
                    Icons.help_outline,
                    color: LLColors.lifeRed,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.text('requesterNeedHelp'),
                          style: TextStyle(
                            color: ink,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.text('requesterOpenHelp'),
                          style: TextStyle(
                            color: ink.withValues(alpha: .78),
                            fontSize: 15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Transform.scale(
                    scaleX: rtl ? -1 : 1,
                    child: const Icon(Icons.arrow_forward, size: 18),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () => _showDisclaimer(l10n),
            style: TextButton.styleFrom(
              foregroundColor: ink,
              minimumSize: const Size(48, 48),
              padding: EdgeInsets.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              l10n.text('requesterDisclaimer'),
              style: const TextStyle(
                decoration: TextDecoration.underline,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showDisclaimer(AppLocalizations l10n) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.text('requesterDisclaimer')),
      content: Text(l10n.text('requesterDisclaimerBody')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.text('requesterClose')),
        ),
      ],
    ),
  );

  void _openTab(int index) {
    final screenId = switch (index) {
      0 => 'R-01',
      1 => 'R-11',
      2 => 'R-02',
      3 => 'G-11',
      _ => 'G-12',
    };
    context.go(LLRoutePaths.mobileScreen(screenId));
  }
}

class _RequesterDropButton extends StatelessWidget {
  const _RequesterDropButton({
    required this.label,
    required this.enabled,
    required this.onTap,
    this.dimension = LLSpacing.heroLarge,
  });

  final String label;
  final bool enabled;
  final VoidCallback? onTap;
  final double dimension;

  @override
  Widget build(BuildContext context) {
    final isUrdu =
        Localizations.localeOf(context).languageCode == 'ur';
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: Tooltip(
        message: label,
        child: SizedBox.square(
          dimension: dimension,
          child: ClipPath(
            clipper: _DropClipper(),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                child: CustomPaint(
                  painter: const _LiquidDropPainter(),
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        LLSpacing.unit,
                        dimension * .30,
                        LLSpacing.unit,
                        LLSpacing.cardGap,
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.favorite_rounded,
                              color: LLColors.pureWhite,
                              size: 18,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textScaler: TextScaler.linear(
                                MediaQuery.textScalerOf(context)
                                    .scale(1)
                                    .clamp(.8, 1.15),
                              ),
                              style: TextStyle(
                                color: LLColors.pureWhite,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: isUrdu ? 1.6 : 1.2,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DropClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..moveTo(size.width / 2, 0)
    ..cubicTo(
      size.width * .42,
      size.height * .2,
      size.width * .08,
      size.height * .46,
      size.width * .08,
      size.height * .66,
    )
    ..cubicTo(
      size.width * .08,
      size.height * .88,
      size.width * .26,
      size.height,
      size.width / 2,
      size.height,
    )
    ..cubicTo(
      size.width * .74,
      size.height,
      size.width * .92,
      size.height * .88,
      size.width * .92,
      size.height * .66,
    )
    ..cubicTo(
      size.width * .92,
      size.height * .46,
      size.width * .58,
      size.height * .2,
      size.width / 2,
      0,
    )
    ..close();

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _LiquidDropPainter extends CustomPainter {
  const _LiquidDropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = _DropClipper().getClip(size);
    canvas.drawShadow(path, LLColors.deepShadow, LLSpacing.cardGap, true);
    final fill = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.3, -.3),
        radius: .8,
        colors: [Color(0xFFDF7D7F), LLColors.lifeRed, LLColors.deepCrimson],
        stops: [0, .45, 1],
      ).createShader(Offset.zero & size);
    canvas.drawPath(path, fill);

    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = LLSpacing.unit
      ..color = LLColors.pureWhite.withValues(alpha: .4);
    canvas.drawPath(path, edge);

    final highlight = Path()
      ..moveTo(size.width * .42, size.height * .1)
      ..cubicTo(
        size.width * .25,
        size.height * .28,
        size.width * .2,
        size.height * .4,
        size.width * .24,
        size.height * .53,
      );
    canvas.drawPath(
      highlight,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = LLSpacing.cardGap
        ..color = LLColors.pureWhite.withValues(alpha: .28),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
