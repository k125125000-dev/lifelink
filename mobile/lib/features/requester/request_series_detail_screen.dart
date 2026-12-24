import 'dart:async' show unawaited;

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-SCH-003/004/005: local series detail and per-occurrence actions.
class RequestSeriesDetailScreen extends StatefulWidget {
  const RequestSeriesDetailScreen({super.key, this.state = 'success', this.id});

  final String state;
  final String? id;

  @override
  State<RequestSeriesDetailScreen> createState() =>
      _RequestSeriesDetailScreenState();
}

class _RequestSeriesDetailScreenState extends State<RequestSeriesDetailScreen> {
  late String _viewState = widget.state;

  @override
  void didUpdateWidget(covariant RequestSeriesDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _viewState = widget.state;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded || _viewState == 'loading') {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('seriesDetailTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 420, radius: LLRadii.card),
        ),
      );
    }

    final series = _loadSeries(store);
    if (_viewState == 'error') return _errorView(l10n);
    if (series.isEmpty || _viewState == 'empty') {
      return _emptyView(l10n);
    }
    final occurrences = _occurrences(series);
    final interval = series['intervalDays'] as int? ?? 1;
    final count = series['occurrenceCount'] as int? ?? occurrences.length;
    final approval = series['approvalStatus'] as String? ?? 'pending';

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('seriesDetailTitle'),
        leading: IconButton(
          tooltip: l10n.text('seriesCreateTitle'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-12')),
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
              message: l10n.text('requesterSampleLabel'),
              kind: LLBannerKind.info,
            ),
            if (_viewState == 'offline') ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: l10n.text('seriesOfflineLocal'),
                kind: LLBannerKind.offline,
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            _seriesSummary(l10n, series, interval: interval, count: count),
            const SizedBox(height: LLSpacing.cardGap),
            _approvalCard(l10n, approval),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.event_repeat, color: LLColors.lifeRed),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(child: Text(l10n.text('seriesStarts7DayNote'))),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Text(
              l10n.text('seriesOccurrencesHeading'),
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            for (var index = 0; index < occurrences.length; index++)
              Padding(
                padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
                child: _occurrenceCard(l10n, occurrences[index], index),
              ),
          ],
        ),
      ),
    );
  }

  Widget _emptyView(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('seriesDetailTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: LLEmptyState(
          title: l10n.text('seriesNoSeriesTitle'),
          message: l10n.text('seriesNoSeriesBody'),
          icon: Icons.event_busy_outlined,
          action: LLButton(
            label: l10n.text('seriesCreateTitle'),
            icon: Icons.add,
            onPressed: () => context.go(LLRoutePaths.mobileScreen('R-12')),
          ),
        ),
      ),
    ),
  );

  Widget _errorView(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('seriesDetailTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LLBanner(
              message: l10n.text('seriesDetailError'),
              kind: LLBannerKind.error,
            ),
            TextButton.icon(
              onPressed: () => setState(() => _viewState = 'success'),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.text('activityTryAgain')),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _seriesSummary(
    AppLocalizations l10n,
    Map<String, Object?> series, {
    required int interval,
    required int count,
  }) {
    final date = DateTime.fromMillisecondsSinceEpoch(
      series['firstOccurrenceMillis'] as int? ?? 0,
    );
    final group = series['bloodGroup'] as String? ?? 'A+';
    final units = series['units'] as int? ?? 1;
    final component = series['component'] as String? ?? 'red_cells';
    final groupSummary =
        '${ltrIsolate(group)} · $units ${l10n.text('unitsLabel')} · '
        '${_componentLabel(l10n, component)}';
    final cadenceSummary =
        '${l10n.text('seriesEvery')} $interval ${l10n.text('seriesDays')} · '
        '$count ${l10n.text('seriesOccurrencesShort')}';
    return LLCard(
      padding: const EdgeInsets.all(LLSpacing.screen),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.water_drop, color: LLColors.lifeRed),
              const SizedBox(width: LLSpacing.cardGap),
              Expanded(
                child: Text(
                  groupSummary,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: LLSpacing.cardGap),
          Text(cadenceSummary),
          const SizedBox(height: LLSpacing.unit),
          Text('${l10n.text('seriesFirstOccurrence')}: ${_formatDate(date)}'),
        ],
      ),
    );
  }

  Widget _approvalCard(AppLocalizations l10n, String approval) {
    final approved = approval == 'approved';
    final approvalUntil = seriesApprovalUntil;
    final approvalUntilText = approvalUntil == null
        ? null
        : '${l10n.text('seriesApprovalValidUntil')} '
              '${_formatDate(approvalUntil)}';
    return LLCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            approved ? Icons.verified_outlined : Icons.hourglass_top,
            color: approved ? LLColors.lifeRed : LLColors.deepCrimson,
          ),
          const SizedBox(width: LLSpacing.cardGap),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.text(
                    approved
                        ? 'seriesApprovalApproved'
                        : 'seriesApprovalPending',
                  ),
                  style: Theme.of(
                    context,
                  ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                if (approved && approvalUntilText != null)
                  Text(approvalUntilText),
              ],
            ),
          ),
        ],
      ),
    );
  }

  DateTime? get seriesApprovalUntil {
    final raw = _loadSeries(DemoStoreScope.of(context))['approvalUntilMillis'];
    return raw is int ? DateTime.fromMillisecondsSinceEpoch(raw) : null;
  }

  Widget _occurrenceCard(
    AppLocalizations l10n,
    Map<String, Object?> occurrence,
    int index,
  ) {
    final date = DateTime.fromMillisecondsSinceEpoch(
      occurrence['dateMillis'] as int? ?? 0,
    );
    final cancelled = occurrence['state'] == 'cancelled';
    final commitments = occurrence['donorCommitments'] as int? ?? 0;
    return Semantics(
      button: true,
      label:
          '${l10n.text('seriesOccurrence')} ${index + 1}, ${_formatDate(date)}',
      child: LLCard(
        onTap: () => _showOccurrenceActions(index, occurrence),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: LLColors.deepCrimson,
                  ),
                  child: Text(
                    '${index + 1}',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: LLColors.pureWhite,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: LLSpacing.cardGap),
                Expanded(
                  child: Text(
                    '${l10n.text('seriesOccurrence')} ${index + 1}',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                _OccurrenceStatePill(
                  label: l10n.text(
                    cancelled
                        ? 'seriesOccurrenceCancelled'
                        : 'seriesOccurrenceScheduled',
                  ),
                  cancelled: cancelled,
                ),
              ],
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Text(_formatDate(date)),
            const SizedBox(height: LLSpacing.unit),
            Text(
              '$commitments ${l10n.text('seriesDonorCommitments')}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: LLSpacing.unit),
            Text(
              l10n.text('seriesSampleDonorNote'),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showOccurrenceActions(
    int index,
    Map<String, Object?> occurrence,
  ) async {
    final l10n = AppLocalizations.of(context);
    final isCancelled = occurrence['state'] == 'cancelled';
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
                '${l10n.text('seriesOccurrence')} ${index + 1}',
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: LLSpacing.cardGap),
              Text(l10n.text('seriesOccurrenceActionNote')),
              const SizedBox(height: LLSpacing.cardGap),
              LLButton(
                label: l10n.text('seriesRescheduleOccurrence'),
                icon: Icons.edit_calendar_outlined,
                variant: LLButtonVariant.outline,
                onPressed: isCancelled
                    ? null
                    : () {
                        Navigator.of(sheetContext).pop();
                        unawaited(_reschedule(index, occurrence));
                      },
              ),
              const SizedBox(height: LLSpacing.unit),
              LLButton(
                label: l10n.text('seriesCancelOccurrence'),
                icon: Icons.event_busy_outlined,
                variant: LLButtonVariant.emergency,
                onPressed: isCancelled
                    ? null
                    : () {
                        Navigator.of(sheetContext).pop();
                        unawaited(_confirmCancelOccurrence(index));
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmCancelOccurrence(int index) async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.text('seriesCancelConfirmTitle')),
        content: Text(l10n.text('seriesCancelConfirmBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.text('seriesKeepSeries')),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.text('seriesConfirmCancelOccurrence')),
          ),
        ],
      ),
    );
    if (confirm == true) {
      _updateOccurrence(index, {'state': 'cancelled'});
    }
  }

  Future<void> _reschedule(int index, Map<String, Object?> occurrence) async {
    final original = DateTime.fromMillisecondsSinceEpoch(
      occurrence['dateMillis'] as int? ?? DateTime.now().millisecondsSinceEpoch,
    );
    final today = DateUtils.dateOnly(DateTime.now());
    final selected = await showDatePicker(
      context: context,
      initialDate: original.isBefore(today) ? today : original,
      firstDate: today,
      lastDate: DateTime(9999, 12, 31),
    );
    if (selected == null) return;
    _updateOccurrence(index, {
      'dateMillis': DateUtils.dateOnly(selected).millisecondsSinceEpoch,
    });
  }

  void _updateOccurrence(int index, Map<String, Object?> changes) {
    final store = DemoStoreScope.of(context);
    final series = _loadSeries(store);
    final occurrences = _occurrences(series);
    if (index < 0 || index >= occurrences.length) return;
    occurrences[index] = {...occurrences[index], ...changes, 'sample': true};
    final updated = {...series, 'occurrences': occurrences, 'sample': true};
    final seriesList = store.listValue('series');
    final id = series['id'];
    final updatedList = [
      for (final item in seriesList)
        if (item['id'] == id) updated else item,
    ];
    store
      ..setValue('series', updatedList)
      ..setMapValue('activeSeries', updated);
    setState(() {});
  }

  List<Map<String, Object?>> _occurrences(Map<String, Object?> series) {
    final raw = series['occurrences'];
    if (raw is! List) return <Map<String, Object?>>[];
    return [
      for (final item in raw)
        if (item is Map) Map<String, Object?>.from(item),
    ];
  }

  Map<String, Object?> _loadSeries(DemoStore store) {
    final active = store.mapValue('activeSeries');
    final id = widget.id;
    if (id == null || id.isEmpty) return active;
    if (active['id'] == id) return active;
    for (final series in store.listValue('series')) {
      if (series['id'] == id) return series;
    }
    return <String, Object?>{};
  }

  String _componentLabel(AppLocalizations l10n, String component) =>
      switch (component) {
        'platelets' => l10n.text('componentPlatelets'),
        'plasma' => l10n.text('componentPlasma'),
        'whole_blood' => l10n.text('componentWholeBlood'),
        _ => l10n.text('componentRedCells'),
      };

  String _formatDate(DateTime date) =>
      DateFormat.yMMMd(Localizations.localeOf(context).toString()).format(date);
}

class _OccurrenceStatePill extends StatelessWidget {
  const _OccurrenceStatePill({required this.label, required this.cancelled});

  final String label;
  final bool cancelled;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: cancelled ? LLColors.deepShadow : LLColors.deepCrimson,
      borderRadius: BorderRadius.circular(LLRadii.pill),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          cancelled ? Icons.block_outlined : Icons.event_available,
          size: 15,
          color: LLColors.pureWhite,
        ),
        const SizedBox(width: LLSpacing.unit),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: LLColors.pureWhite,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
