import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-011: requester side of the shared Donations / Requests Activity hub.
class RequestActivityScreen extends StatefulWidget {
  const RequestActivityScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequestActivityScreen> createState() => _RequestActivityScreenState();
}

class _RequestActivityScreenState extends State<RequestActivityScreen> {
  bool _showClosed = false;
  late String _screenState = widget.state;

  static const _terminalStates = {
    'fulfilled',
    'partially_fulfilled',
    'not_fulfilled',
    'cancelled',
    'closed',
    'expired',
    'rejected',
  };

  @override
  void didUpdateWidget(covariant RequestActivityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _screenState = widget.state;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final reducedMotion = LLMotionPreferences.shouldDisableAnimations(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: store.isLoaded && _screenState != 'loading'
            ? Column(
                children: [
                  _hero(l10n),
                  Expanded(
                    child: _body(
                      l10n,
                      store,
                      textScale: textScale,
                      reducedMotion: reducedMotion,
                    ),
                  ),
                ],
              )
            : Column(
                children: [
                  _hero(l10n),
                  Expanded(child: _loadingBody()),
                ],
              ),
      ),
      bottomNavigationBar: LLBottomNav(
        selectedIndex: 1,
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

  Widget _hero(AppLocalizations l10n) => ClipPath(
    clipper: _ActivityWaveClipper(),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        LLSpacing.screen,
        LLSpacing.screen,
        LLSpacing.screen,
        34,
      ),
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.topRight,
          radius: 1.25,
          colors: [LLColors.lifeRed, LLColors.deepCrimson, LLColors.deepShadow],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.text('activity'),
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: LLColors.pureWhite,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.text('inbox'),
                color: LLColors.pureWhite,
                onPressed: () => context.go(LLRoutePaths.mobileScreen('G-11')),
                icon: const Icon(Icons.notifications_none),
              ),
            ],
          ),
          const SizedBox(height: LLSpacing.cardGap),
          _SegmentedPill(
            firstLabel: l10n.text('activityDonations'),
            secondLabel: l10n.text('activityRequests'),
            firstSelected: false,
            onFirst: () => context.go(LLRoutePaths.donorJourney('D-15')),
            onSecond: () {},
          ),
        ],
      ),
    ),
  );

  Widget _body(
    AppLocalizations l10n,
    DemoStore store, {
    required double textScale,
    required bool reducedMotion,
  }) {
    final requests = _allRequests(store);
    final filtered = requests.where((request) {
      final status = request['state'] as String? ?? 'submitted';
      return _showClosed
          ? _terminalStates.contains(status)
          : !_terminalStates.contains(status);
    }).toList()..sort(_newestFirst);

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        LLSpacing.screen,
        4,
        LLSpacing.screen,
        LLSpacing.screen,
      ),
      children: [
        LLBanner(
          message: l10n.text('requesterSampleLabel'),
          kind: LLBannerKind.info,
        ),
        if (_screenState == 'offline') ...[
          const SizedBox(height: LLSpacing.cardGap),
          LLBanner(
            message: l10n.text('activityOfflineSaved'),
            kind: LLBannerKind.offline,
          ),
        ],
        if (_screenState == 'error') ...[
          const SizedBox(height: LLSpacing.cardGap),
          _errorCard(l10n),
        ],
        const SizedBox(height: LLSpacing.cardGap),
        _SegmentedPill(
          firstLabel: l10n.text('activityFilterActive'),
          secondLabel: l10n.text('activityFilterClosed'),
          firstSelected: !_showClosed,
          onFirst: () => setState(() => _showClosed = false),
          onSecond: () => setState(() => _showClosed = true),
          light: true,
          reducedMotion: reducedMotion,
        ),
        const SizedBox(height: LLSpacing.cardGap),
        if (filtered.isEmpty)
          _emptyState(l10n)
        else
          for (final request in filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
              child: _requestCard(l10n, request, textScale: textScale),
            ),
      ],
    );
  }

  Widget _loadingBody() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      const LLSkeleton(height: 44, radius: LLRadii.pill),
      const SizedBox(height: LLSpacing.cardGap),
      for (var index = 0; index < 3; index++) ...[
        const LLSkeleton(height: 154, radius: LLRadii.card),
        const SizedBox(height: LLSpacing.cardGap),
      ],
    ],
  );

  Widget _emptyState(AppLocalizations l10n) {
    final activeEmpty = !_showClosed;
    return Padding(
      padding: const EdgeInsets.only(top: LLSpacing.screen),
      child: LLEmptyState(
        title: l10n.text(
          activeEmpty ? 'activityEmptyActiveTitle' : 'activityEmptyClosedTitle',
        ),
        message: l10n.text(
          activeEmpty ? 'activityEmptyActiveBody' : 'activityEmptyClosedBody',
        ),
        icon: activeEmpty ? Icons.bloodtype_outlined : Icons.task_alt,
        action: activeEmpty
            ? LLButton(
                label: l10n.text('activityCreateRequest'),
                icon: Icons.add,
                variant: LLButtonVariant.emergency,
                onPressed: () => context.go(LLRoutePaths.mobileScreen('R-02')),
              )
            : null,
      ),
    );
  }

  Widget _errorCard(AppLocalizations l10n) => LLCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('activityErrorTitle'),
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(l10n.text('activityErrorBody')),
                ],
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: () => setState(() => _screenState = 'success'),
            icon: const Icon(Icons.refresh),
            label: Text(l10n.text('activityTryAgain')),
          ),
        ),
      ],
    ),
  );

  Widget _requestCard(
    AppLocalizations l10n,
    Map<String, Object?> request, {
    required double textScale,
  }) {
    final group = request['bloodGroup'] as String? ?? 'A+';
    final units = request['units'] as int? ?? 1;
    final received = (request['unitsReceived'] as int? ?? 0).clamp(0, units);
    final status = request['state'] as String? ?? 'submitted';
    final hospital =
        request['hospital'] as String? ?? l10n.text('requesterSampleHospital1');
    final component = _componentLabel(l10n, request['component'] as String?);
    final deadlineMillis = request['requiredByMillis'] as int?;
    final deadline = deadlineMillis == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(deadlineMillis);
    final locale = Localizations.localeOf(context).toString();
    final deadlineLabel = deadline == null
        ? null
        : '${l10n.text('activityNeededBy')} '
              '${DateFormat.yMMMd(locale).add_jm().format(deadline)}';
    final progress = units == 0 ? 0.0 : received / units;
  final unitsLabel = '${bidiSegment(group, separator: ',')} '
      '$units ${l10n.text('unitsLabel')}';
    final scale = textScale.clamp(1.0, LLTypography.textScaleMax);

    return Semantics(
      button: true,
      label: [
        unitsLabel,
        hospital,
        _statusLabel(l10n, status),
      ].join(', '),
      child: LLCard(
        onTap: () => _openRequest(request, status),
        padding: EdgeInsets.all(LLSpacing.cardGap + (scale - 1) * 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BloodBadge(group: group),
                const SizedBox(width: LLSpacing.cardGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$units ${l10n.text('unitsLabel')} · $component',
                        maxLines: scale > 1.4 ? 3 : 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: LLSpacing.unit),
                      Text(
                        hospital,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      if (deadlineLabel != null)
                        Text(
                          deadlineLabel,
                          maxLines: scale > 1.4 ? 2 : 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Wrap(
              spacing: LLSpacing.cardGap,
              runSpacing: LLSpacing.unit,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _StatusPill(
                  label: _statusLabel(l10n, status),
                  icon: _statusIcon(status),
                ),
                SizedBox(
                  width: 126,
                  child: Semantics(
                    label: '$received / $units ${l10n.text('unitsLabel')}',
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 6,
                          borderRadius: BorderRadius.circular(LLRadii.pill),
                          color: LLColors.lifeRed,
                          backgroundColor: LLColors.redTint25.withValues(
                            alpha: .18,
                          ),
                        ),
                        const SizedBox(height: LLSpacing.unit),
                        Text(
                          '$received / $units ${l10n.text('unitsLabel')}',
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  List<Map<String, Object?>> _allRequests(DemoStore store) {
    final requests = store.listValue('requests');
    final active = store.mapValue('activeRequest');
    if (active.isEmpty) return requests;
    final key = active['idempotencyKey'];
    if (requests.any((request) => request['idempotencyKey'] == key)) {
      return requests;
    }
    return [...requests, active];
  }

  int _newestFirst(Map<String, Object?> first, Map<String, Object?> second) {
    final firstDate = DateTime.tryParse(first['createdAt'] as String? ?? '');
    final secondDate = DateTime.tryParse(second['createdAt'] as String? ?? '');
    return (secondDate?.millisecondsSinceEpoch ?? 0).compareTo(
      firstDate?.millisecondsSinceEpoch ?? 0,
    );
  }

  String _componentLabel(AppLocalizations l10n, String? component) =>
      switch (component) {
        'whole_blood' => l10n.text('componentWholeBlood'),
        'platelets' => l10n.text('componentPlatelets'),
        'plasma' => l10n.text('componentPlasma'),
        _ => l10n.text('componentRedCells'),
      };

  String _statusLabel(AppLocalizations l10n, String state) => switch (state) {
    'waiting' || 'queued' || 'submitted' => l10n.text('activityRequestPending'),
    'verified' ||
    'searching' ||
    'donors_alerted' ||
    'accepted' ||
    'on_the_way' ||
    'arrived' => l10n.text('activityRequestActive'),
    'reserved' => l10n.text('activityRequestReserved'),
    'partially_fulfilled' => l10n.text('activityRequestPartial'),
    'fulfilled' => l10n.text('statusFulfilled'),
    'cancelled' ||
    'rejected' ||
    'closed' ||
    'not_fulfilled' => l10n.text('activityRequestClosed'),
    'expired' => l10n.text('activityRequestExpired'),
    _ => l10n.text('activityRequestPending'),
  };

  IconData _statusIcon(String state) => switch (state) {
    'waiting' || 'queued' || 'submitted' => Icons.hourglass_bottom,
    'fulfilled' => Icons.verified_outlined,
    'cancelled' || 'rejected' || 'closed' || 'expired' => Icons.block_outlined,
    'partially_fulfilled' => Icons.donut_large,
    _ => Icons.bolt,
  };

  void _openRequest(Map<String, Object?> request, String state) {
    final requestState = request['state'] as String? ?? state;
    final queryState = Uri.encodeQueryComponent(requestState);
    context.go(LLRoutePaths.mobileScreen('R-07?state=$queryState'));
  }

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

class _SegmentedPill extends StatelessWidget {
  const _SegmentedPill({
    required this.firstLabel,
    required this.secondLabel,
    required this.firstSelected,
    required this.onFirst,
    required this.onSecond,
    this.light = false,
    this.reducedMotion = false,
  });

  final String firstLabel;
  final String secondLabel;
  final bool firstSelected;
  final VoidCallback onFirst;
  final VoidCallback onSecond;
  final bool light;
  final bool reducedMotion;

  @override
  Widget build(BuildContext context) {
    final selectedColor = light
        ? Theme.of(context).colorScheme.surface
        : LLColors.pureWhite;
    final selectedText = light
        ? Theme.of(context).colorScheme.onSurface
        : LLColors.deepShadow;
    final unselectedText = light
        ? Theme.of(context).colorScheme.onSurface
        : LLColors.pureWhite;

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: light
              ? LLColors.deepShadow.withValues(alpha: .08)
              : LLColors.pureWhite.withValues(alpha: .12),
          border: Border.all(
            color: light
                ? LLColors.deepShadow.withValues(alpha: .12)
                : LLColors.pureWhite.withValues(alpha: .25),
          ),
          borderRadius: BorderRadius.circular(LLRadii.pill),
        ),
        child: Row(
          children: [
            Expanded(
              child: _segmentButton(
                context,
                label: firstLabel,
                selected: firstSelected,
                background: selectedColor,
                foreground: firstSelected ? selectedText : unselectedText,
                onTap: onFirst,
              ),
            ),
            Expanded(
              child: _segmentButton(
                context,
                label: secondLabel,
                selected: !firstSelected,
                background: selectedColor,
                foreground: !firstSelected ? selectedText : unselectedText,
                onTap: onSecond,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _segmentButton(
    BuildContext context, {
    required String label,
    required bool selected,
    required Color background,
    required Color foreground,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    selected: selected,
    child: AnimatedContainer(
      duration: reducedMotion ? Duration.zero : LLMotion.base,
      curve: LLMotion.standard,
      decoration: BoxDecoration(
        color: selected ? background : Colors.transparent,
        borderRadius: BorderRadius.circular(LLRadii.pill),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(LLRadii.pill),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: LLSpacing.unit),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _BloodBadge extends StatelessWidget {
  const _BloodBadge({required this.group});

  final String group;

  @override
  Widget build(BuildContext context) => Container(
    width: 54,
    height: 54,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: LLColors.redTint25.withValues(alpha: .14),
      border: Border.all(color: LLColors.redTint50.withValues(alpha: .5)),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        const Icon(Icons.water_drop, color: LLColors.lifeRed, size: 36),
        Text(
          ltrIsolate(group),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: LLColors.pureWhite,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    ),
  );
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.icon});

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minHeight: 32, maxWidth: 240),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: LLColors.deepCrimson,
      borderRadius: BorderRadius.circular(LLRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: LLColors.pureWhite, size: 16),
        const SizedBox(width: LLSpacing.unit),
        Flexible(
          child: Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: LLColors.pureWhite,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );
}

class _ActivityWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => Path()
    ..lineTo(0, size.height - 28)
    ..quadraticBezierTo(
      size.width * .32,
      size.height - 2,
      size.width * .56,
      size.height - 18,
    )
    ..quadraticBezierTo(
      size.width * .82,
      size.height - 36,
      size.width,
      size.height - 12,
    )
    ..lineTo(size.width, 0)
    ..close();

  @override
  bool shouldReclip(covariant _ActivityWaveClipper oldClipper) => false;
}
