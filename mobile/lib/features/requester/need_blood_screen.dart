import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-001, 002, 003, 004, 006: requester form and saved Demo draft.
class NeedBloodScreen extends StatefulWidget {
  const NeedBloodScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<NeedBloodScreen> createState() => _NeedBloodScreenState();
}

class _NeedBloodScreenState extends State<NeedBloodScreen>
    with SingleTickerProviderStateMixin {
  static const _groups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];
  static const _components = [
    'whole_blood',
    'red_cells',
    'platelets',
    'plasma',
  ];

  String? _bloodGroup;
  String? _component;
  String _urgency = 'EMERGENCY';
  String _requiredByChoice = '';
  String _hospital = '';
  DateTime? _requiredBy;
  int _units = 1;
  bool _hydrated = false;
  bool _submitted = false;
  bool _unitsExceeded = false;
  late String _state = widget.state;
  late final AnimationController _entrance = AnimationController(
    vsync: this,
    duration: LLMotion.base,
  );

  DemoStore get _store => DemoStoreScope.of(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    final noMotion = LLMotionPreferences.shouldDisableAnimations(context);
    if (noMotion) {
      _entrance
        ..stop()
        ..value = 1;
    } else if (!_entrance.isAnimating && _entrance.value == 0) {
      _entrance.forward();
    }
    if (!_hydrated && store.isLoaded) {
      final draft = store.mapValue('requestDraft');
      _bloodGroup = draft['bloodGroup'] as String?;
      _component = draft['component'] as String?;
      _urgency = draft['urgency'] as String? ?? 'EMERGENCY';
      _requiredByChoice = draft['requiredByChoice'] as String? ?? '';
      _hospital = draft['hospital'] as String? ?? '';
      _units = (draft['units'] as int? ?? 1).clamp(1, 10);
      final millis = draft['requiredByMillis'] as int? ?? 0;
      _requiredBy = millis == 0
          ? null
          : DateTime.fromMillisecondsSinceEpoch(millis);
      _hydrated = true;
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = _store;
    if (!store.isLoaded || _state == 'loading') return _loadingScreen(l10n);

    final dateInvalid = _requiredBy != null && !_validDeadline(_requiredBy!);
    final missingGroup = _submitted && _bloodGroup == null;
    final missingComponent = _submitted && _component == null;
    final missingHospital = _submitted && _hospital.isEmpty;
    final missingDeadline = _submitted && _requiredBy == null;
    final motionOff = LLMotionPreferences.shouldDisableAnimations(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: FadeTransition(
                opacity: motionOff
                    ? const AlwaysStoppedAnimation(1)
                    : _entrance,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    LLSpacing.screen,
                    8,
                    LLSpacing.screen,
                    LLSpacing.screen,
                  ),
                  children: [
                    _requestHeader(l10n),
                    if (_state == 'offline')
                      Padding(
                        padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                        child: LLBanner(
                          message: l10n.text('requesterOffline'),
                          kind: LLBannerKind.offline,
                        ),
                      ),
                    if (_state == 'error')
                      Padding(
                        padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                        child: LLBanner(
                          message: l10n.text('error'),
                          kind: LLBannerKind.error,
                        ),
                      ),
                    if (_state == 'error')
                      TextButton.icon(
                        onPressed: () => setState(() => _state = 'success'),
                        icon: const Icon(Icons.refresh),
                        label: Text(l10n.text('requesterTryAgain')),
                      ),
                    if (_state == 'limit') ...[
                      Padding(
                        padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                        child: LLBanner(
                          message: l10n.text('requesterLimitBody'),
                          kind: LLBannerKind.error,
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.go(LLRoutePaths.mobileScreen('R-11')),
                        child: Text(l10n.text('requesterViewRequests')),
                      ),
                    ],
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('bloodGroupLabel')),
                    const SizedBox(height: LLSpacing.cardGap),
                    Wrap(
                      spacing: LLSpacing.cardGap,
                      runSpacing: LLSpacing.cardGap,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final group in _groups)
                          _BloodGroupTile(
                            label: group,
                            selected: _bloodGroup == group,
                            onTap: () => _change(() => _bloodGroup = group),
                          ),
                      ],
                    ),
                    if (missingGroup)
                      _fieldError(l10n.text('selectBloodGroup')),
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('componentLabel')),
                    const SizedBox(height: LLSpacing.cardGap),
                    Wrap(
                      spacing: LLSpacing.unit,
                      runSpacing: LLSpacing.unit,
                      children: [
                        for (final component in _components)
                          ChoiceChip(
                            label: Text(_componentLabel(l10n, component)),
                            selected: _component == component,
                            onSelected: (_) => _change(() {
                              _component = component;
                            }),
                          ),
                      ],
                    ),
                    if (missingComponent)
                      _fieldError(l10n.text('selectComponent')),
                    if (_component == 'platelets' || _component == 'plasma')
                      Padding(
                        padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                        child: LLBanner(
                          message: l10n.text('plateletPlasmaNote'),
                          kind: LLBannerKind.info,
                        ),
                      ),
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('unitsLabel')),
                    const SizedBox(height: LLSpacing.unit),
                    _unitStepper(l10n),
                    if (_unitsExceeded) _fieldError(l10n.text('unitsExceeded')),
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('hospitalLabel')),
                    const SizedBox(height: LLSpacing.unit),
                    _hospitalPicker(l10n),
                    if (missingHospital)
                      _fieldError(l10n.text('selectHospital')),
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('requiredByLabel')),
                    const SizedBox(height: LLSpacing.cardGap),
                    _requiredByChoices(l10n),
                    if (missingDeadline || dateInvalid)
                      _fieldError(l10n.text('deadlineInvalid')),
                    const SizedBox(height: LLSpacing.cardGap),
                    LLCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextButton.icon(
                            onPressed: _showDisclaimer,
                            icon: const Icon(Icons.info_outline),
                            label: Text(l10n.text('medicalDisclaimer')),
                          ),
                          Text(l10n.text('medicalDisclaimerText')),
                        ],
                      ),
                    ),
                    const SizedBox(height: LLSpacing.cardGap),
                    Text(
                      _urgency == 'SCHEDULED'
                          ? l10n.text('deadlineWithinNinetyDays')
                          : l10n.text('deadlineWithinSevenDays'),
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _requesterBottom(
        l10n,
        scale: MediaQuery.textScalerOf(context).scale(1),
      ),
    );
  }

  Widget _loadingScreen(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('needBloodTitle')),
    body: const SafeArea(
      child: Padding(
        padding: EdgeInsets.all(LLSpacing.screen),
        child: Column(
          children: [
            LLSkeleton(height: 56, radius: LLRadii.card),
            SizedBox(height: LLSpacing.cardGap),
            LLSkeleton(height: 210, radius: LLRadii.card),
            SizedBox(height: LLSpacing.cardGap),
            LLSkeleton(height: 110, radius: LLRadii.card),
          ],
        ),
      ),
    ),
  );

  Widget _requestHeader(AppLocalizations l10n) => Container(
    padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.card + 8),
      gradient: const RadialGradient(
        center: Alignment(1, -.8),
        radius: 1.35,
        colors: [LLColors.deepCrimson, LLColors.deepShadow],
      ),
      boxShadow: const [
        BoxShadow(
          color: LLColors.redGlowShadow,
          blurRadius: 22,
          offset: Offset(0, 10),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            IconButton(
              tooltip: l10n.text('requesterHomeTitle'),
              onPressed: () => context.go(LLRoutePaths.mobileScreen('R-01')),
              icon: const Icon(
                Icons.arrow_back_rounded,
                color: LLColors.pureWhite,
              ),
            ),
            Expanded(
              child: Text(
                l10n.text('needBloodTitle'),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  color: LLColors.pureWhite,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const Icon(
              Icons.bloodtype_outlined,
              color: LLColors.pureWhite,
              size: 30,
            ),
          ],
        ),
        Text(
          l10n.text('needBloodInstruction'),
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: LLColors.pureWhite.withValues(alpha: .84),
          ),
        ),
        const SizedBox(height: 12),
        _urgencySelector(l10n),
        const SizedBox(height: 10),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.schedule_rounded,
              color: LLColors.pureWhite.withValues(alpha: .92),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _c(
                  'Response-time estimate is not configured',
                  'جواب کے وقت کا اندازہ ترتیب نہیں دیا گیا',
                ),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: LLColors.pureWhite.withValues(alpha: .9),
                ),
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: _showDisclaimer,
            child: Text(
              l10n.text('medicalDisclaimer'),
              style: const TextStyle(
                color: LLColors.pureWhite,
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            l10n.text('requesterSampleLabel'),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: LLColors.pureWhite.withValues(alpha: .72),
            ),
          ),
        ),
      ],
    ),
  );

  String _c(String en, String ur) =>
      Localizations.localeOf(context).languageCode == 'ur' ? ur : en;

  Widget _urgencySelector(AppLocalizations l10n) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _urgencyChoice('EMERGENCY', l10n.text('urgencyEmergency')),
      _urgencyChoice('URGENT', l10n.text('urgencyUrgent')),
      _urgencyChoice('SCHEDULED', l10n.text('urgencyScheduled')),
    ],
  );

  Widget _urgencyChoice(String value, String label) {
    final selected = _urgency == value;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(LLRadii.pill),
        onTap: () => _change(() => _urgency = value),
        child: AnimatedContainer(
          duration: LLMotionPreferences.shouldDisableAnimations(context)
              ? Duration.zero
              : LLMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected
                ? LLColors.pureWhite
                : LLColors.pureWhite.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(LLRadii.pill),
            border: Border.all(
              color: LLColors.pureWhite.withValues(alpha: .42),
            ),
          ),
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? LLColors.deepShadow : LLColors.pureWhite,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionHeading(String text) => Semantics(
    header: true,
    child: Text(
      text,
      style: Theme.of(
        context,
      ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  Widget _unitStepper(AppLocalizations l10n) => LLCard(
    padding: const EdgeInsets.all(LLSpacing.cardGap),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: l10n.text('unitsLabel'),
              onPressed: _units <= 1
                  ? null
                  : () => _change(() {
                      _units--;
                      _unitsExceeded = false;
                    }),
              icon: const Icon(Icons.remove),
            ),
            SizedBox(
              width: LLSpacing.heroLarge / 2,
              child: Semantics(
                liveRegion: true,
                label: '${l10n.text('unitsLabel')} $_units',
                child: Text(
                  '$_units',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            IconButton.filledTonal(
              tooltip: l10n.text('unitsLabel'),
              onPressed: () => _change(() {
                if (_units >= 10) {
                  _unitsExceeded = true;
                } else {
                  _units++;
                  _unitsExceeded = false;
                }
              }),
              icon: const Icon(Icons.add),
            ),
          ],
        ),
        const SizedBox(height: LLSpacing.unit),
        Wrap(
          spacing: LLSpacing.unit,
          children: [
            for (var index = 0; index < 10; index++)
              Semantics(
                label: '${l10n.text('unitsLabel')} ${index + 1}',
                child: Icon(
                  Icons.water_drop,
                  size: LLSpacing.centerActionIcon / 2,
                  color: index < _units
                      ? LLColors.lifeRed
                      : LLColors.redTint50.withValues(alpha: .35),
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _hospitalPicker(AppLocalizations l10n) => LLCard(
    onTap: _openHospitalPicker,
    child: Row(
      children: [
        const Icon(Icons.location_on_outlined, color: LLColors.lifeRed),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(
          child: Text(
            _hospital.isEmpty ? l10n.text('changeHospital') : _hospital,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        IconButton(
          tooltip: l10n.text('changeHospital'),
          onPressed: _openHospitalPicker,
          icon: const Icon(Icons.chevron_right),
        ),
      ],
    ),
  );

  Widget _requiredByChoices(AppLocalizations l10n) => Wrap(
    spacing: LLSpacing.unit,
    runSpacing: LLSpacing.unit,
    children: [
      _deadlineChip(l10n.text('requiredNow'), 'now'),
      _deadlineChip(l10n.text('requiredInTwoHours'), 'twoHours'),
      _deadlineChip(l10n.text('requiredToday'), 'today'),
      ActionChip(
        avatar: const Icon(Icons.calendar_month_outlined),
        label: Text(l10n.text('requiredPick')),
        onPressed: _pickDeadline,
      ),
    ],
  );

  Widget _deadlineChip(String label, String value) => ChoiceChip(
    label: Text(label),
    selected: _requiredByChoice == value,
    onSelected: (_) {
      final now = DateTime.now();
      final date = switch (value) {
        'now' => now.add(const Duration(minutes: 1)),
        'twoHours' => now.add(const Duration(hours: 2)),
        _ => DateTime(now.year, now.month, now.day, 23, 59),
      };
      _change(() {
        _requiredByChoice = value;
        _requiredBy = date;
        _submitted = true;
      });
    },
  );

  Widget _requesterBottom(AppLocalizations l10n, {required double scale}) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _summaryDock(l10n, scale: scale),
          LLBottomNav(
            selectedIndex: 2,
            labels: [
              l10n.text('home'),
              l10n.text('activity'),
              l10n.text('needBlood'),
              l10n.text('inbox'),
              l10n.text('profile'),
            ],
            onDestinationSelected: (index) {
              final path = switch (index) {
                0 => LLRoutePaths.mobileScreen('R-01'),
                1 => LLRoutePaths.mobileScreen('R-11'),
                2 => LLRoutePaths.mobileScreen('R-01'),
                3 => LLRoutePaths.mobileScreen('G-11'),
                _ => LLRoutePaths.mobileScreen('G-12'),
              };
              context.go(path);
            },
          ),
        ],
      );

  Widget _summaryDock(AppLocalizations l10n, {required double scale}) {
    final summary = _bloodGroup == null || _component == null
        ? l10n.text('summaryIncomplete')
        : '${ltrIsolate(_bloodGroup!)} · '
              '${_componentLabel(l10n, _component!)} · $_units';
    final urgency = _urgencyText(l10n);
    final action = LLButton(
      label: l10n.text('continueToRequisition'),
      icon: Icons.arrow_forward,
      variant: LLButtonVariant.emergency,
      onPressed: _continueToRequisition,
    );
    final dockInfo = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.text('requestSummary'),
          style: Theme.of(context).textTheme.labelLarge,
        ),
        Text(
          summary,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        if (_hospital.isNotEmpty)
          Text(
            _hospital,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        Text(urgency, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
    return Material(
      elevation: LLSpacing.cardGap,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.cardGap),
          child: scale >= 1.5
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    dockInfo,
                    const SizedBox(height: LLSpacing.unit),
                    action,
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: dockInfo),
                    const SizedBox(width: LLSpacing.cardGap),
                    SizedBox(width: 148, child: action),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _fieldError(String text) => Padding(
    padding: const EdgeInsetsDirectional.only(
      start: LLSpacing.unit,
      top: LLSpacing.unit,
    ),
    child: Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  String _componentLabel(AppLocalizations l10n, String component) =>
      switch (component) {
        'whole_blood' => l10n.text('componentWholeBlood'),
        'red_cells' => l10n.text('componentRedCells'),
        'platelets' => l10n.text('componentPlatelets'),
        'plasma' => l10n.text('componentPlasma'),
        _ => component,
      };

  String _urgencyText(AppLocalizations l10n) => switch (_urgency) {
    'URGENT' => l10n.text('urgencyUrgent'),
    'SCHEDULED' => l10n.text('urgencyScheduled'),
    _ => l10n.text('urgencyEmergency'),
  };

  bool _validDeadline(DateTime value) {
    final now = DateTime.now();
    final limit = _urgency == 'SCHEDULED' ? 90 : 7;
    return value.isAfter(now) && !value.isAfter(now.add(Duration(days: limit)));
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final maxDays = _urgency == 'SCHEDULED' ? 90 : 7;
    final maxDate = now.add(Duration(days: maxDays));
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _requiredBy != null && _requiredBy!.isAfter(now)
          ? _requiredBy!
          : now.add(const Duration(hours: 2)),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(maxDate.year, maxDate.month, maxDate.day),
      helpText: AppLocalizations.of(context).text('pickDateTime'),
    );
    if (selectedDate == null || !mounted) return;
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _requiredBy == null
          ? TimeOfDay.fromDateTime(now.add(const Duration(hours: 2)))
          : TimeOfDay.fromDateTime(_requiredBy!),
      helpText: AppLocalizations.of(context).text('pickDateTime'),
    );
    if (selectedTime == null || !mounted) return;
    _change(() {
      _requiredByChoice = 'pick';
      _requiredBy = DateTime(
        selectedDate.year,
        selectedDate.month,
        selectedDate.day,
        selectedTime.hour,
        selectedTime.minute,
      );
      _submitted = true;
    });
  }

  void _change(VoidCallback update) {
    setState(update);
    _saveDraft();
  }

  void _saveDraft() {
    _store.setMapValue('requestDraft', {
      'bloodGroup': _bloodGroup,
      'component': _component,
      'urgency': _urgency,
      'requiredByChoice': _requiredByChoice,
      'requiredByMillis': _requiredBy?.millisecondsSinceEpoch ?? 0,
      'hospital': _hospital,
      'units': _units,
      'sampleRequisition': false,
      'attendantContact': 'Sample requester',
    });
  }

  Future<void> _openHospitalPicker() async {
    final l10n = AppLocalizations.of(context);
    final selected = await showModalBottomSheet<String>(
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
                l10n.text('hospitalLabel'),
                style: Theme.of(sheetContext).textTheme.titleLarge,
              ),
              const SizedBox(height: LLSpacing.cardGap),
              ListTile(
                leading: const Icon(Icons.map_outlined),
                title: Text(l10n.text('openMapSearch')),
                onTap: () {
                  Navigator.of(sheetContext).pop();
                  context.go(LLRoutePaths.mobileScreen('R-03'));
                },
              ),
              for (final hospital in [
                l10n.text('requesterSampleHospital1'),
                l10n.text('requesterSampleHospital2'),
              ])
                ListTile(
                  leading: const Icon(Icons.local_hospital_outlined),
                  title: Text(hospital),
                  trailing: _hospital == hospital
                      ? const Icon(Icons.check_circle, color: LLColors.lifeRed)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(hospital),
                ),
              const SizedBox(height: LLSpacing.cardGap),
              Text(
                l10n.text('requesterSampleLabel'),
                style: Theme.of(sheetContext).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
    if (selected == null || !mounted) return;
    _change(() => _hospital = selected);
  }

  void _continueToRequisition() {
    setState(() => _submitted = true);
    if (!_canSubmit) return;
    _saveDraft();
    context.go(LLRoutePaths.mobileScreen('R-04'));
  }

  bool get _canSubmit =>
      _bloodGroup != null &&
      _component != null &&
      _hospital.isNotEmpty &&
      _requiredBy != null &&
      _validDeadline(_requiredBy!) &&
      !_unitsExceeded &&
      _state != 'limit';

  Future<void> _showDisclaimer() => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(AppLocalizations.of(context).text('medicalDisclaimer')),
      content: Text(AppLocalizations.of(context).text('medicalDisclaimerText')),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(AppLocalizations.of(context).text('success')),
        ),
      ],
    ),
  );
}

class _BloodGroupTile extends StatelessWidget {
  const _BloodGroupTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: Container(
      width: 72,
      height: 94,
      decoration: BoxDecoration(
        boxShadow: selected
            ? const [
                BoxShadow(
                  color: LLColors.redGlowShadow,
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ]
            : const [],
      ),
      child: ClipPath(
        clipper: const _BloodDropClipper(),
        child: Material(
          color: selected
              ? LLColors.lifeRed
              : Theme.of(context).colorScheme.surface,
          child: InkWell(
            onTap: onTap,
            child: CustomPaint(
              painter: _BloodDropBorder(selected: selected),
              child: Stack(
                children: [
                  if (selected)
                    Positioned(
                      left: 22,
                      top: 22,
                      child: Container(
                        width: 6,
                        height: 12,
                        decoration: BoxDecoration(
                          color: LLColors.pureWhite.withValues(alpha: .8),
                          borderRadius: BorderRadius.circular(LLRadii.pill),
                        ),
                      ),
                    ),
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 20),
                      child: Text(
                        label,
                        textDirection: TextDirection.ltr,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: selected ? LLColors.pureWhite : null,
                              fontWeight: FontWeight.w800,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                      ),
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

class _BloodDropClipper extends CustomClipper<Path> {
  const _BloodDropClipper();

  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(size.width / 2, 1)
      ..cubicTo(
        size.width * .38,
        size.height * .24,
        size.width * .06,
        size.height * .56,
        size.width * .06,
        size.height * .72,
      )
      ..cubicTo(
        size.width * .06,
        size.height * .9,
        size.width * .25,
        size.height - 2,
        size.width / 2,
        size.height - 2,
      )
      ..cubicTo(
        size.width * .75,
        size.height - 2,
        size.width * .94,
        size.height * .9,
        size.width * .94,
        size.height * .72,
      )
      ..cubicTo(
        size.width * .94,
        size.height * .56,
        size.width * .62,
        size.height * .24,
        size.width / 2,
        1,
      )
      ..close();
    return path;
  }

  @override
  bool shouldReclip(covariant _BloodDropClipper oldClipper) => false;
}

class _BloodDropBorder extends CustomPainter {
  const _BloodDropBorder({required this.selected});

  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final path = const _BloodDropClipper().getClip(size);
    canvas.drawPath(
      path,
      Paint()
        ..color = selected ? LLColors.pureWhite : LLColors.redTint50
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2 : 1.2,
    );
  }

  @override
  bool shouldRepaint(covariant _BloodDropBorder oldDelegate) =>
      oldDelegate.selected != selected;
}
