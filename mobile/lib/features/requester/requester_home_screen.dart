import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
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

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('requesterHomeTitle'),
        actions: [
          IconButton(
            tooltip: l10n.text('inbox'),
            onPressed: () => context.go(LLRoutePaths.mobileScreen('G-11')),
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: isLoading
            ? _loadingBody(l10n)
            : ListView(
                padding: const EdgeInsets.fromLTRB(
                  LLSpacing.screen,
                  8,
                  LLSpacing.screen,
                  LLSpacing.screen,
                ),
                children: [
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
                    LLButton(
                      label: l10n.text('requesterTryAgain'),
                      icon: Icons.refresh,
                      variant: LLButtonVariant.outline,
                      onPressed: () => setState(() => _state = 'success'),
                    ),
                  ],
                  const SizedBox(height: LLSpacing.cardGap),
                  Text(
                    l10n.text('requesterHomeIntro'),
                    style: Theme.of(context).textTheme.titleLarge,
                    textAlign: TextAlign.center,
                  ),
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
                  if (!isLimited && !isEmpty) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    _recentHospitals(l10n),
                  ],
                  const SizedBox(height: LLSpacing.cardGap),
                  _helpShortcut(l10n),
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

  Widget _hero(AppLocalizations l10n, {required bool enabled}) => LLGlassCard(
    padding: const EdgeInsets.all(LLSpacing.screen),
    child: Column(
      children: [
        SizedBox(
          height: LLSpacing.heroLarge + 28,
          child: Center(
            child: AnimatedBuilder(
              animation: _pulse,
              builder: (context, child) => Transform.scale(
                scale: 1 + (_pulse.value * 0.04),
                child: child,
              ),
              child: _RequesterDropButton(
                label: l10n.text('requesterNeedBlood'),
                enabled: enabled,
                onTap: enabled
                    ? () => context.go(LLRoutePaths.mobileScreen('R-02'))
                    : null,
              ),
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.unit),
        Text(
          l10n.text('requesterNeedBlood'),
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );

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
        Text(l10n.text('requesterActiveDetails')),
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

  Widget _recentHospitals(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        l10n.text('requesterRecentHospitals'),
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: LLSpacing.cardGap),
      for (final key in const [
        'requesterSampleHospital1',
        'requesterSampleHospital2',
      ]) ...[
        LLCard(
          onTap: () => context.go(LLRoutePaths.mobileScreen('R-02')),
          child: Row(
            children: [
              const Icon(
                Icons.local_hospital_outlined,
                color: LLColors.lifeRed,
              ),
              const SizedBox(width: LLSpacing.cardGap),
              Expanded(child: Text(l10n.text(key))),
              const Icon(Icons.chevron_right),
            ],
          ),
        ),
        const SizedBox(height: LLSpacing.unit),
      ],
    ],
  );

  Widget _helpShortcut(AppLocalizations l10n) => LLCard(
    child: Row(
      children: [
        const Icon(Icons.help_outline, color: LLColors.lifeRed),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.text('requesterNeedHelp')),
              Text(l10n.text('requesterOpenHelp')),
            ],
          ),
        ),
        IconButton(
          tooltip: l10n.text('requesterOpenHelp'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('G-17')),
          icon: const Icon(Icons.arrow_forward),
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
  });

  final String label;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: enabled,
    label: label,
    child: Tooltip(
      message: label,
      child: SizedBox.square(
        dimension: LLSpacing.heroLarge,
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
                    padding: const EdgeInsets.fromLTRB(
                      LLSpacing.unit,
                      LLSpacing.heroIcon,
                      LLSpacing.unit,
                      LLSpacing.cardGap,
                    ),
                    child: Text(
                      label,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: LLColors.pureWhite,
                        fontWeight: FontWeight.w800,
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
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [LLColors.redTint25, LLColors.lifeRed, LLColors.deepCrimson],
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
