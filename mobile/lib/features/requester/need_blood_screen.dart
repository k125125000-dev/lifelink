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
                    _sectionHeading(l10n.text('bloodGroupLabel'), 1),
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
                    _sectionHeading(l10n.text('componentLabel'), 2),
                    const SizedBox(height: LLSpacing.cardGap),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final component in _components) ...[
                          Expanded(
                            child: _gridPill(
                              label: _componentLabel(l10n, component),
                              selected: _component == component,
                              showCheck: true,
                              onTap: () => _change(() {
                                _component = component;
                              }),
                            ),
                          ),
                          if (component != _components.last)
                            const SizedBox(width: LLSpacing.unit),
                        ],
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
                    _sectionHeading(l10n.text('unitsLabel'), 3),
                    const SizedBox(height: LLSpacing.unit),
                    _unitStepper(l10n),
                    if (_unitsExceeded) _fieldError(l10n.text('unitsExceeded')),
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('hospitalLabel'), 4),
                    const SizedBox(height: LLSpacing.unit),
                    _hospitalPicker(l10n),
                    if (missingHospital)
                      _fieldError(l10n.text('selectHospital')),
                    const SizedBox(height: LLSpacing.cardGap),
                    _sectionHeading(l10n.text('requiredByLabel'), 5),
                    const SizedBox(height: LLSpacing.cardGap),
                    _requiredByChoices(l10n),
                    if (missingDeadline || dateInvalid)
                      _fieldError(l10n.text('deadlineInvalid')),
                    const SizedBox(height: LLSpacing.cardGap),
                    LLCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            button: true,
                            label: l10n.text('medicalDisclaimer'),
                            child: InkWell(
                              onTap: _showDisclaimer,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.info_outline,
                                    color: LLColors.lifeRed,
                                  ),
                                  const SizedBox(width: LLSpacing.unit),
                                  Expanded(
                                    child: Text(
                                      l10n.text('medicalDisclaimer'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        decoration: TextDecoration.underline,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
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

  Widget _requestHeader(AppLocalizations l10n) {
    final waveColor = Theme.of(context).scaffoldBackgroundColor;
    final ur = Localizations.localeOf(context).languageCode == 'ur';
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(.55, -1),
          end: Alignment(-.55, 1),
          colors: [Color(0xFF4A0202), Color(0xFF370101), Color(0xFF2A0101)],
        ),
      ),
      child: Stack(
        children: [
          const Positioned(
            top: -40,
            right: -30,
            left: -30,
            height: 190,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(1, -.6),
                  radius: 1.1,
                  colors: [Color(0xB0C20303), Color(0x00C20303)],
                  stops: [0, .62],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 46),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: l10n.text('requesterHomeTitle'),
                      onPressed: () =>
                          context.go(LLRoutePaths.mobileScreen('R-01')),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: LLColors.pureWhite,
                      ),
                    ),
                    Flexible(
                      flex: 2,
                      child: Text(
                        l10n.text('needBloodTitle'),
                        textScaler: TextScaler.linear(
                          MediaQuery.textScalerOf(
                            context,
                          ).scale(1).clamp(1, 1.3),
                        ),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              color: LLColors.pureWhite,
                              fontSize: ur ? 24 : 28,
                              fontWeight: FontWeight.w800,
                              height: ur ? 2 : 1.15,
                              letterSpacing: ur ? 0 : -.6,
                            ),
                      ),
                    ),
                    Flexible(flex: 3, child: _urgencyPill(l10n)),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const CustomPaint(
                      size: Size(48, 24),
                      painter: _EcgLinePainter(),
                    ),
                    const SizedBox(width: 10),
                    Icon(
                      Icons.schedule_rounded,
                      size: 18,
                      color: LLColors.pureWhite.withValues(alpha: .92),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        _c(
                          'Response-time estimate is not configured',
                          'جواب کے وقت کا اندازہ ترتیب نہیں دیا گیا',
                        ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: LLColors.pureWhite.withValues(alpha: .9),
                          height: ur ? 1.9 : 1.4,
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
                const SizedBox(height: 4),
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
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 34,
            child: CustomPaint(painter: _WavePainter(color: waveColor)),
          ),
        ],
      ),
    );
  }

  String _c(String en, String ur) =>
      Localizations.localeOf(context).languageCode == 'ur' ? ur : en;

  Widget _urgencyPill(AppLocalizations l10n) => Semantics(
    button: true,
    label: '${l10n.text('urgencyLabel')}: ${_urgencyText(l10n)}',
    child: InkWell(
      borderRadius: BorderRadius.circular(LLRadii.pill),
      onTap: _showUrgencyDialog,
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: LLColors.pureWhite.withValues(alpha: .12),
          borderRadius: BorderRadius.circular(LLRadii.pill),
          border: Border.all(color: LLColors.pureWhite.withValues(alpha: .25)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _urgencyText(l10n),
                textScaler: TextScaler.linear(
                  MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.3),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: LLColors.pureWhite,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more, size: 16, color: LLColors.pureWhite),
          ],
        ),
      ),
    ),
  );

  void _showUrgencyDialog() {
    final l10n = AppLocalizations.of(context);
    final options = <(String, String, String)>[
      (
        'EMERGENCY',
        l10n.text('urgencyEmergency'),
        _c('Within hours', 'چند گھنٹوں میں مکمل کریں'),
      ),
      (
        'URGENT',
        l10n.text('urgencyUrgent'),
        _c('Within 24 hours', '24 گھنٹوں میں مکمل کریں'),
      ),
      (
        'SCHEDULED',
        l10n.text('urgencyScheduled'),
        _c('On a planned date', 'منصوبہ بند تاریخ پر'),
      ),
    ];
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.text('urgencyLabel')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (value, label, subtitle) in options)
              ListTile(
                title: Text(label),
                subtitle: Text(subtitle),
                trailing: _urgency == value
                    ? const Icon(Icons.check, color: LLColors.lifeRed)
                    : null,
                onTap: () {
                  _change(() => _urgency = value);
                  Navigator.of(dialogContext).pop();
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeading(String text, int number) => Semantics(
    header: true,
    child: Row(
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).brightness == Brightness.dark
                ? LLColors.pureWhite
                : LLColors.lifeRed,
          ),
          child: Text(
            '$number',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Theme.of(context).brightness == Brightness.dark
                  ? LLColors.deepShadow
                  : LLColors.pureWhite,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _gridPill({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool showCheck = false,
    IconData? icon,
    double minHeight = 62,
  }) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = selected
        ? (dark ? LLColors.pureWhite : LLColors.deepCrimson)
        : Theme.of(context).colorScheme.surface;
    final foreground = selected
        ? (dark ? LLColors.deepShadow : LLColors.pureWhite)
        : Theme.of(context).colorScheme.onSurface;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          constraints: BoxConstraints(minHeight: minHeight),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: .12),
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (showCheck)
                Icon(
                  Icons.check,
                  size: 16,
                  color: selected ? foreground : Colors.transparent,
                ),
              if (icon != null) Icon(icon, size: 16, color: foreground),
              Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _unitStepper(AppLocalizations l10n) => LLCard(
    padding: const EdgeInsets.all(LLSpacing.cardGap),
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _roundStepButton(
              icon: Icons.remove,
              tooltip: l10n.text('unitsLabel'),
              onPressed: _units <= 1
                  ? null
                  : () => _change(() {
                      _units--;
                      _unitsExceeded = false;
                    }),
            ),
            Column(
              children: [
                Semantics(
                  liveRegion: true,
                  label: '${l10n.text('unitsLabel')} $_units',
                  child: Text(
                    '$_units',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ],
            ),
            _roundStepButton(
              icon: Icons.add,
              tooltip: l10n.text('unitsLabel'),
              onPressed: () => _change(() {
                if (_units >= 10) {
                  _unitsExceeded = true;
                } else {
                  _units++;
                  _unitsExceeded = false;
                }
              }),
            ),
          ],
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Row(
          children: [
            for (var index = 0; index < 10; index++) ...[
              Expanded(
                child: Semantics(
                  label: '${l10n.text('unitsLabel')} ${index + 1}',
                  child: Icon(
                    Icons.water_drop,
                    size: 24,
                    color: index < _units
                        ? LLColors.lifeRed
                        : LLColors.redTint50.withValues(alpha: .35),
                  ),
                ),
              ),
              if (index < 9) const SizedBox(width: LLSpacing.unit / 2),
            ],
          ],
        ),
      ],
    ),
  );

  Widget _roundStepButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
  }) => Semantics(
    button: true,
    enabled: onPressed != null,
    label: tooltip,
    child: InkWell(
      borderRadius: BorderRadius.circular(LLRadii.pill),
      onTap: onPressed,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Theme.of(context).colorScheme.surface,
          border: Border.all(
            color: Theme.of(
              context,
            ).colorScheme.onSurface.withValues(alpha: .14),
          ),
        ),
        child: Icon(
          icon,
          size: 24,
          color: onPressed == null
              ? Theme.of(context).disabledColor
              : Theme.of(context).colorScheme.onSurface,
        ),
      ),
    ),
  );

  Widget _hospitalPicker(AppLocalizations l10n) => LLCard(
    onTap: _openHospitalPicker,
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: LLColors.deepCrimson,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.local_hospital_outlined,
            color: LLColors.pureWhite,
            size: 24,
          ),
        ),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _hospital.isEmpty
                    ? l10n.text('changeHospital')
                    : _c('Last hospital', 'آخری ہسپتال'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              if (_hospital.isNotEmpty)
                Text(
                  _hospital,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
            ],
          ),
        ),
        TextButton(
          onPressed: _openHospitalPicker,
          child: Text(
            _c('Change', 'تبدیل کریں'),
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _requiredByChoices(AppLocalizations l10n) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: _gridPill(
          label: l10n.text('requiredNow'),
          selected: _requiredByChoice == 'now',
          minHeight: 48,
          onTap: () => _selectDeadline('now'),
        ),
      ),
      const SizedBox(width: LLSpacing.unit),
      Expanded(
        child: _gridPill(
          label: l10n.text('requiredInTwoHours'),
          selected: _requiredByChoice == 'twoHours',
          minHeight: 48,
          onTap: () => _selectDeadline('twoHours'),
        ),
      ),
      const SizedBox(width: LLSpacing.unit),
      Expanded(
        child: _gridPill(
          label: l10n.text('requiredToday'),
          selected: _requiredByChoice == 'today',
          minHeight: 48,
          onTap: () => _selectDeadline('today'),
        ),
      ),
      const SizedBox(width: LLSpacing.unit),
      Expanded(
        child: _gridPill(
          label: l10n.text('requiredPick'),
          selected: _requiredByChoice == 'pick',
          icon: Icons.calendar_month_outlined,
          minHeight: 48,
          onTap: _pickDeadline,
        ),
      ),
    ],
  );

  void _selectDeadline(String value) {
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
  }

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
        : '${bidiSegment(_bloodGroup!)} '
              '${_componentLabel(l10n, _component!)} · '
              '$_units ${l10n.text('unitsLabel').toLowerCase()}';
    final action = LLButton(
      label: l10n.text('continueToRequisition'),
      icon: Icons.arrow_forward,
      variant: _canSubmit
          ? LLButtonVariant.emergency
          : LLButtonVariant.secondary,
      onPressed: _continueToRequisition,
    );
    final dark = Theme.of(context).brightness == Brightness.dark;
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
        Text(
          _hospital.isEmpty ? '—' : _hospital,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Material(
        elevation: 6,
        shadowColor: LLColors.deepShadow.withValues(alpha: .25),
        color: Theme.of(context).colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
          side: BorderSide(
            color: dark
                ? LLColors.pureWhite.withValues(alpha: .3)
                : LLColors.pureWhite,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomPaint(
                    size: Size(scale >= 1.5 ? 30 : 38, scale >= 1.5 ? 35 : 44),
                    painter: const _MedalPainter(),
                  ),
                  const SizedBox(width: LLSpacing.unit),
                  Expanded(child: dockInfo),
                  const SizedBox(width: LLSpacing.unit),
                  Text(
                    _urgencyText(l10n),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: LLSpacing.unit),
              action,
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
              ? Colors.transparent
              : Theme.of(context).colorScheme.surface,
          child: InkWell(
            onTap: onTap,
            child: CustomPaint(
              painter: _BloodDropBorder(
                selected: selected,
                dark: Theme.of(context).brightness == Brightness.dark,
              ),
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
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          textDirection: TextDirection.ltr,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                color: selected ? LLColors.pureWhite : null,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.42,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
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
  const _BloodDropBorder({required this.selected, required this.dark});

  final bool selected;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    final path = const _BloodDropClipper().getClip(size);
    if (selected) {
      canvas
        ..save()
        ..clipPath(path);
      final rect = Offset.zero & size;
      canvas
        ..drawRect(
          rect,
          Paint()
            ..shader = const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFFDF7D7F),
                LLColors.lifeRed,
                LLColors.deepCrimson,
              ],
              stops: [.22, .45, 1],
            ).createShader(rect),
        )
        ..restore();
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = selected
            ? LLColors.lifeRed
            : dark
            ? LLColors.pureWhite.withValues(alpha: .4)
            : const Color(0x33370101)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _BloodDropBorder oldDelegate) =>
      oldDelegate.selected != selected || oldDelegate.dark != dark;
}

class _WavePainter extends CustomPainter {
  const _WavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * .65)
      ..cubicTo(w * .15, h * .12, w * .31, h * .12, w * .5, h * .44)
      ..cubicTo(w * .69, h * .76, w * .85, h * .82, w, h * .29)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) =>
      oldDelegate.color != color;
}

class _EcgLinePainter extends CustomPainter {
  const _EcgLinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(w * .02, h * .5)
      ..lineTo(w * .34, h * .5)
      ..lineTo(w * .39, h * .12)
      ..lineTo(w * .47, h * .79)
      ..lineTo(w * .51, h * .5)
      ..lineTo(w * .98, h * .5);
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFDF7D7F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _EcgLinePainter oldDelegate) => false;
}

class _MedalPainter extends CustomPainter {
  const _MedalPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = const _BloodDropClipper().getClip(size);
    final rect = Offset.zero & size;
    canvas
      ..drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFDF7D7F),
              LLColors.lifeRed,
              LLColors.deepCrimson,
            ],
            stops: [.3, .55, 1],
          ).createShader(rect),
      )
      ..drawPath(
        path,
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
    final w = size.width;
    final h = size.height;
    final ecg = Path()
      ..moveTo(w * .3, h * .652)
      ..lineTo(w * .45, h * .652)
      ..lineTo(w * .525, h * .522)
      ..lineTo(w * .625, h * .761)
      ..lineTo(w * .7, h * .609)
      ..lineTo(w * .75, h * .652)
      ..lineTo(w * .825, h * .652);
    canvas.drawPath(
      ecg,
      Paint()
        ..color = LLColors.pureWhite
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant _MedalPainter oldDelegate) => false;
}
