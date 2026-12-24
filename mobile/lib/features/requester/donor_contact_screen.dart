import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-LIVE-003: disclosure-gated, Demo-only accepted-donor contact card.
class DonorContactScreen extends StatefulWidget {
  const DonorContactScreen({super.key, this.state = 'accepted'});

  final String state;

  @override
  State<DonorContactScreen> createState() => _DonorContactScreenState();
}

class _DonorContactScreenState extends State<DonorContactScreen> {
  Map<String, Object?> _request = <String, Object?>{};
  String _bloodGroup = 'A+';
  bool _hydrated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _request = store.mapValue('activeRequest');
    _bloodGroup = store.mapValue('profile')['bloodGroup'] as String? ?? 'A+';
    _hydrated = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('donorContactTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 220, radius: LLRadii.card),
        ),
      );
    }
    final persistedStatus = _request['state'] as String?;
    final status =
        persistedStatus ??
        (widget.state == 'success' ? 'submitted' : widget.state);
    final requestOpen = !const {
      'fulfilled',
      'cancelled',
      'closed',
      'expired',
      'rejected',
    }.contains(status);
    final allowed =
        requestOpen &&
        const {'accepted', 'on_the_way', 'arrived'}.contains(status);

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('donorContactTitle'),
        leading: IconButton(
          tooltip: l10n.text('liveMapTitle'),
          onPressed: () =>
              context.go(LLRoutePaths.mobileScreen('R-08?state=$status')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            LLBanner(
              message: l10n.text('requesterSampleLabel'),
              kind: LLBannerKind.info,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            if (!allowed)
              LLEmptyState(
                title: l10n.text('donorContactTitle'),
                message: l10n.text('donorContactUnavailable'),
                icon: Icons.lock_outline,
                action: TextButton.icon(
                  onPressed: () => context.go(
                    LLRoutePaths.mobileScreen('R-07?state=$status'),
                  ),
                  icon: const Icon(Icons.timeline),
                  label: Text(l10n.text('statusTimelineTitle')),
                ),
              )
            else ...[
              _heroCard(l10n),
              const SizedBox(height: LLSpacing.cardGap),
              LLCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.schedule_outlined),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(child: Text(l10n.text('sampleEtaOnly'))),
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
                    Expanded(child: Text(l10n.text('donorContactDemo'))),
                  ],
                ),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              LLButton(
                label: l10n.text('callSampleDonor'),
                icon: Icons.phone_outlined,
                variant: LLButtonVariant.emergency,
                onPressed: () => _showDemoContact(l10n),
              ),
              const SizedBox(height: LLSpacing.unit),
              LLButton(
                label: l10n.text('messageSampleDonor'),
                icon: Icons.chat_bubble_outline,
                variant: LLButtonVariant.outline,
                onPressed: () => _showDemoContact(l10n),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              TextButton.icon(
                onPressed: () =>
                    context.go(LLRoutePaths.mobileScreen('R-08?state=$status')),
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.text('liveMapTitle')),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _heroCard(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.all(LLSpacing.screen),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.sheetTop),
      gradient: const RadialGradient(
        center: Alignment.topRight,
        radius: 1.25,
        colors: [LLColors.redTint25, LLColors.deepCrimson, LLColors.deepShadow],
      ),
      boxShadow: const [
        BoxShadow(
          color: LLColors.redGlowShadow,
          blurRadius: 28,
          offset: Offset(0, 14),
        ),
      ],
    ),
    child: Column(
      children: [
        const CircleAvatar(
          radius: LLSpacing.heroIcon,
          backgroundColor: LLColors.pureWhite,
          child: Icon(
            Icons.person_outline,
            color: LLColors.lifeRed,
            size: LLSpacing.heroIcon,
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Text(
          l10n.text('sampleDonorProfile'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: LLColors.pureWhite,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Chip(
          avatar: const Icon(Icons.verified_outlined, color: LLColors.lifeRed),
          label: Text(
            '${ltrIsolate(_bloodGroup)} · ${l10n.text('sampleVerifiedGroup')}',
          ),
          backgroundColor: LLColors.pureWhite,
        ),
      ],
    ),
  );

  Future<void> _showDemoContact(AppLocalizations l10n) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(l10n.text('donorContactTitle')),
      content: Text(l10n.text('donorContactDemo')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(l10n.text('success')),
        ),
      ],
    ),
  );
}
