import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-007, 008, 009, 010: review, idempotent Demo submit, queued outbox.
class RequestReviewScreen extends StatefulWidget {
  const RequestReviewScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequestReviewScreen> createState() => _RequestReviewScreenState();
}

class _RequestReviewScreenState extends State<RequestReviewScreen> {
  Map<String, Object?> _draft = <String, Object?>{};
  bool _hydrated = false;
  bool _sending = false;
  bool _requestDetailsMissing = false;
  bool _limitReached = false;
  bool _deadlineInvalid = false;
  bool _unitsExceeded = false;
  bool _possibleDuplicate = false;
  Timer? _holdTimer;
  Timer? _progressTimer;
  DateTime? _holdStarted;
  double _holdProgress = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _draft = store.mapValue('requestDraft');
    _hydrated = true;
  }

  @override
  void dispose() {
    _cancelHold();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('requestReviewTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 320, radius: LLRadii.card),
        ),
      );
    }
    final group = _draft['bloodGroup'] as String? ?? '';
    final component = _componentName(l10n, _draft['component'] as String?);
    final units = _draft['units'] as int? ?? 1;
    final hospital = _draft['hospital'] as String? ?? '';
    final urgency = _draft['urgency'] as String? ?? 'EMERGENCY';
    final documentAttached = _draft['documentAttached'] as bool? ?? false;
    final attendantContact = _draft['attendantContact'] as String? ?? '';
    final deadline = DateTime.fromMillisecondsSinceEpoch(
      _draft['requiredByMillis'] as int? ?? 0,
    );
    final statusMessage = _statusMessage(l10n);
    final isEmergency = urgency == 'EMERGENCY';
    final hasValidationError =
        _requestDetailsMissing ||
        _limitReached ||
        _deadlineInvalid ||
        _unitsExceeded ||
        _possibleDuplicate;
    final buttonScale = MediaQuery.textScalerOf(context).scale(1);

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('requestReviewTitle'),
        leading: IconButton(
          tooltip: l10n.text('needBloodTitle'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-02')),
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
            const SizedBox(height: LLSpacing.cardGap),
            _requestTicket(
              l10n,
              group: group,
              component: component,
              units: units,
              hospital: hospital,
              urgency: urgency,
              deadline: deadline,
              documentAttached: documentAttached,
              attendantContact: attendantContact,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            if (statusMessage.isNotEmpty)
              LLBanner(
                message: statusMessage,
                kind: _statusIsError ? LLBannerKind.error : LLBannerKind.info,
              ),
            if (_requestDetailsMissing)
              _validationMessage(l10n.text('summaryIncomplete')),
            if (_limitReached)
              _validationMessage(l10n.text('requesterLimitBody')),
            if (_deadlineInvalid)
              _validationMessage(l10n.text('deadlineInvalid')),
            if (_unitsExceeded) _validationMessage(l10n.text('unitsExceeded')),
            if (_possibleDuplicate) ...[
              LLBanner(
                message: l10n.text('duplicateRequestWarning'),
                kind: LLBannerKind.info,
              ),
              TextButton(
                onPressed: () => unawaited(_submit(confirmDuplicate: true)),
                child: Text(l10n.text('sendAnyway')),
              ),
            ],
            LLCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.alt_route, color: LLColors.lifeRed),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(child: Text(l10n.text('verificationSteps'))),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.text('medicalDisclaimer')),
                  const SizedBox(height: LLSpacing.unit),
                  Text(l10n.text('medicalDisclaimerText')),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            TextButton.icon(
              onPressed: () => context.go(LLRoutePaths.mobileScreen('R-02')),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.text('editRequest')),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _actionDock(
        l10n,
        isEmergency: isEmergency,
        textScale: buttonScale,
        validationError: hasValidationError,
      ),
    );
  }

  Widget _requestTicket(
    AppLocalizations l10n, {
    required String group,
    required String component,
    required int units,
    required String hospital,
    required String urgency,
    required DateTime deadline,
    required bool documentAttached,
    required String attendantContact,
  }) => Container(
    padding: const EdgeInsets.all(LLSpacing.screen),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.sheetTop),
      gradient: const RadialGradient(
        center: Alignment.topRight,
        radius: 1.3,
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
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Icon(
              Icons.confirmation_number_outlined,
              color: LLColors.pureWhite,
            ),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Text(
                l10n.text('requestReviewTitle'),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: LLColors.pureWhite,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            LLUrgencyPill(
              urgency: switch (urgency) {
                'URGENT' => LLUrgency.urgent,
                'SCHEDULED' => LLUrgency.scheduled,
                _ => LLUrgency.emergency,
              },
              label: _urgencyLabel(l10n, urgency),
            ),
          ],
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Semantics(
          label: l10n.text('bloodGroupLabel'),
          child: Text(
            group.isEmpty ? '—' : ltrIsolate(group),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: LLColors.pureWhite,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
        Text(
          '$units ${l10n.text('unitsLabel')} · $component',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(color: LLColors.pureWhite),
        ),
        const Divider(color: LLColors.redTint25, height: LLSpacing.heroIcon),
        _ticketLine(Icons.local_hospital_outlined, hospital, l10n),
        _ticketLine(
          Icons.schedule_outlined,
          deadline.millisecondsSinceEpoch == 0
              ? l10n.text('deadlineInvalid')
              : DateFormat.yMMMd(
                  Localizations.localeOf(context).toLanguageTag(),
                ).add_jm().format(deadline),
          l10n,
        ),
        if (attendantContact.isNotEmpty)
          _ticketLine(
            Icons.person_outline,
            '${l10n.text('contactLabel')}: $attendantContact',
            l10n,
          ),
        _ticketLine(
          documentAttached ? Icons.verified_outlined : Icons.pending_outlined,
          documentAttached
              ? l10n.text('documentAttached')
              : l10n.text('documentPending'),
          l10n,
        ),
      ],
    ),
  );

  Widget _ticketLine(IconData icon, String value, AppLocalizations l10n) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: LLSpacing.unit),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: LLColors.pureWhite),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Text(
                value.isEmpty ? l10n.text('summaryIncomplete') : value,
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: LLColors.pureWhite),
              ),
            ),
          ],
        ),
      );

  Widget _actionDock(
    AppLocalizations l10n, {
    required bool isEmergency,
    required double textScale,
    required bool validationError,
  }) {
    final action = isEmergency
        ? _holdAction(l10n)
        : LLButton(
            label: _sending ? l10n.text('sending') : l10n.text('sendRequest'),
            icon: _sending ? Icons.sync : Icons.send,
            variant: LLButtonVariant.emergency,
            state: _sending ? LLButtonState.loading : LLButtonState.normal,
            onPressed: validationError || _sending ? null : _submit,
          );
    final fullAction = validationError
        ? LLButton(
            label: l10n.text('sendRequest'),
            icon: Icons.send,
            variant: LLButtonVariant.emergency,
            onPressed: _submit,
          )
        : action;
    final edit = TextButton(
      onPressed: () => context.go(LLRoutePaths.mobileScreen('R-02')),
      child: Text(l10n.text('editRequest')),
    );
    return Material(
      elevation: LLSpacing.cardGap,
      color: Theme.of(context).colorScheme.surface,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.cardGap),
          child: textScale >= 1.5
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [edit, fullAction],
                )
              : Row(
                  children: [
                    edit,
                    const SizedBox(width: LLSpacing.unit),
                    Expanded(child: fullAction),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _holdAction(AppLocalizations l10n) => Semantics(
    button: true,
    label: l10n.text('holdToSend'),
    hint: l10n.text('holdToSendHint'),
    onTap: _submit,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: _startHold,
      onPointerUp: _endHold,
      onPointerCancel: _cancelHold,
      child: Container(
        constraints: const BoxConstraints(minHeight: LLSpacing.emergencyTarget),
        padding: const EdgeInsets.symmetric(horizontal: LLSpacing.cardGap),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(LLRadii.button),
          gradient: const LinearGradient(
            colors: [LLColors.lifeRed, Color(0xFF7C0202)],
          ),
          boxShadow: const [
            BoxShadow(
              color: LLColors.redGlowShadow,
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: 0,
              child: LinearProgressIndicator(
                value: _holdProgress,
                minHeight: LLSpacing.unit,
                backgroundColor: LLColors.deepCrimson,
                color: LLColors.pureWhite,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.touch_app, color: LLColors.pureWhite),
                const SizedBox(width: LLSpacing.unit),
                Flexible(
                  child: Text(
                    l10n.text('holdToSend'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: LLColors.pureWhite,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _validationMessage(String message) => Padding(
    padding: const EdgeInsets.symmetric(vertical: LLSpacing.unit),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  String _componentName(AppLocalizations l10n, String? value) =>
      switch (value) {
        'whole_blood' => l10n.text('componentWholeBlood'),
        'red_cells' => l10n.text('componentRedCells'),
        'platelets' => l10n.text('componentPlatelets'),
        'plasma' => l10n.text('componentPlasma'),
        _ => l10n.text('componentLabel'),
      };

  String _urgencyLabel(AppLocalizations l10n, String urgency) =>
      switch (urgency) {
        'URGENT' => l10n.text('urgencyUrgent'),
        'SCHEDULED' => l10n.text('urgencyScheduled'),
        _ => l10n.text('urgencyEmergency'),
      };

  String _statusMessage(AppLocalizations l10n) => switch (widget.state) {
    'deadline invalid' => l10n.text('deadlineInvalid'),
    'units exceeded' => l10n.text('unitsExceeded'),
    'limit' => l10n.text('requesterLimitBody'),
    'sending' => l10n.text('sending'),
    'queued' || 'offline' => l10n.text('requestQueued'),
    'error' => l10n.text('error'),
    _ => '',
  };

  bool get _statusIsError => const {
    'deadline invalid',
    'units exceeded',
    'limit',
    'error',
  }.contains(widget.state);

  void _startHold(PointerDownEvent event) {
    _cancelHold();
    _holdStarted = DateTime.now();
    _holdProgress = 0;
    _progressTimer = Timer.periodic(const Duration(milliseconds: 60), (_) {
      final started = _holdStarted;
      if (started == null || !mounted) return;
      setState(() {
        _holdProgress =
            (DateTime.now().difference(started).inMilliseconds / 1500).clamp(
              0.0,
              1.0,
            );
      });
    });
    _holdTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted || _holdStarted == null) return;
      _holdProgress = 1;
      _holdStarted = null;
      _progressTimer?.cancel();
      _progressTimer = null;
      unawaited(_submit());
    });
  }

  void _endHold(PointerUpEvent event) {
    if (_holdProgress < 1) _cancelHold();
  }

  void _cancelHold([PointerCancelEvent? event]) {
    _holdTimer?.cancel();
    _progressTimer?.cancel();
    _holdTimer = null;
    _progressTimer = null;
    _holdStarted = null;
    if (_holdProgress == 0) return;
    if (mounted) setState(() => _holdProgress = 0);
  }

  Future<void> _submit({bool confirmDuplicate = false}) async {
    if (_sending) return;
    final draft = DemoStoreScope.of(context).mapValue('requestDraft');
    final requiredBy = DateTime.fromMillisecondsSinceEpoch(
      draft['requiredByMillis'] as int? ?? 0,
    );
    final urgency = draft['urgency'] as String? ?? 'EMERGENCY';
    final maxDays = urgency == 'SCHEDULED' ? 90 : 7;
    final validDeadline =
        requiredBy.isAfter(DateTime.now()) &&
        !requiredBy.isAfter(DateTime.now().add(Duration(days: maxDays)));
    final units = draft['units'] as int? ?? 0;
    final requiredFields =
        (draft['bloodGroup'] as String?)?.isNotEmpty == true &&
        (draft['component'] as String?)?.isNotEmpty == true &&
        (draft['hospital'] as String?)?.isNotEmpty == true;
    if (!requiredFields || !validDeadline || units < 1 || units > 10) {
      setState(() {
        _deadlineInvalid = !validDeadline;
        _unitsExceeded = units < 1 || units > 10;
        _requestDetailsMissing = !requiredFields;
      });
      return;
    }
    final store = DemoStoreScope.of(context);
    final requests = store.listValue('requests');
    final key =
        draft['idempotencyKey'] as String? ??
        'demo-${DateTime.now().microsecondsSinceEpoch}';
    store.setMapValue('requestDraft', {...draft, 'idempotencyKey': key});
    final existing = requests.where(
      (request) => request['idempotencyKey'] == key,
    );
    if (existing.isNotEmpty) {
      final existingState = existing.first['state'] as String? ?? 'waiting';
      context.go(LLRoutePaths.mobileScreen('R-06?state=$existingState'));
      return;
    }
    final now = DateTime.now();
    final hasRecentDuplicate = requests.any((request) {
      final createdAt = DateTime.tryParse(
        request['createdAt'] as String? ?? '',
      );
      return request['bloodGroup'] == draft['bloodGroup'] &&
          request['hospital'] == draft['hospital'] &&
          createdAt != null &&
          now.difference(createdAt) >= Duration.zero &&
          now.difference(createdAt) <= const Duration(hours: 6);
    });
    if (hasRecentDuplicate && !confirmDuplicate) {
      setState(() => _possibleDuplicate = true);
      return;
    }
    final activeCount = requests.where((request) {
      final state = request['state'] as String? ?? 'submitted';
      return !const {
        'fulfilled',
        'cancelled',
        'closed',
        'expired',
      }.contains(state);
    }).length;
    final todayStart = DateTime(now.year, now.month, now.day);
    final createdToday = requests.where((request) {
      final createdAt = DateTime.tryParse(
        request['createdAt'] as String? ?? '',
      );
      return createdAt != null && !createdAt.isBefore(todayStart);
    }).length;
    if (activeCount >= 3 || createdToday >= 5) {
      setState(() => _limitReached = true);
      return;
    }
    setState(() {
      _sending = true;
      _requestDetailsMissing = false;
      _deadlineInvalid = false;
      _unitsExceeded = false;
      _limitReached = false;
      _possibleDuplicate = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 360));
    if (!mounted) return;
    final offline = widget.state == 'offline' || widget.state == 'queued';
    final nextState = offline ? 'queued' : 'waiting';
    final request = <String, Object?>{
      ...draft,
      'idempotencyKey': key,
      'state': nextState,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'verified': false,
      'sample': true,
    };
    store
      ..setMapValue('requestDraft', {...draft, 'idempotencyKey': key})
      ..appendMap('requests', request)
      ..setValue('activeRequest', request);
    if (offline) {
      store.enqueue('request.create', payload: request);
    }
    context.go(LLRoutePaths.mobileScreen('R-06?state=$nextState'));
  }
}
