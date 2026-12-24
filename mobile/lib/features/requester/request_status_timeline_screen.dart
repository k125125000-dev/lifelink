import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-013: requester-safe status timeline. Batch 6B source is absent;
/// this screen uses the SRS transition list and the LifeLink visual language.
class RequestStatusTimelineScreen extends StatefulWidget {
  const RequestStatusTimelineScreen({super.key, this.state = 'submitted'});

  final String state;

  @override
  State<RequestStatusTimelineScreen> createState() =>
      _RequestStatusTimelineScreenState();
}

class _RequestStatusTimelineScreenState
    extends State<RequestStatusTimelineScreen> {
  static const _states = [
    'submitted',
    'verified',
    'searching',
    'donors_alerted',
    'accepted',
    'on_the_way',
    'arrived',
    'fulfilled',
  ];

  Map<String, Object?> _request = <String, Object?>{};
  bool _hydrated = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _request = store.mapValue('activeRequest');
    _hydrated = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('statusTimelineTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 380, radius: LLRadii.card),
        ),
      );
    }
    final activeState = widget.state == 'success'
        ? (_request['state'] as String? ?? 'submitted')
        : widget.state;
    final timelineState = _states.contains(activeState)
        ? activeState
        : activeState == 'waiting' || activeState == 'queued'
        ? 'submitted'
        : 'submitted';
    final currentIndex = _states.indexOf(timelineState);
    final isTerminal =
        timelineState == 'fulfilled' ||
        activeState == 'cancelled' ||
        activeState == 'rejected' ||
        activeState == 'expired' ||
        activeState == 'closed';
    final next = activeState == 'queued'
        ? 'submitted'
        : currentIndex >= _states.length - 1
        ? null
        : _states[currentIndex + 1];
    final group = _request['bloodGroup'] as String? ?? '';
    final units = _request['units'] as int? ?? 0;
    final hospital = _request['hospital'] as String? ?? '';

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('statusTimelineTitle'),
        leading: IconButton(
          tooltip: l10n.text('verificationStatusTitle'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-06')),
          icon: const Icon(Icons.arrow_back),
        ),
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
              message: l10n.text('statusSampleLabel'),
              kind: LLBannerKind.info,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _requestSummary(
              l10n,
              group: group,
              units: units,
              hospital: hospital,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('currentStatus'),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Text(
                    _statusLabel(l10n, activeState),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  Text(l10n.text('liveSearchPrivacy')),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            for (var index = 0; index < _states.length; index++)
              _timelineRow(
                l10n,
                status: _states[index],
                index: index,
                currentIndex: currentIndex,
                isTerminal: isTerminal,
              ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.location_searching, color: LLColors.lifeRed),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(child: Text(l10n.text('noDonorLocation'))),
                ],
              ),
            ),
            if (activeState == 'queued') ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: l10n.text('requestQueued'),
                kind: LLBannerKind.offline,
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            if (!isTerminal && next != null)
              LLButton(
                label: l10n.text('simulateNextUpdate'),
                icon: Icons.update,
                variant: LLButtonVariant.emergency,
                onPressed: () => _advance(next),
              )
            else if (activeState == 'cancelled')
              LLBanner(
                message: l10n.text('statusCancelled'),
                kind: LLBannerKind.error,
              )
            else if (activeState == 'rejected')
              LLBanner(
                message: l10n.text('verificationRejected'),
                kind: LLBannerKind.error,
              )
            else if (activeState == 'closed' || activeState == 'expired')
              LLBanner(
                message: l10n.text('activityRequestClosed'),
                kind: LLBannerKind.error,
              )
            else
              LLBanner(
                message: l10n.text('statusFulfilled'),
                kind: LLBannerKind.success,
              ),
            if (const {
              'accepted',
              'on_the_way',
              'arrived',
            }.contains(activeState)) ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLButton(
                label: l10n.text('openSampleMap'),
                icon: Icons.map_outlined,
                onPressed: () => context.go(
                  LLRoutePaths.mobileScreen('R-08?state=$activeState'),
                ),
              ),
              const SizedBox(height: LLSpacing.unit),
              OutlinedButton.icon(
                onPressed: () => context.go(
                  LLRoutePaths.mobileScreen('R-09?state=$activeState'),
                ),
                icon: const Icon(Icons.person_outline),
                label: Text(l10n.text('openDonorContact')),
              ),
            ],
            if (activeState == 'fulfilled') ...[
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
            if (!isTerminal) ...[
              const SizedBox(height: LLSpacing.cardGap),
              OutlinedButton.icon(
                onPressed: () => context.go(
                  LLRoutePaths.mobileScreen('R-14?state=$activeState'),
                ),
                icon: const Icon(Icons.cancel_outlined),
                label: Text(l10n.text('cancelRequestTitle')),
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            TextButton.icon(
              onPressed: () => context.go(LLRoutePaths.mobileScreen('R-06')),
              icon: const Icon(Icons.arrow_back),
              label: Text(l10n.text('verificationStatusTitle')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _requestSummary(
    AppLocalizations l10n, {
    required String group,
    required int units,
    required String hospital,
  }) => LLCard(
    child: Row(
      children: [
        const Icon(Icons.confirmation_number_outlined, color: LLColors.lifeRed),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                group.isEmpty
                    ? l10n.text('requesterSampleLabel')
                    : '${ltrIsolate(group)} · '
                          '$units ${l10n.text('unitsLabel')}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (hospital.isNotEmpty)
                Text(hospital, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _timelineRow(
    AppLocalizations l10n, {
    required String status,
    required int index,
    required int currentIndex,
    required bool isTerminal,
  }) {
    final complete =
        index < currentIndex || (index == currentIndex && isTerminal);
    final current = index == currentIndex && !isTerminal;
    final color = complete || current
        ? LLColors.lifeRed
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: .35);
    return Semantics(
      label: _timelineSemanticsLabel(l10n, status, current),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: LLSpacing.heroIcon / 2,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 240),
                  width: current ? LLSpacing.cardGap : LLSpacing.unit * 2,
                  height: current ? LLSpacing.cardGap : LLSpacing.unit * 2,
                  decoration: BoxDecoration(
                    color: complete
                        ? LLColors.lifeRed
                        : Theme.of(context).colorScheme.surface,
                    shape: BoxShape.circle,
                    border: Border.all(color: color, width: current ? 3 : 2),
                    boxShadow: current
                        ? const [
                            BoxShadow(
                              color: LLColors.redGlowShadow,
                              blurRadius: 10,
                            ),
                          ]
                        : null,
                  ),
                  child: complete
                      ? const Icon(
                          Icons.check,
                          size: LLSpacing.cardGap,
                          color: LLColors.pureWhite,
                        )
                      : null,
                ),
                if (index < _states.length - 1)
                  Container(
                    width: 2,
                    height: LLSpacing.heroIcon / 2,
                    color: index < currentIndex
                        ? LLColors.redTint25
                        : LLColors.redTint50.withValues(alpha: .4),
                  ),
              ],
            ),
          ),
          const SizedBox(width: LLSpacing.cardGap),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
              child: LLCard(
                padding: const EdgeInsets.all(LLSpacing.cardGap),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _statusLabel(l10n, status),
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: current ? FontWeight.w800 : null,
                          color: complete || current ? color : null,
                        ),
                      ),
                    ),
                    if (current)
                      const Icon(
                        Icons.radio_button_checked,
                        color: LLColors.lifeRed,
                      ),
                    if (complete)
                      const Icon(Icons.check_circle, color: LLColors.lifeRed),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _timelineSemanticsLabel(
    AppLocalizations l10n,
    String status,
    bool current,
  ) => current
      ? '${_statusLabel(l10n, status)}, ${l10n.text('currentStatus')}'
      : _statusLabel(l10n, status);

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'submitted' || 'waiting' || 'queued' => l10n.text('statusSubmitted'),
    'verified' => l10n.text('statusVerified'),
    'searching' => l10n.text('statusSearching'),
    'donors_alerted' => l10n.text('statusDonorsAlerted'),
    'accepted' => l10n.text('statusAccepted'),
    'on_the_way' => l10n.text('statusOnTheWay'),
    'arrived' => l10n.text('statusArrived'),
    'fulfilled' => l10n.text('statusFulfilled'),
    'cancelled' => l10n.text('statusCancelled'),
    'closed' || 'expired' => l10n.text('activityRequestClosed'),
    'rejected' => l10n.text('verificationRejected'),
    _ => l10n.text('statusSubmitted'),
  };

  void _advance(String next) {
    final store = DemoStoreScope.of(context);
    final updated = {
      ...store.mapValue('activeRequest'),
      'state': next,
      'verified': next != 'submitted',
      'sample': true,
    };
    store
      ..setValue('activeRequest', updated)
      ..setValue('requests', [
        for (final request in store.listValue('requests'))
          if (request['idempotencyKey'] == updated['idempotencyKey'])
            {...request, 'state': next, 'verified': updated['verified']}
          else
            request,
      ])
      ..enqueue('request.sample_status', payload: {'state': next});
    context.go(LLRoutePaths.mobileScreen('R-07?state=$next'));
  }
}
