import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-SCH-001/002: local Demo form for a recurring requester series.
class RequestSeriesCreateScreen extends StatefulWidget {
  const RequestSeriesCreateScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequestSeriesCreateScreen> createState() =>
      _RequestSeriesCreateScreenState();
}

class _RequestSeriesCreateScreenState extends State<RequestSeriesCreateScreen> {
  static const _groups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _components = [
    'red_cells',
    'platelets',
    'plasma',
    'whole_blood',
  ];

  final _unitsController = TextEditingController(text: '2');
  final _intervalController = TextEditingController(text: '21');
  final _countController = TextEditingController(text: '6');
  String _bloodGroup = 'A+';
  String _component = 'red_cells';
  DateTime? _firstOccurrence;
  bool _sampleDocumentAttached = false;
  bool _submitted = false;
  bool _saving = false;
  String? _validationMessage;
  late String _viewState = widget.state;

  @override
  void didUpdateWidget(covariant RequestSeriesCreateScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _viewState = widget.state;
  }

  @override
  void dispose() {
    _unitsController.dispose();
    _intervalController.dispose();
    _countController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded || _viewState == 'loading') {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('seriesCreateTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 420, radius: LLRadii.card),
        ),
      );
    }
    if (_submitted) return _savedView(l10n);

    final dateText = _firstOccurrence == null
        ? l10n.text('seriesChooseDate')
        : DateFormat.yMMMd(
            Localizations.localeOf(context).toString(),
          ).format(_firstOccurrence!);

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('seriesCreateTitle'),
        leading: IconButton(
          tooltip: l10n.text('activity'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-11')),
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
            if (_viewState == 'error') ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: l10n.text('seriesErrorLocal'),
                kind: LLBannerKind.error,
              ),
              TextButton.icon(
                onPressed: () => setState(() => _viewState = 'success'),
                icon: const Icon(Icons.refresh),
                label: Text(l10n.text('activityTryAgain')),
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            Text(
              l10n.text('seriesCreateTitle'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: LLSpacing.unit),
            Text(l10n.text('seriesCreateIntro')),
            const SizedBox(height: LLSpacing.cardGap),
            _fieldLabel(l10n.text('bloodGroupLabel')),
            Wrap(
              spacing: LLSpacing.unit,
              runSpacing: LLSpacing.unit,
              children: [
                for (final group in _groups)
                  ChoiceChip(
                    label: Text(ltrIsolate(group)),
                    selected: _bloodGroup == group,
                    onSelected: (_) => setState(() => _bloodGroup = group),
                  ),
              ],
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _fieldLabel(l10n.text('componentLabel')),
            DropdownButtonFormField<String>(
              initialValue: _component,
              decoration: InputDecoration(
                border: const OutlineInputBorder(),
                labelText: l10n.text('componentLabel'),
              ),
              items: [
                for (final component in _components)
                  DropdownMenuItem(
                    value: component,
                    child: Text(_componentLabel(l10n, component)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _component = value);
              },
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Row(
              children: [
                Expanded(
                  child: _numberField(
                    controller: _unitsController,
                    label: l10n.text('unitsLabel'),
                    maxValue: 10,
                  ),
                ),
                const SizedBox(width: LLSpacing.cardGap),
                Expanded(
                  child: _numberField(
                    controller: _intervalController,
                    label: l10n.text('seriesIntervalDays'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _numberField(
              controller: _countController,
              label: l10n.text('seriesOccurrencesCount'),
              maxValue: 52,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_month_outlined),
              label: Text('${l10n.text('seriesFirstOccurrence')}: $dateText'),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _sampleDocumentAttached,
              onChanged: (value) =>
                  setState(() => _sampleDocumentAttached = value),
              title: Text(l10n.text('seriesSampleDocument')),
              subtitle: Text(l10n.text('seriesDocumentPrivacy')),
            ),
            LLCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.fact_check_outlined),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(child: Text(l10n.text('seriesApprovalNote'))),
                ],
              ),
            ),
            if (_validationMessage != null) ...[
              const SizedBox(height: LLSpacing.cardGap),
              _validation(_validationMessage!),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            LLButton(
              label: l10n.text('seriesSave'),
              icon: _saving ? Icons.hourglass_top : Icons.event_repeat,
              variant: LLButtonVariant.emergency,
              onPressed: _saving ? null : _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _savedView(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('seriesCreateTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_available,
              color: LLColors.lifeRed,
              size: LLSpacing.heroIcon,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Text(
              l10n.text('seriesSavedPending'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLButton(
              label: l10n.text('seriesOpenDetail'),
              icon: Icons.calendar_month,
              onPressed: _openSavedSeries,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _fieldLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: LLSpacing.unit),
    child: Text(
      label,
      style: Theme.of(
        context,
      ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    int? maxValue,
  }) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      suffixText: maxValue == null ? null : '≤ $maxValue',
    ),
    onChanged: (_) => setState(() {}),
  );

  Widget _validation(String message) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Future<void> _pickDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final suggested = DateUtils.dateOnly(now.add(const Duration(days: 7)));
    final selected = await showDatePicker(
      context: context,
      initialDate: _firstOccurrence ?? suggested,
      firstDate: now.add(const Duration(days: 1)),
      lastDate: DateTime(now.year + 5),
    );
    if (selected != null) setState(() => _firstOccurrence = selected);
  }

  String _componentLabel(AppLocalizations l10n, String component) =>
      switch (component) {
        'platelets' => l10n.text('componentPlatelets'),
        'plasma' => l10n.text('componentPlasma'),
        'whole_blood' => l10n.text('componentWholeBlood'),
        _ => l10n.text('componentRedCells'),
      };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final units = int.tryParse(_unitsController.text);
    final interval = int.tryParse(_intervalController.text);
    final count = int.tryParse(_countController.text);
    final message = units == null || units < 1 || units > 10
        ? l10n.text('seriesUnitsError')
        : interval == null || interval < 1
        ? l10n.text('seriesIntervalError')
        : count == null || count < 1 || count > 52
        ? l10n.text('seriesCountError')
        : _firstOccurrence == null
        ? l10n.text('seriesDateError')
        : !_sampleDocumentAttached
        ? l10n.text('seriesDocumentError')
        : null;
    if (message != null) {
      setState(() => _validationMessage = message);
      return;
    }
    setState(() => _saving = true);
    await Future<void>.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    final store = DemoStoreScope.of(context);
    final start = _firstOccurrence!;
    final occurrences = [
      for (var index = 0; index < count!; index++)
        {
          'index': index + 1,
          'dateMillis': DateTime(
            start.year,
            start.month,
            start.day,
          ).add(Duration(days: interval! * index)).millisecondsSinceEpoch,
          'state': 'scheduled',
          'donorCommitments': 0,
          'sample': true,
        },
    ];
    final id = 'demo-series-${DateTime.now().microsecondsSinceEpoch}';
    final series = <String, Object?>{
      'id': id,
      'bloodGroup': _bloodGroup,
      'component': _component,
      'units': units,
      'intervalDays': interval,
      'occurrenceCount': count,
      'firstOccurrenceMillis': start.millisecondsSinceEpoch,
      'occurrences': occurrences,
      'supportingDocumentAttached': true,
      'approvalStatus': 'pending',
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'sample': true,
    };
    store
      ..appendMap('series', series)
      ..setMapValue('activeSeries', series);
    setState(() {
      _saving = false;
      _submitted = true;
      _validationMessage = null;
    });
  }

  void _openSavedSeries() {
    final store = DemoStoreScope.of(context);
    final id = store.mapValue('activeSeries')['id'] as String? ?? '';
    context.go(
      LLRoutePaths.mobileScreen('R-13?id=${Uri.encodeQueryComponent(id)}'),
    );
  }
}
