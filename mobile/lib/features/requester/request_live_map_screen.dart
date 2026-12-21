import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-LIVE-006, FR-MAT-013: sample-only map, coarse-consent gate, no live SDK.
class RequestLiveMapScreen extends StatefulWidget {
  const RequestLiveMapScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequestLiveMapScreen> createState() => _RequestLiveMapScreenState();
}

class _RequestLiveMapScreenState extends State<RequestLiveMapScreen> {
  Map<String, Object?> _request = <String, Object?>{};
  bool _hydrated = false;
  bool _demoConsent = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _request = store.mapValue('activeRequest');
    _demoConsent = store.boolValue('demoDonorLocationConsent');
    _hydrated = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('liveMapTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 390, radius: LLRadii.card),
        ),
      );
    }
    final persistedStatus = _request['state'] as String?;
    final status =
        persistedStatus ??
        (widget.state == 'success' ? 'submitted' : widget.state);
    final accepted = const {
      'accepted',
      'on_the_way',
      'arrived',
    }.contains(status);
    final donorMarkerVisible = accepted && _demoConsent;
    final hospital =
        _request['hospital'] as String? ??
        l10n.text('requesterSampleHospital1');
    final error = widget.state == 'error';
    final offline = widget.state == 'offline';

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('liveMapTitle'),
        leading: IconButton(
          tooltip: l10n.text('statusTimelineTitle'),
          onPressed: () =>
              context.go(LLRoutePaths.mobileScreen('R-07?state=$status')),
          icon: const Icon(Icons.arrow_back),
        ),
        actions: [
          IconButton(
            tooltip: l10n.text('viewDonorContact'),
            onPressed: accepted ? () => _openContact(status) : null,
            icon: const Icon(Icons.person_outline),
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
            if (offline)
              Padding(
                padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                child: LLBanner(
                  message: l10n.text('requesterOffline'),
                  kind: LLBannerKind.offline,
                ),
              ),
            if (error)
              Padding(
                padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                child: LLBanner(
                  message: l10n.text('error'),
                  kind: LLBannerKind.error,
                ),
              ),
            const SizedBox(height: LLSpacing.cardGap),
            _mapPanel(
              l10n,
              hospital: hospital,
              accepted: accepted,
              showDonor: donorMarkerVisible,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('schematicMapLabel'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  Text(l10n.text('samplePartnerBankA')),
                  Text(l10n.text('sampleStockUnverified')),
                  const Divider(),
                  Text(l10n.text('samplePartnerBankB')),
                  Text(l10n.text('sampleStockNoLive')),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.unit),
            OutlinedButton.icon(
              onPressed: () => context.go(LLRoutePaths.mobileScreen('R-15')),
              icon: const Icon(Icons.inventory_2_outlined),
              label: Text(l10n.text('viewPartnerStock')),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.notifications_active_outlined),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.text('sampleAlertsCount')),
                        Text(l10n.text('sampleAlertsSimulated')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (accepted) ...[
              const SizedBox(height: LLSpacing.cardGap),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _demoConsent,
                title: Text(l10n.text('sampleLocationConsent')),
                subtitle: Text(l10n.text('sampleLocationRounded')),
                onChanged: (value) {
                  setState(() => _demoConsent = value);
                  store.setValue('demoDonorLocationConsent', value);
                },
              ),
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
              LLButton(
                label: l10n.text('acceptedDonorsTitle'),
                icon: Icons.people_outline,
                onPressed: _showAcceptedDonorSheet,
              ),
              const SizedBox(height: LLSpacing.unit),
              OutlinedButton.icon(
                onPressed: () => _openContact(status),
                icon: const Icon(Icons.person_outline),
                label: Text(l10n.text('openDonorContact')),
              ),
            ] else
              LLBanner(
                message: l10n.text('donorContactUnavailable'),
                kind: LLBannerKind.info,
              ),
            if (status == 'fulfilled') ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLButton(
                label: l10n.text('closeRequestFeedback'),
                icon: Icons.task_alt,
                variant: LLButtonVariant.emergency,
                onPressed: () => context.go(
                  LLRoutePaths.mobileScreen('R-10?state=fulfilled'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _mapPanel(
    AppLocalizations l10n, {
    required String hospital,
    required bool accepted,
    required bool showDonor,
  }) => ClipRRect(
    borderRadius: BorderRadius.circular(LLRadii.sheetTop),
    child: Container(
      height: 360,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDCE7D8), Color(0xFFC7D9D2), Color(0xFFE8E8D9)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _LiveMapRoadPainter()),
          ),
          PositionedDirectional(
            top: LLSpacing.cardGap,
            start: LLSpacing.cardGap,
            child: Chip(
              avatar: const Icon(Icons.info_outline, size: LLSpacing.cardGap),
              label: Text(l10n.text('schematicMapLabel')),
            ),
          ),
          Positioned(
            left: 28,
            top: 112,
            child: _mapPin(
              label: l10n.text('samplePartnerBankA'),
              icon: Icons.account_balance_outlined,
              color: LLColors.deepCrimson,
            ),
          ),
          Positioned(
            right: 26,
            top: 230,
            child: _mapPin(
              label: l10n.text('samplePartnerBankB'),
              icon: Icons.account_balance_outlined,
              color: LLColors.deepCrimson,
            ),
          ),
          Positioned(
            right: 22,
            top: 112,
            child: _mapPin(
              label: hospital,
              icon: Icons.local_hospital,
              color: LLColors.lifeRed,
            ),
          ),
          if (showDonor)
            Positioned(
              left: 140,
              bottom: 74,
              child: Tooltip(
                message: l10n.text('sampleLocationRounded'),
                child: Semantics(
                  label: l10n.text('sampleLocationRounded'),
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: LLColors.lifeRed,
                      shape: BoxShape.circle,
                      border: Border.all(color: LLColors.pureWhite, width: 3),
                      boxShadow: const [
                        BoxShadow(
                          color: LLColors.redGlowShadow,
                          blurRadius: 14,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          PositionedDirectional(
            bottom: LLSpacing.cardGap,
            start: LLSpacing.cardGap,
            end: LLSpacing.cardGap,
            child: Material(
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: .94),
              borderRadius: BorderRadius.circular(LLRadii.card),
              child: Padding(
                padding: const EdgeInsets.all(LLSpacing.cardGap),
                child: Row(
                  children: [
                    const Icon(Icons.route_outlined, color: LLColors.lifeRed),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(child: Text(l10n.text('sampleEtaOnly'))),
                  ],
                ),
              ),
            ),
          ),
          if (!accepted)
            Positioned.fill(
              child: IgnorePointer(
                child: ColoredBox(
                  color: LLColors.pureWhite.withValues(alpha: .08),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _mapPin({
    required String label,
    required IconData icon,
    required Color color,
  }) => Tooltip(
    message: label,
    child: Semantics(
      label: label,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: LLSpacing.heroIcon / 2,
            height: LLSpacing.heroIcon / 2,
            decoration: BoxDecoration(
              color: LLColors.pureWhite,
              borderRadius: BorderRadius.circular(LLRadii.pill),
              boxShadow: const [
                BoxShadow(color: LLColors.shadowSoft, blurRadius: 10),
              ],
            ),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: LLSpacing.unit),
          Container(
            constraints: const BoxConstraints(maxWidth: 116),
            padding: const EdgeInsets.symmetric(
              horizontal: LLSpacing.unit,
              vertical: LLSpacing.unit / 2,
            ),
            decoration: BoxDecoration(
              color: LLColors.pureWhite.withValues(alpha: .92),
              borderRadius: BorderRadius.circular(LLRadii.input),
            ),
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _showAcceptedDonorSheet() async {
    final l10n = AppLocalizations.of(context);
    final status = widget.state == 'success'
        ? (_request['state'] as String? ?? 'accepted')
        : widget.state;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.text('acceptedDonorsTitle'),
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: LLSpacing.cardGap),
              LLCard(
                child: Row(
                  children: [
                    const CircleAvatar(child: Icon(Icons.person_outline)),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(child: Text(l10n.text('sampleDonorProfile'))),
                    const Icon(
                      Icons.verified_outlined,
                      color: LLColors.lifeRed,
                    ),
                  ],
                ),
              ),
              Text(l10n.text('acceptedSampleDonorCount')),
              Text(l10n.text('sampleEtaOnly')),
              LLButton(
                label: l10n.text('openDonorContact'),
                icon: Icons.person_outline,
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _openContact(status);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openContact(String status) {
    final encoded = Uri.encodeQueryComponent(status);
    context.go(LLRoutePaths.mobileScreen('R-09?state=$encoded'));
  }
}

class _LiveMapRoadPainter extends CustomPainter {
  const _LiveMapRoadPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xBFFCF7FC)
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round;
    final fineLine = Paint()
      ..color = const Color(0x66370101)
      ..strokeWidth = 1.2;
    final roads = [
      [Offset(0, size.height * .26), Offset(size.width, size.height * .7)],
      [Offset(size.width * .22, 0), Offset(size.width * .54, size.height)],
      [Offset(size.width, size.height * .13), Offset(0, size.height * .84)],
    ];
    for (final points in roads) {
      canvas
        ..drawLine(points.first, points.last, roadPaint)
        ..drawLine(points.first, points.last, fineLine);
    }
  }

  @override
  bool shouldRepaint(covariant _LiveMapRoadPainter oldDelegate) => false;
}
