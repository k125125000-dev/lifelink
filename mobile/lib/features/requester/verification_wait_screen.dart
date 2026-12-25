import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-011, 012: sample verification status, privacy and cancellation.
class VerificationWaitScreen extends StatefulWidget {
  const VerificationWaitScreen({super.key, this.state = 'waiting'});

  final String state;

  @override
  State<VerificationWaitScreen> createState() => _VerificationWaitScreenState();
}

class _VerificationWaitScreenState extends State<VerificationWaitScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _radar = AnimationController(
    vsync: this,
    duration: LLMotion.hero,
  );
  Map<String, Object?> _request = <String, Object?>{};
  bool _hydrated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (LLMotionPreferences.shouldDisableAnimations(context)) {
      _radar
        ..stop()
        ..value = 1;
    } else if (!_radar.isAnimating) {
      _radar.repeat();
    }
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _request = store.mapValue('activeRequest');
    _hydrated = true;
  }

  @override
  void dispose() {
    _radar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('verificationStatusTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 390, radius: LLRadii.card),
        ),
      );
    }
    final status = widget.state == 'success'
        ? (_request['state'] as String? ?? 'waiting')
        : widget.state;
    final detail = _statusDetail(l10n, status);
    final isEnded = const {
      'verified',
      'rejected',
      'cancelled',
    }.contains(status);
    final canCancel = !const {
      'fulfilled',
      'cancelled',
      'rejected',
    }.contains(status);
    final isDocumentPending =
        status == 'document pending' ||
        status == 'more info' ||
        (_request['documentAttached'] != true && status == 'waiting');
    final reducedMotion = LLMotionPreferences.shouldDisableAnimations(context);

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('verificationStatusTitle'),
        leading: IconButton(
          tooltip: l10n.text('requestReviewTitle'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-05')),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            tooltip: l10n.text('statusTimelineTitle'),
            onPressed: () => _openTimeline(status),
            icon: const Icon(Icons.timeline),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListView(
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
            const SizedBox(height: LLSpacing.cardGap),
            _statusHero(l10n, detail, status, reducedMotion),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('currentStatus'),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Text(
                    detail,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (!isEnded) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    Row(
                      children: [
                        const Icon(
                          Icons.hourglass_top,
                          color: LLColors.lifeRed,
                        ),
                        const SizedBox(width: LLSpacing.unit),
                        Expanded(child: Text(l10n.text('waitingLabel'))),
                      ],
                    ),
                    const SizedBox(height: LLSpacing.unit),
                    Text(
                      l10n.text('statusSampleLabel'),
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.privacy_tip_outlined),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(child: Text(l10n.text('liveSearchPrivacy'))),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            TextButton.icon(
              onPressed: () => _contactNotice(l10n),
              icon: const Icon(Icons.phone_outlined),
              label: Text(l10n.text('contactSampleBank')),
            ),
            if (isDocumentPending) ...[
              LLButton(
                label: l10n.text('requisitionTitle'),
                icon: Icons.description_outlined,
                variant: LLButtonVariant.outline,
                onPressed: () => context.go(
                  LLRoutePaths.mobileScreen('R-04?state=document%20pending'),
                ),
              ),
              const SizedBox(height: LLSpacing.unit),
            ],
            LLButton(
              label: l10n.text('seeStatusTimeline'),
              icon: Icons.timeline,
              onPressed: () => _openTimeline(status),
            ),
            if (canCancel) ...[
              const SizedBox(height: LLSpacing.unit),
              TextButton(
                onPressed: () => _confirmCancel(l10n),
                child: Text(l10n.text('cancelRequest')),
              ),
            ],
            if (status == 'verified') ...[
              const SizedBox(height: LLSpacing.unit),
              Text(
                l10n.text('sampleReviewWindow'),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _statusHero(
    AppLocalizations l10n,
    String detail,
    String status,
    bool reducedMotion,
  ) => Container(
    height: 330,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.sheetTop),
      gradient: const RadialGradient(
        center: Alignment.topRight,
        radius: 1.2,
        colors: [LLColors.redTint25, LLColors.deepCrimson, LLColors.deepShadow],
      ),
      boxShadow: const [
        BoxShadow(
          color: LLColors.redGlowShadow,
          blurRadius: 24,
          offset: Offset(0, 12),
        ),
      ],
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        if (!reducedMotion && !_isTerminal(status))
          for (var index = 0; index < 3; index++)
            AnimatedBuilder(
              animation: _radar,
              builder: (context, _) {
                final phase = (_radar.value + index / 3) % 1;
                final diameter = 84 + (phase * 190);
                return Container(
                  width: diameter,
                  height: diameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: LLColors.pureWhite.withValues(
                        alpha: (1 - phase) * .38,
                      ),
                      width: 2,
                    ),
                  ),
                );
              },
            ),
        Container(
          width: 112,
          height: 112,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              colors: [
                LLColors.pureWhite,
                LLColors.redTint25,
                LLColors.lifeRed,
              ],
            ),
            border: Border.all(color: LLColors.pureWhite, width: 3),
            boxShadow: const [
              BoxShadow(
                color: LLColors.deepShadow,
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Icon(
            _isTerminal(status)
                ? Icons.verified_outlined
                : Icons.local_hospital,
            size: 52,
            color: LLColors.deepCrimson,
          ),
        ),
        Positioned(
          left: LLSpacing.cardGap,
          right: LLSpacing.cardGap,
          bottom: LLSpacing.cardGap,
          child: Column(
            children: [
              Text(
                l10n.text('waitingLabel'),
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(color: LLColors.pureWhite),
              ),
              Text(
                detail,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: LLColors.pureWhite,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  String _statusDetail(AppLocalizations l10n, String status) =>
      switch (status) {
        'waiting' ||
        'submitted' ||
        'success' => l10n.text('verificationWaiting'),
        'document pending' => l10n.text('verificationDocumentPending'),
        'more info' => l10n.text('verificationMoreInfo'),
        'verified' ||
        'searching' ||
        'donors_alerted' => l10n.text('verificationVerified'),
        'rejected' => l10n.text('verificationRejected'),
        'paused' => l10n.text('verificationPaused'),
        'overdue' => l10n.text('verificationOverdue'),
        'slow' => l10n.text('verificationSlow'),
        'cancelled' => l10n.text('verificationCancelled'),
        'queued' || 'offline' => l10n.text('requestQueued'),
        _ => l10n.text('verificationWaiting'),
      };

  bool _isTerminal(String status) =>
      const {'verified', 'rejected', 'cancelled', 'fulfilled'}.contains(status);

  Future<void> _contactNotice(AppLocalizations l10n) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.text('contactSampleBank')),
      content: Text(l10n.text('demoContactNotice')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.text('success')),
        ),
      ],
    ),
  );

  Future<void> _confirmCancel(AppLocalizations l10n) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.text('cancelRequest')),
        content: Text(l10n.text('cancelRequestQuestion')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.text('keepRequest')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.text('confirmCancelRequest')),
          ),
        ],
      ),
    );
    if (confirm != true || !mounted) return;
    final store = DemoStoreScope.of(context);
    final request = {...store.mapValue('activeRequest'), 'state': 'cancelled'};
    store
      ..setValue('activeRequest', request)
      ..enqueue('request.cancel', payload: request)
      ..setValue('requests', [
        for (final entry in store.listValue('requests'))
          if (entry['idempotencyKey'] == request['idempotencyKey'])
            {...entry, 'state': 'cancelled'}
          else
            entry,
      ]);
    context.go(LLRoutePaths.mobileScreen('R-06?state=cancelled'));
  }

  void _openTimeline(String status) {
    final timelineState = switch (status) {
      'verified' => 'verified',
      'searching' || 'donors_alerted' => status,
      'accepted' || 'on_the_way' || 'arrived' || 'fulfilled' => status,
      _ => 'submitted',
    };
    context.go(LLRoutePaths.mobileScreen('R-07?state=$timelineState'));
  }
}
