import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/app_routes.dart';
import '../../core/location/location_service.dart';
import '../../core/text/bidi.dart';
import '../../core/text/sample_copy.dart';
import '../../data/demo_qr_token.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../design_system/widgets/hero_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'health_question_set.dart';

/// D-07..D-14: donor response through arrival, completion, and eligibility.
/// Demo QR content is explicitly non-scannable; no medical decision is made.
/// Journey data is local sample content.
class DonorJourneyScreen extends StatefulWidget {
  const DonorJourneyScreen({
    super.key,
    required this.screenId,
    this.state,
    this.alertState,
  });

  final String screenId;
  final DonorPageState? state;
  final String? alertState;

  @override
  State<DonorJourneyScreen> createState() => _DonorJourneyScreenState();
}

enum DonorPageState { loading, empty, error, offline, success }

final RegExp _bloodGroupValue = RegExp(r'^(AB|A|B|O)[+−-]$');

class _DonorJourneyScreenState extends State<DonorJourneyScreen> {
  late DonorPageState _pageState = widget.state ?? DonorPageState.success;
  bool _cancelled = false;
  bool _deferred = false;
  bool _feelsWellToday = false;
  bool _canTravel = false;
  bool _understandsFinalScreening = false;
  bool _reconfirmedHealthAnswers = false;
  double _acceptProgress = 0;
  bool _requestHydrated = false;
  Map<String, Object?> _request = <String, Object?>{};
  Timer? _navigationTimer;
  bool _navigationStarted = false;
  bool _navigationStartQueued = false;
  bool _locationTrackingActive = false;
  LocationService? _activeLocationService;
  StreamSubscription<LocationFix>? _locationSubscription;
  LocationFix? _lastLiveFix;
  int? _initialEtaSeconds;
  int? _remainingEtaSeconds;
  double _routeProgress = 0;
  DemoQrToken? _qrToken;
  Timer? _qrTimer;
  bool _qrInitQueued = false;
  bool _qrInitialized = false;
  bool _qrUsed = false;
  bool _qrScanned = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_requestHydrated || !store.isLoaded) return;
    final requestId = store.stringValue('activeDonorRequestId');
    final requests = store.listValue('requests');
    final matches = requests.where((request) => request['id'] == requestId);
    _request = matches.isEmpty
        ? <String, Object?>{
            'id': 'sample-alert-01',
            'bloodGroup': 'A+',
            'component': 'Whole blood',
            'units': '2 units',
            'hospital': 'Sample Hospital 1',
            'urgency': 'urgent',
            'state': 'waiting',
            'sample': true,
          }
        : matches.first;
    _requestHydrated = true;
    _deferred = store.stringValue('donorOutcome') == 'deferred';
    if (widget.screenId == 'D-10') _queueNavigationStart();
    if (widget.screenId == 'D-11') _queueQrInitialization();
  }

  @override
  void didUpdateWidget(covariant DonorJourneyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.screenId == 'D-10' && widget.screenId != 'D-10') {
      _navigationTimer?.cancel();
      _navigationTimer = null;
      _navigationStarted = false;
      _stopForegroundLocation();
    }
    if (oldWidget.screenId != 'D-10' && widget.screenId == 'D-10') {
      _queueNavigationStart();
    }
    if (oldWidget.screenId == 'D-11' && widget.screenId != 'D-11') {
      _qrTimer?.cancel();
      _qrTimer = null;
    }
    if (oldWidget.screenId != 'D-11' && widget.screenId == 'D-11') {
      _queueQrInitialization();
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    unawaited(_locationSubscription?.cancel());
    if (_locationTrackingActive) {
      unawaited(_activeLocationService?.stopForegroundTracking());
    }
    _qrTimer?.cancel();
    super.dispose();
  }

  bool get _isUrdu => Localizations.localeOf(context).languageCode == 'ur';
  String _c(String en, String ur) => _isUrdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (widget.screenId) {
      'D-07' => _c('New request alert', 'نئی درخواست کا الرٹ'),
      'D-08' => _c('Declaration and accept', 'اعلان اور قبولیت'),
      'D-09' => _c('Accepted route preview', 'قبول شدہ راستے کا پیش نظارہ'),
      'D-10' => _c('On the way', 'راستے میں'),
      'D-11' => _c('Arrival check-in', 'آمد کا اندراج'),
      'D-12' => _c('Thank you', 'شکریہ'),
      'D-13' => _c('Not able to donate today', 'آج عطیہ ممکن نہیں'),
      'D-14' => _c('Eligibility information', 'اہلیت کی معلومات'),
      _ => _c('Donor journey', 'عطیہ دہندہ کا سفر'),
    };
    final disableMotion = LLMotionPreferences.shouldDisableAnimations(context);
    return Scaffold(
      appBar:
          widget.screenId == 'D-09' ||
              (_showsAlertPage &&
                  _pageState != DonorPageState.loading &&
                  _pageState != DonorPageState.empty)
          ? null
          : LLAppBar(
              title: title,
              leading: IconButton(
                tooltip: _c('Back', 'واپس'),
                onPressed: () => context.go(LLRoutePaths.splash),
                icon: const Icon(Icons.arrow_back),
              ),
              textScale: MediaQuery.textScalerOf(context).scale(1),
            ),
      body: SafeArea(
        top: false,
        child: AnimatedSwitcher(
          duration: disableMotion ? Duration.zero : LLMotion.fast,
          child: _stateBody(
            l10n,
            key: ValueKey('$_pageState-${widget.screenId}'),
          ),
        ),
      ),
    );
  }

  Widget _stateBody(AppLocalizations l10n, {required Key key}) {
    if (_pageState == DonorPageState.loading) {
      return ListView(
        key: key,
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: const [
          LLSkeleton(height: 220, radius: LLRadii.card),
          SizedBox(height: 16),
          LLSkeleton(height: 26, width: 210),
          SizedBox(height: 12),
          LLSkeleton(height: 88),
          SizedBox(height: 16),
          LLSkeleton(height: 56),
        ],
      );
    }
    if (_pageState == DonorPageState.empty) {
      return ListView(
        key: key,
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          const SizedBox(height: 100),
          LLEmptyState(
            title: _c('No active visit', 'کوئی فعال وزٹ نہیں'),
            message: _c(
              'An accepted request will appear here when one is available.',
              'قبول کی گئی درخواست دستیاب ہونے پر یہاں دکھائی دے گی۔',
            ),
            icon: Icons.volunteer_activism_outlined,
            action: LLButton(
              label: _c(
                'View eligibility information',
                'اہلیت کی معلومات دیکھیں',
              ),
              variant: LLButtonVariant.outline,
              onPressed: () => _open('D-14'),
            ),
          ),
        ],
      );
    }

    if (widget.screenId == 'D-09' && _pageState == DonorPageState.success) {
      return _routePreviewPage(key: key);
    }

    if (_showsAlertPage) return _alertPage(key: key);

    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(
        LLSpacing.screen,
        8,
        LLSpacing.screen,
        32,
      ),
      children: [
        _sampleBanner(),
        if (_pageState == DonorPageState.offline) ...[
          const SizedBox(height: 12),
          LLBanner(
            message: _c(
              'Offline. Saved details are shown; updates will wait '
                  'until you reconnect.',
              'آف لائن ہیں۔ محفوظ معلومات دکھائی جا رہی ہیں؛ '
                          'دوبارہ '
                  'کنیکٹ ہونے پر اپ ڈیٹ ہوگا۔',
            ),
            kind: LLBannerKind.offline,
          ),
        ],
        if (_pageState == DonorPageState.error) ...[
          const SizedBox(height: 12),
          LLBanner(
            message: _c(
              'This information could not be refreshed. Try again '
                  'when connected.',
              'معلومات تازہ نہیں ہو سکیں۔ کنکشن بحال ہونے پر '
                          'دوبارہ '
                  'کوشش کریں۔',
            ),
            kind: LLBannerKind.error,
          ),
          const SizedBox(height: 8),
          LLButton(
            label: _c('Try again', 'دوبارہ کوشش کریں'),
            variant: LLButtonVariant.outline,
            onPressed: () =>
                setState(() => _pageState = DonorPageState.success),
          ),
        ],
        const SizedBox(height: 12),
        switch (widget.screenId) {
          'D-07' => _alert(),
          'D-08' => _requestDetails(),
          'D-09' => _acceptedRoutePreview(),
          'D-10' => _onTheWay(),
          'D-11' => _arrivalCheckIn(),
          'D-12' => _thankYou(),
          'D-13' => _deferral(),
          'D-14' => _eligibility(l10n),
          _ => _unknownScreen(),
        },
      ],
    );
  }

  Widget _sampleBanner() => Semantics(
    label: _c(
      'Sample data. Demonstration only.',
      'نمونہ ڈیٹا۔ صرف مظاہرے کے لیے۔',
    ),
    child: LLCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.science_outlined, color: LLColors.lifeRed, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _c(
                'Sample data · demonstration only',
                'نمونہ ڈیٹا · صرف مظاہرے کے لیے',
              ),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );

  String _requestText(String key, String fallback) {
    final value = _request[key];
    if (value == null || value.toString().trim().isEmpty) return fallback;
    return value.toString();
  }

  /// A request value as shown to the reader; stored values stay unchanged.
  String _shown(String key, String fallback) =>
      localizedSample(_requestText(key, fallback), urdu: _isUrdu);

  LLUrgency get _requestUrgency => switch (_request['urgency']) {
    'emergency' => LLUrgency.emergency,
    'scheduled' => LLUrgency.scheduled,
    _ => LLUrgency.urgent,
  };

  Widget _alert() {
    final alertState = widget.alertState ?? _request['state'] as String?;
    if (alertState == 'closed' || alertState == 'taken') {
      final taken = alertState == 'taken';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LLEmptyState(
            title: taken
                ? _c('This request has been taken', 'یہ درخواست قبول ہو چکی ہے')
                : _c('This request is closed', 'یہ درخواست بند ہو چکی ہے'),
            message: taken
                ? _c(
                    'Another donor has already accepted this sample request. '
                        'No action is needed.',
                    'ایک اور عطیہ دہندہ یہ نمونہ درخواست قبول کر چکا ہے۔ آپ '
                        'کو کچھ کرنے کی ضرورت نہیں۔',
                  )
                : _c(
                    'The requester or blood bank closed this sample request. '
                        'No further response is needed.',
                    'درخواست گزار یا بلڈ بینک نے یہ نمونہ درخواست بند کر دی '
                        'ہے۔ مزید جواب درکار نہیں۔',
                  ),
            icon: taken ? Icons.check_circle_outline : Icons.lock_outline,
            action: LLButton(
              label: _c('Back to donor home', 'عطیہ دہندہ کے صفحے پر واپس'),
              variant: LLButtonVariant.outline,
              onPressed: () => context.go(LLRoutePaths.donorJourney('D-06')),
            ),
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }

  /// True while D-07 shows an open request with the hero layout.
  bool get _showsAlertPage {
    final alertState = widget.alertState ?? _request['state'] as String?;
    return widget.screenId == 'D-07' &&
        alertState != 'closed' &&
        alertState != 'taken';
  }

  int? _requestNumber(String key) => switch (_request[key]) {
    final int value => value,
    final num value => value.round(),
    _ => null,
  };

  /// FR-NOT-003 / FR-LIVE-001: alert detail. No patient name or phone.
  Widget _alertPage({required Key key}) {
    final theme = Theme.of(context);
    final group = _requestText('bloodGroup', 'A+');
    final units = _shown('units', '2 units');
    final unitCount = RegExp(r'\d+').firstMatch(units)?.group(0) ?? units;
    final component = _shown('component', _c('Whole blood', 'مکمل خون'));
    final hospital = _shown('hospital', _c('Sample Hospital', 'نمونہ ہسپتال'));
    final urgency = _requestUrgency;
    final seconds = _requestNumber('respondWithinSeconds');
    final window = _requestNumber('responseWindowSeconds') ?? seconds;
    final eta = _requestNumber('etaMinutes');
    final km = _request['distanceKm'];
    final distance = km is num
        ? _c('${km.toStringAsFixed(1)} km', '${km.toStringAsFixed(1)} کلومیٹر')
        : null;
    final top = MediaQuery.paddingOf(context).top;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final ink = theme.colorScheme.onSurface;

    return Stack(
      key: key,
      children: [
        ListView(
          padding: EdgeInsets.only(bottom: 130 + 50 * textScale),
          children: [
            LLHeroPanel(
              kind: LLHeroKind.alert,
              padding: EdgeInsets.fromLTRB(20, math.max(48, top + 4), 20, 42),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: LLGlassButton(
                          // Mirrors itself in right-to-left layouts.
                          icon: Icons.chevron_left,
                          tooltip: _c('Back', 'واپس'),
                          onPressed: () => context.go(LLRoutePaths.splash),
                        ),
                      ),
                      LLDropHero(bloodGroup: group),
                    ],
                  ),
                  const SizedBox(height: 8),
                  LLHeartbeat(
                    active: urgency == LLUrgency.emergency,
                    child: LLUrgencyPill(
                      urgency: urgency,
                      label: localizedSample(
                        _requestText('urgency', 'urgent'),
                        urdu: _isUrdu,
                      ).toUpperCase(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_isUrdu) const SizedBox(height: 4),
                  Text(
                    _c(
                      '$units of ${component.toLowerCase()} needed',
                      '$units $component درکار ہیں',
                    ),
                    textAlign: TextAlign.center,
                    style: llHeroText(
                      context,
                      28,
                      FontWeight.w800,
                    ).copyWith(letterSpacing: _isUrdu ? 0 : -.6),
                  ),
                  if (_isUrdu) const SizedBox(height: 4),
                  const SizedBox(height: 6),
                  Text(
                    distance == null ? hospital : '$hospital · $distance',
                    textAlign: TextAlign.center,
                    style: llHeroText(
                      context,
                      14,
                      FontWeight.w500,
                      LLColors.pureWhite.withValues(alpha: .88),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _responseWindow(seconds, window),
                ],
              ),
            ),
            // Tiles overlap the hero's wave edge, as designed.
            Transform.translate(
              offset: const Offset(0, -20),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: LLSpacing.screen,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_pageState == DonorPageState.offline) ...[
                      LLBanner(
                        message: _c(
                          'Offline. Saved details are shown; updates will wait '
                              'until you reconnect.',
                          'آف لائن ہیں۔ محفوظ معلومات دکھائی جا رہی ہیں؛ '
                          'دوبارہ '
                              'کنیکٹ ہونے پر اپ ڈیٹ ہوگا۔',
                        ),
                        kind: LLBannerKind.offline,
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (_pageState == DonorPageState.error) ...[
                      LLBanner(
                        message: _c(
                          'This information could not be refreshed. Try again '
                              'when connected.',
                          'معلومات تازہ نہیں ہو سکیں۔ کنکشن بحال ہونے پر '
                          'دوبارہ '
                              'کوشش کریں۔',
                        ),
                        kind: LLBannerKind.error,
                      ),
                      LLButton(
                        label: _c('Try again', 'دوبارہ کوشش کریں'),
                        variant: LLButtonVariant.outline,
                        onPressed: () =>
                            setState(() => _pageState = DonorPageState.success),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: LLFactTile(
                            label: _c('Group', 'گروپ'),
                            value: group,
                            large: true,
                            valueDirection: TextDirection.ltr,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LLFactTile(
                            label: _c('Component', 'جزو'),
                            value: component,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: LLFactTile(
                            label: _c('Units', 'یونٹ'),
                            value: unitCount,
                            large: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    LLMapCard(
                      semanticLabel: _c(
                        'Illustration of a route to the hospital',
                        'ہسپتال تک راستے کا خاکہ',
                      ),
                      etaLabel: eta == null
                          ? null
                          : _c('Estimated $eta min', 'اندازاً $eta منٹ'),
                      distanceLabel: distance,
                    ),
                    if (distance == null) ...[
                      const SizedBox(height: 8),
                      Text(
                        _c(
                          'Pilot location not configured · no distance shown',
                          'پائلٹ مقام ترتیب نہیں دیا گیا · '
                          'فاصلہ نہیں دکھایا گیا',
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    _trustLine(
                      Icons.lock_outline,
                      _c(
                        'We share your number only after you accept.',
                        'آپ کا نمبر صرف قبول کرنے کے بعد شیئر ہوتا ہے۔',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _trustLine(
                      Icons.verified_user_outlined,
                      _c(
                        'Appears eligible. Final screening at the centre.',
                        'بظاہر اہل ہیں۔ حتمی اسکریننگ مرکز پر ہوگی۔',
                      ),
                    ),
                    const SizedBox(height: 8),
                    _trustLine(
                      Icons.science_outlined,
                      _c(
                        'Sample data · demonstration only',
                        'نمونہ ڈیٹا · صرف مظاہرے کے لیے',
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton(
                        onPressed: _showDisclaimer,
                        style: TextButton.styleFrom(foregroundColor: ink),
                        child: Text(_c('Medical disclaimer', 'طبی وضاحت')),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: LLDockedActions(
            primaryLabel: _c('Accept', 'قبول کریں'),
            onPrimary: () => _open('D-08'),
            secondaryLabel: _c('Decline', 'معذرت'),
            onSecondary: _confirmDecline,
          ),
        ),
      ],
    );
  }

  Widget _responseWindow(int? seconds, int? window) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
    decoration: llGlassDecoration(28),
    child: Row(
      children: [
        if (seconds != null)
          LLCountdownRing(
            remaining: Duration(seconds: seconds),
            total: Duration(seconds: window ?? seconds),
          )
        else
          const Icon(
            Icons.hourglass_top_rounded,
            color: LLColors.pureWhite,
            size: 40,
          ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                seconds == null
                    ? _c(
                        'Response window not configured',
                        'جواب کی مدت ترتیب نہیں دی گئی',
                      )
                    : _c('min left', 'منٹ باقی'),
                style: llHeroText(context, 16, FontWeight.w700),
              ),
              Text(
                seconds == null
                    ? _c(
                        'No deadline is available in this sample.',
                        'اس نمونے میں آخری وقت موجود نہیں۔',
                      )
                    : _c('Time left to respond', 'جواب دینے کے لیے باقی وقت'),
                style: llHeroText(
                  context,
                  13,
                  FontWeight.w500,
                  LLColors.pureWhite.withValues(alpha: .9),
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _trustLine(IconData icon, String text) => Row(
    children: [
      Icon(icon, size: 22, color: Theme.of(context).colorScheme.onSurface),
      const SizedBox(width: 12),
      Expanded(
        child: Text(
          text,
          style: llHeroText(
            context,
            14,
            FontWeight.w700,
            Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ),
    ],
  );

  Future<void> _showDisclaimer() => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(_c('Medical disclaimer', 'طبی وضاحت')),
      content: Text(
        _c(
          'LifeLink coordinates requests. It does not decide medical '
              'fitness. Final screening is done at the centre.',
          'لائف لنک درخواستوں میں رابطہ کرتا ہے۔ یہ طبی اہلیت کا فیصلہ نہیں '
              'کرتا۔ حتمی اسکریننگ مرکز پر ہوتی ہے۔',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(_c('Close', 'بند کریں')),
        ),
      ],
    ),
  );

  Future<void> _confirmDecline() async {
    final decline = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _c('Decline this request?', 'کیا آپ معذرت کرنا چاہتے ہیں؟'),
        ),
        content: Text(
          _c(
            'That is fine. Nothing is shared with the requester.',
            'کوئی بات نہیں۔ درخواست گزار کو کچھ شیئر نہیں ہوتا۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_c('Go back', 'واپس جائیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_c('Yes, decline', 'جی، معذرت')),
          ),
        ],
      ),
    );
    if (decline != true || !mounted) return;
    DemoStoreScope.of(context).setValue('donorOutcome', 'declined');
    context.go(LLRoutePaths.donorJourney('D-06'));
  }

  Widget _requestDetails() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Request details', 'درخواست کی تفصیل'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      LLCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _c('Sample request', 'نمونہ درخواست'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            _detailRow(
              _c('Blood group', 'بلڈ گروپ'),
              _requestText('bloodGroup', 'A+'),
            ),
            _detailRow(
              _c('Component', 'اجزا'),
              _shown('component', _c('Whole blood', 'مکمل خون')),
            ),
            _detailRow(
              _c('Units', 'یونٹس'),
              '${_shown('units', '2 units')} · ${_c('sample', 'نمونہ')}',
            ),
            _detailRow(
              _c('Hospital', 'ہسپتال'),
              _shown('hospital', _c('Sample Hospital', 'نمونہ ہسپتال')),
            ),
            _detailRow(
              _c('Distance', 'فاصلہ'),
              _c('Not available in sample', 'نمونے میں دستیاب نہیں'),
            ),
            _detailRow(
              _c('Deadline', 'آخری وقت'),
              _c('Not configured', 'ترتیب نہیں دیا گیا'),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      LLCard(
        child: Text(
          _c(
            'No patient name or requester phone is shown. Final '
                'screening takes place at the centre.',
            'مریض کا نام یا درخواست گزار کا فون نہیں دکھایا جاتا۔ '
                'حتمی اسکریننگ مرکز پر ہوگی۔',
          ),
        ),
      ),
      const SizedBox(height: 16),
      _acceptConsentPanel(),
    ],
  );

  HealthQuestionSet _configuredHealthQuestions(DemoStore store) {
    final config = store.mapValue('healthQuestionSet');
    return config.isEmpty
        ? HealthQuestionSet.demoSample
        : HealthQuestionSet.fromConfiguration(config);
  }

  bool get _hasCompleteHealthAnswers {
    final store = DemoStoreScope.of(context);
    final questions = _configuredHealthQuestions(store).questions;
    final answers = store.mapValue('profile')['healthAnswers'];
    if (questions.isEmpty || answers is! Map) return false;
    return questions.every((question) => answers[question.id] is bool);
  }

  Widget _healthReconfirmationPanel() {
    final store = DemoStoreScope.of(context);
    final questions = _configuredHealthQuestions(store).questions;
    final profile = store.mapValue('profile');
    final answers = profile['healthAnswers'];
    final answered = answers is Map
        ? questions.where((question) => answers[question.id] is bool).length
        : 0;
    final complete = _hasCompleteHealthAnswers;
    return LLCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _c(
              'Self-declared health answers',
              'صحت سے متعلق خود بیان کردہ جوابات',
            ),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: LLSpacing.unit),
          Text(
            _c(
              '$answered of ${questions.length} sample answers saved '
                  'in your donor profile.',
              'آپ کے عطیہ دہندہ پروفائل میں ${questions.length} میں سے '
                  '$answered نمونہ جوابات محفوظ ہیں۔',
            ),
          ),
          Text(
            _c(
              'The blood bank reviews them during final screening.',
              'بلڈ بینک حتمی اسکریننگ کے دوران ان کا جائزہ لیتا ہے۔',
            ),
          ),
          const SizedBox(height: LLSpacing.unit * 2),
          LLButton(
            label: complete
                ? _c('Review saved answers', 'محفوظ جوابات دیکھیں')
                : _c('Complete sample questions', 'نمونہ سوالات مکمل کریں'),
            variant: LLButtonVariant.outline,
            icon: Icons.fact_check_outlined,
            onPressed: () => context.go(
              '${LLRoutePaths.donorJourney('D-03')}?returnTo=D-08',
            ),
          ),
          if (complete) ...[
            const SizedBox(height: LLSpacing.unit),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _reconfirmedHealthAnswers,
              onChanged: (value) =>
                  setState(() => _reconfirmedHealthAnswers = value ?? false),
              title: Text(
                _c(
                  'I have reviewed and reconfirm these answers '
                      'for this request.',
                  'میں نے اس درخواست کے لیے ان جوابات کا جائزہ لے کر '
                      'دوبارہ تصدیق کی ہے۔',
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _acceptConsentPanel() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Can you travel to this centre?', 'کیا آپ اس مرکز تک جا سکتے ہیں؟'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      LLCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _shown('hospital', _c('Sample Hospital', 'نمونہ ہسپتال')),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _c(
                'Pilot location not configured',
                'پائلٹ مقام ترتیب نہیں دیا گیا',
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _c(
                'This preview does not contact a requester or confirm a '
                    'donation. The blood bank performs final screening.',
                'یہ پیش نظارہ درخواست گزار سے رابطہ یا عطیہ کی تصدیق نہیں '
                    'کرتا۔ حتمی اسکریننگ بلڈ بینک کرے گا۔',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      _healthReconfirmationPanel(),
      _acceptanceCheck(
        value: _feelsWellToday,
        label: _c(
          'I feel well today',
          'میں آج خود کو ٹھیک محسوس کر رہا/رہی ہوں',
        ),
        onChanged: (value) => setState(() => _feelsWellToday = value),
      ),
      _acceptanceCheck(
        value: _canTravel,
        label: _c(
          'I can reach the centre before the deadline',
          'میں آخری وقت سے پہلے مرکز پہنچ سکتا/سکتی ہوں',
        ),
        onChanged: (value) => setState(() => _canTravel = value),
      ),
      _acceptanceCheck(
        value: _understandsFinalScreening,
        label: _c(
          'I understand final screening is done at the centre',
          'میں سمجھتا/سمجھتی ہوں کہ حتمی اسکریننگ مرکز پر ہوگی',
        ),
        onChanged: (value) =>
            setState(() => _understandsFinalScreening = value),
      ),
      const SizedBox(height: 12),
      _acceptSlide(),
      const SizedBox(height: 8),
      LLButton(
        label: _c('Not now', 'ابھی نہیں'),
        variant: LLButtonVariant.outline,
        onPressed: () => _open('D-07'),
      ),
    ],
  );

  bool get _readyToAccept =>
      _feelsWellToday &&
      _canTravel &&
      _understandsFinalScreening &&
      _reconfirmedHealthAnswers &&
      _hasCompleteHealthAnswers;

  Widget _acceptanceCheck({
    required bool value,
    required String label,
    required ValueChanged<bool> onChanged,
  }) => CheckboxListTile(
    value: value,
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.leading,
    onChanged: (next) => onChanged(next ?? false),
    title: Text(label),
  );

  Widget _acceptSlide() => Semantics(
    container: true,
    enabled: _readyToAccept,
    label: _c('Slide to accept · Demo', 'سلائیڈ کر کے قبول کریں · ڈیمو'),
    value: '${(_acceptProgress * 100).round()}%',
    increasedValue:
        '${((_acceptProgress + .1).clamp(0.0, 1.0) * 100).round()}%',
    decreasedValue:
        '${((_acceptProgress - .1).clamp(0.0, 1.0) * 100).round()}%',
    onIncrease: _readyToAccept
        ? () => _changeAcceptProgress((_acceptProgress + .1).clamp(0.0, 1.0))
        : null,
    onDecrease: _readyToAccept
        ? () => _changeAcceptProgress((_acceptProgress - .1).clamp(0.0, 1.0))
        : null,
    child: LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final maxStart = (width - 56).clamp(0.0, width);
        final ready = _readyToAccept;
        return GestureDetector(
          key: const ValueKey('donor-accept-slider'),
          behavior: HitTestBehavior.opaque,
          onTapDown: ready
              ? (details) =>
                    _setAcceptFromPosition(details.localPosition.dx, width)
              : null,
          onHorizontalDragUpdate: ready
              ? (details) =>
                    _setAcceptFromPosition(details.localPosition.dx, width)
              : null,
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(LLRadii.pill),
              border: Border.all(color: Theme.of(context).dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                PositionedDirectional(
                  start: 0,
                  top: 0,
                  bottom: 0,
                  width: 56 + maxStart * _acceptProgress,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          LLColors.lifeRed.withValues(alpha: .16),
                          LLColors.lifeRed.withValues(alpha: .4),
                        ],
                      ),
                    ),
                  ),
                ),
                Center(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 62,
                    ),
                    child: Text(
                      _c(
                        'Slide to accept · Demo',
                        'سلائیڈ کر کے قبول کریں · ڈیمو',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: ready
                            ? Theme.of(context).colorScheme.onSurface
                            : Theme.of(context).disabledColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: maxStart * _acceptProgress,
                  top: 4,
                  bottom: 4,
                  child: Container(
                    width: 56,
                    decoration: BoxDecoration(
                      color: ready
                          ? LLColors.lifeRed
                          : Theme.of(context).disabledColor,
                      borderRadius: BorderRadius.circular(LLRadii.pill),
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: LLColors.pureWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );

  void _setAcceptFromPosition(double position, double width) {
    final trackWidth = (width - 56).clamp(1.0, width);
    var value = ((position - 28) / trackWidth).clamp(0.0, 1.0);
    if (Directionality.of(context) == TextDirection.rtl) {
      value = 1 - value;
    }
    _changeAcceptProgress(value);
  }

  void _changeAcceptProgress(double value) {
    setState(() => _acceptProgress = value.clamp(0.0, 1.0));
    if (_acceptProgress >= .98 && _readyToAccept) _acceptRequest();
  }

  void _acceptRequest() {
    if (!_readyToAccept) return;
    final store = DemoStoreScope.of(context);
    final donorProfile = store.mapValue('profile')
      ..['healthAnswersReconfirmedAt'] = DateTime.now()
          .toUtc()
          .toIso8601String();
    store.setMapValue('profile', donorProfile);
    final requestId = store.stringValue('activeDonorRequestId');
    final savedRequests = store.listValue('requests');
    final activeIndex = savedRequests.indexWhere(
      (request) => request['id'] == requestId,
    );
    if (activeIndex >= 0) {
      final accepted = {
        ...savedRequests[activeIndex],
        'state': 'accepted',
        'acceptedByDemoDonor': true,
        'acceptedAt': DateTime.now().toUtc().toIso8601String(),
      };
      savedRequests[activeIndex] = accepted;
      store
        ..setValue('requests', savedRequests)
        ..setMapValue('activeRequest', accepted);
    }
    store.setValue('donorStage', 'accepted');
    _open('D-09');
  }

  Widget _detailRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            // FR-GEN-001: a bare blood group must not reorder to "+A".
            textDirection:
                _bloodGroupValue.hasMatch(value) || value.startsWith('1 ·')
                ? TextDirection.ltr
                : null,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  int? get _configuredEtaSeconds {
    final value = _request['etaSeconds'];
    if (value is int && value > 0) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      if (parsed != null && parsed > 0) return parsed;
    }
    return null;
  }

  String _formatEta(int seconds) {
    final minutes = seconds ~/ 60;
    final remainder = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${remainder.toString().padLeft(2, '0')}';
  }

  String get _etaSummary {
    final seconds = _remainingEtaSeconds ?? _configuredEtaSeconds;
    if (seconds == null) {
      return _c(
        'Sample ETA · not configured',
        'نمونہ متوقع وقت · ترتیب نہیں دیا گیا',
      );
    }
    return '${_c('Sample ETA · ', 'نمونہ متوقع وقت · ')}${_formatEta(seconds)}';
  }

  void _queueNavigationStart() {
    if (_navigationStarted || _navigationStartQueued) return;
    _navigationStartQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigationStartQueued = false;
      if (mounted && widget.screenId == 'D-10') _startNavigation();
    });
  }

  void _startNavigation() {
    if (_navigationStarted) return;
    _navigationStarted = true;
    _initialEtaSeconds = _configuredEtaSeconds;
    _remainingEtaSeconds = _initialEtaSeconds;
    final store = DemoStoreScope.of(context)
      ..setValue('donorStage', 'on_the_way');
    _updateSharedRequest('on_the_way');
    unawaited(_startForegroundLocationIfConsented(store));
    _navigationTimer = Timer.periodic(const Duration(seconds: 15), (timer) {
      if (!mounted || widget.screenId != 'D-10') {
        timer.cancel();
        return;
      }
      final remaining = _remainingEtaSeconds;
      final initial = _initialEtaSeconds;
      setState(() {
        if (remaining != null && initial != null) {
          _remainingEtaSeconds = math.max(0, remaining - 15);
          _routeProgress = 1 - (_remainingEtaSeconds! / initial);
        } else {
          _routeProgress = math.min(1, _routeProgress + 0.125);
        }
      });
      store.setMapValue('donorNavigation', {
        'progress': _routeProgress,
        'remainingEtaSeconds': _remainingEtaSeconds,
        'updatedAt': DateTime.now().toUtc().toIso8601String(),
      });
      if (_routeProgress >= 1) timer.cancel();
    });
  }

  Future<void> _startForegroundLocationIfConsented(DemoStore store) async {
    // The Demo flow never starts device tracking. Live mode must explicitly
    // opt in and a native LocationService adapter must be injected.
    if (!store.boolValue('liveMode') ||
        !store.boolValue('liveLocationConsent')) {
      return;
    }
    final service = LocationServiceScope.of(context);
    final started = await service.startForegroundTracking();
    if (!started) return;
    if (!mounted || widget.screenId != 'D-10') {
      await service.stopForegroundTracking();
      return;
    }
    _activeLocationService = service;
    _locationTrackingActive = true;
    _locationSubscription = service.fixes.listen((fix) {
      if (!mounted || widget.screenId != 'D-10') return;
      if (!fix.latitude.isFinite || !fix.longitude.isFinite) return;
      setState(() => _lastLiveFix = fix);
    });
  }

  void _stopForegroundLocation() {
    unawaited(_locationSubscription?.cancel());
    _locationSubscription = null;
    final service = _activeLocationService;
    _activeLocationService = null;
    if (_locationTrackingActive && service != null) {
      unawaited(service.stopForegroundTracking());
    }
    _locationTrackingActive = false;
    _lastLiveFix = null;
  }

  void _updateSharedRequest(
    String state, {
    Map<String, Object?> extra = const {},
  }) {
    final store = DemoStoreScope.of(context);
    final requestId = store.stringValue('activeDonorRequestId');
    final requests = store.listValue('requests');
    final index = requests.indexWhere((request) => request['id'] == requestId);
    if (index < 0) return;
    final updated = {...requests[index], 'state': state, ...extra};
    requests[index] = updated;
    store
      ..setValue('requests', requests)
      ..setMapValue('activeRequest', updated);
  }

  Widget _routePreviewPage({required Key key}) => LayoutBuilder(
    key: key,
    builder: (context, constraints) => Stack(
      children: [
        Positioned.fill(
          child: Semantics(
            image: true,
            label: _c(
              'Illustrative route preview to the sample blood bank. '
                  'No live location is used.',
              'نمونہ بلڈ بینک تک راستے کا خاکہ۔ لائیو مقام استعمال نہیں ہوتا۔',
            ),
            child: ExcludeSemantics(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: LLMotionPreferences.shouldDisableAnimations(context)
                    ? Duration.zero
                    : LLMotion.slow,
                curve: LLMotion.standard,
                builder: (context, progress, _) => CustomPaint(
                  painter: _IsometricRoutePainter(
                    foreground: Theme.of(context).colorScheme.onSurface,
                    route: LLColors.lifeRed,
                    accent: LLColors.redTint50,
                    background: Theme.of(context).colorScheme.surface,
                    progress: progress,
                  ),
                ),
              ),
            ),
          ),
        ),
        PositionedDirectional(
          top: LLSpacing.unit * 3,
          start: LLSpacing.screen,
          end: LLSpacing.screen,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: LLSpacing.cardGap,
            runSpacing: LLSpacing.unit * 2,
            children: [
              Material(
                color: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: .94),
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: _c('Back to alert', 'الرٹ پر واپس جائیں'),
                  onPressed: () => _open('D-08'),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              Chip(
                avatar: const Icon(Icons.check_circle, color: LLColors.lifeRed),
                label: Text(_c('Accepted · Demo', 'قبول · ڈیمو')),
              ),
            ],
          ),
        ),
        PositionedDirectional(
          start: LLSpacing.screen,
          end: LLSpacing.screen,
          bottom: LLSpacing.screen,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: constraints.maxHeight * .58),
            child: SingleChildScrollView(
              child: LLGlassCard(
                padding: const EdgeInsets.all(LLSpacing.screen),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.local_hospital_outlined,
                          color: LLColors.lifeRed,
                        ),
                        const SizedBox(width: LLSpacing.unit * 2),
                        Expanded(
                          child: Text(
                            _c('Destination', 'منزل'),
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: LLSpacing.cardGap),
                    Text(
                      _requestText(
                        'hospital',
                        _c(
                          'Sample partner blood bank',
                          'نمونہ شراکت دار بلڈ بینک',
                        ),
                      ),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: LLSpacing.cardGap),
                    if (MediaQuery.textScalerOf(context).scale(1) > 1.15) ...[
                      _routeFact(
                        _c('Distance', 'فاصلہ'),
                        _c('Not configured', 'ترتیب نہیں دیا گیا'),
                      ),
                      const SizedBox(height: LLSpacing.cardGap),
                      _routeFact(
                        _c('Estimated arrival', 'متوقع آمد'),
                        _etaSummary,
                      ),
                    ] else
                      Row(
                        children: [
                          Expanded(
                            child: _routeFact(
                              _c('Distance', 'فاصلہ'),
                              _c('Not configured', 'ترتیب نہیں دیا گیا'),
                            ),
                          ),
                          const SizedBox(width: LLSpacing.cardGap),
                          Expanded(
                            child: _routeFact(
                              _c('Estimated arrival', 'متوقع آمد'),
                              _etaSummary,
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: LLSpacing.cardGap),
                    Text(
                      _c(
                        'Illustrative route preview · not live navigation',
                        'مثالی راستہ · لائیو نیویگیشن نہیں',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: LLSpacing.cardGap),
                    LLButton(
                      label: _c(
                        'Start navigation · Demo',
                        'نیویگیشن شروع کریں · ڈیمو',
                      ),
                      icon: Icons.directions_rounded,
                      onPressed: () => _open('D-10'),
                    ),
                    const SizedBox(height: LLSpacing.unit * 2),
                    LLButton(
                      label: _c('Cancel visit', 'وزٹ منسوخ کریں'),
                      variant: LLButtonVariant.outline,
                      onPressed: _confirmCancel,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _routeFact(String title, String value) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(title, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: LLSpacing.unit),
      Text(value, style: Theme.of(context).textTheme.titleSmall),
    ],
  );

  Widget _acceptedRoutePreview() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Request accepted · Demo', 'درخواست قبول · ڈیمو'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      _builtInMap(),
      const SizedBox(height: 12),
      LLCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _c('Destination', 'منزل'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              _requestText(
                'hospital',
                _c('Sample partner blood bank', 'نمونہ شراکت دار بلڈ بینک'),
              ),
            ),
            const SizedBox(height: 10),
            Semantics(
              liveRegion: true,
              label: _etaSummary,
              child: Text(_etaSummary),
            ),
            Text(
              _c(
                'This is an illustrative route preview. Live navigation '
                    'begins on the next screen.',
                'یہ راستے کا مثالی پیش نظارہ ہے۔ اگلی اسکرین پر لائیو '
                    'نیویگیشن شروع ہوگی۔',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 16),
      LLButton(
        label: _c('Start navigation · Demo', 'نیویگیشن شروع کریں · ڈیمو'),
        icon: Icons.directions,
        onPressed: () => _open('D-10'),
      ),
      const SizedBox(height: 8),
      LLButton(
        label: _c('Cancel visit', 'وزٹ منسوخ کریں'),
        variant: LLButtonVariant.outline,
        onPressed: _confirmCancel,
      ),
    ],
  );

  Widget _onTheWay() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _cancelled
            ? _c('Visit cancelled', 'وزٹ منسوخ ہو گیا')
            : _c('Travel to the blood bank', 'بلڈ بینک تک جائیں'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      if (_cancelled)
        LLEmptyState(
          title: _c('This demo visit is cancelled', 'یہ ڈیمو وزٹ منسوخ ہے'),
          message: _c(
            'No requester contact details are shown in this preview.',
            'اس پیش نظارہ میں درخواست گزار کی رابطہ معلومات نہیں دکھائی جاتیں۔',
          ),
          icon: Icons.check_circle_outline,
        )
      else ...[
        _builtInMap(live: true),
        const SizedBox(height: 12),
        _etaRing(),
        const SizedBox(height: 12),
        LLCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _requestText(
                  'hospital',
                  _c('Sample partner blood bank', 'نمونہ شراکت دار بلڈ بینک'),
                ),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _c(
                  'Pilot location not configured',
                  'پائلٹ مقام ترتیب نہیں دیا گیا',
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _locationTrackingActive
                    ? _c(
                        'Foreground sharing is active with your consent; '
                            'the map remains illustrative. '
                            'Exact coordinates are not displayed.',
                        'آپ کی رضامندی سے پیش منظر شیئرنگ فعال ہے؛ '
                            'نقشہ خاکہ ہے۔ درست نقاط نہیں دکھائے جاتے۔',
                      )
                    : _c(
                        'Your exact location is not displayed '
                            'to the requester. Live location sharing '
                            'is not active in this demo.',
                        'درخواست گزار کو آپ کا درست مقام نہیں دکھایا جاتا۔ '
                            'اس ڈیمو میں لائیو مقام شیئرنگ فعال نہیں ہے۔',
                      ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LLButton(
          label: _c('I have arrived', 'میں پہنچ گیا/گئی ہوں'),
          icon: Icons.place_outlined,
          onPressed: () => _open('D-11'),
        ),
        const SizedBox(height: 8),
        LLButton(
          label: _c('Cancel visit', 'وزٹ منسوخ کریں'),
          variant: LLButtonVariant.outline,
          onPressed: _confirmCancel,
        ),
      ],
    ],
  );

  Widget _etaRing() {
    final initial = _initialEtaSeconds;
    final remaining = _remainingEtaSeconds;
    final ringValue = initial != null && remaining != null
        ? (remaining / initial).clamp(0.0, 1.0)
        : (1 - _routeProgress).clamp(0.0, 1.0);
    final summary = _etaSummary;
    return Semantics(
      liveRegion: true,
      label: _c('Navigation update. ', 'نیویگیشن اپ ڈیٹ۔ ') + summary,
      child: LLCard(
        child: Row(
          children: [
            SizedBox(
              width: 60,
              height: 60,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: ringValue),
                duration: LLMotion.slow,
                builder: (context, value, _) => CircularProgressIndicator(
                  value: value,
                  strokeWidth: 6,
                  backgroundColor: Theme.of(
                    context,
                  ).colorScheme.surfaceContainerHighest,
                  color: LLColors.lifeRed,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_c('Estimated arrival', 'متوقع آمد')),
                  AnimatedSwitcher(
                    duration:
                        LLMotionPreferences.shouldDisableAnimations(context)
                        ? Duration.zero
                        : LLMotion.fast,
                    transitionBuilder: (child, animation) => ClipRect(
                      child: SlideTransition(
                        position:
                            Tween<Offset>(
                                  begin: const Offset(0, .65),
                                  end: Offset.zero,
                                )
                                .chain(CurveTween(curve: LLMotion.standard))
                                .animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                    ),
                    child: Text(
                      summary,
                      key: ValueKey(summary),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _builtInMap({bool live = false}) => Semantics(
    image: true,
    liveRegion: live,
    label: live
        ? _locationTrackingActive
              ? _lastLiveFix == null
                    ? _c(
                        'Schematic route; foreground location service is '
                            'active with consent. Exact coordinates are '
                            'not shown.',
                        'خاکہ راستہ؛ رضامندی کے ساتھ پیش منظر مقام سروس '
                            'فعال ہے۔ درست نقاط نہیں دکھائے جاتے۔',
                      )
                    : _c(
                        'Schematic route; a foreground location update '
                            'was received with consent. Exact '
                            'coordinates are not shown.',
                        'خاکہ راستہ؛ رضامندی سے پیش منظر مقام اپ ڈیٹ ملا۔ '
                            'درست نقاط نہیں دکھائے جاتے۔',
                      )
              : _c(
                  'Demo route progress '
                      '${(_routeProgress * 100).round()} percent; '
                      'schematic marker only, no device location.',
                  'ڈیمو راستے کی پیش رفت '
                      '${(_routeProgress * 100).round()} فیصد؛ '
                      'صرف خاکہ نشان، ڈیوائس مقام نہیں۔',
                )
        : _c(
            'Illustrative map preview, not a live route',
            'مثالی نقشہ، لائیو راستہ نہیں',
          ),
    child: Container(
      height: live ? 250 : 220,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(LLRadii.card),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExcludeSemantics(
        child: Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(end: _routeProgress),
                duration: LLMotionPreferences.shouldDisableAnimations(context)
                    ? Duration.zero
                    : LLMotion.slow,
                curve: LLMotion.standard,
                builder: (context, progress, _) => CustomPaint(
                  painter: _IsometricRoutePainter(
                    foreground: Theme.of(context).colorScheme.onSurface,
                    route: LLColors.lifeRed,
                    accent: LLColors.redTint50,
                    background: Theme.of(context).colorScheme.surface,
                    progress: live ? progress : 1,
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: LLSpacing.unit * 2,
              end: LLSpacing.unit * 2,
              child: Chip(
                avatar: const Icon(
                  Icons.local_hospital_outlined,
                  color: LLColors.lifeRed,
                ),
                label: Text(_c('Sample destination', 'نمونہ منزل')),
              ),
            ),
            PositionedDirectional(
              start: LLSpacing.unit * 2,
              bottom: LLSpacing.unit * 2,
              child: Chip(
                avatar: Icon(
                  live ? Icons.navigation_rounded : Icons.my_location_rounded,
                  color: LLColors.lifeRed,
                ),
                label: Text(
                  live
                      ? _c('Moving sample marker', 'حرکت کرتا نمونہ نشان')
                      : _c('You · sample', 'آپ · نمونہ'),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  String get _qrRequestId {
    final storeId = DemoStoreScope.of(
      context,
    ).stringValue('activeDonorRequestId');
    if (storeId.isNotEmpty) return storeId;
    return _request['id'] as String? ?? 'sample-alert-01';
  }

  void _queueQrInitialization() {
    if (_qrInitQueued || _qrInitialized) return;
    _qrInitQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _qrInitQueued = false;
      if (mounted && widget.screenId == 'D-11') _initializeDemoQr();
    });
  }

  void _initializeDemoQr() {
    if (_qrInitialized) return;
    final store = DemoStoreScope.of(context);
    final cached = store.mapValue('demoQr');
    final cachedToken = DemoQrToken.fromMap(cached);
    if (cachedToken != null && cachedToken.requestId == _qrRequestId) {
      _qrToken = cachedToken;
      _qrUsed = cached['used'] == true;
      _qrScanned = cached['scanned'] == true;
    } else {
      _refreshDemoQr();
    }
    _qrInitialized = true;
    if (mounted) setState(() {});
    _qrTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && widget.screenId == 'D-11') setState(() {});
    });
  }

  void _refreshDemoQr() {
    final token = DemoQrToken.issue(requestId: _qrRequestId);
    _qrToken = token;
    _qrUsed = false;
    _qrScanned = false;
    DemoStoreScope.of(context).setMapValue('demoQr', token.toMap());
    if (mounted) setState(() {});
  }

  int _qrSecondsRemaining(DemoQrToken token) =>
      math.max(0, token.expiresAt.difference(DateTime.now().toUtc()).inSeconds);

  void _simulateStaffScan() {
    final token = _qrToken;
    if (token == null || _qrUsed || !token.verify()) {
      setState(() {});
      return;
    }
    DemoStoreScope.of(context)
      ..setMapValue('demoQr', {...token.toMap(used: true), 'scanned': true})
      ..setValue('donorStage', 'arrived');
    _updateSharedRequest('arrived');
    setState(() {
      _qrUsed = true;
      _qrScanned = true;
    });
  }

  void _chooseScanOutcome(String outcome) {
    final store = DemoStoreScope.of(context);
    final occurredAt = DateTime.now().toUtc();
    store.setValue('donorOutcome', outcome);
    if (outcome == 'donated') {
      final requestId = _qrRequestId;
      final history = store.listValue('donorHistory');
      if (!history.any((entry) => entry['requestId'] == requestId)) {
        history.add({
          'id': 'donation-$requestId',
          'requestId': requestId,
          'donatedAt': occurredAt.toIso8601String(),
          'bloodGroup': _requestText('bloodGroup', 'A+'),
          'hospital': _requestText(
            'hospital',
            _c('Sample Hospital', 'نمونہ ہسپتال'),
          ),
          'recordedBy': 'simulated-staff',
          'sample': true,
          'readOnly': true,
        });
      }
      store.setValue('donorHistory', history);
      final profile = store.mapValue('profile');
      final config = store.mapValue('eligibilityConfig');
      final gender = (profile['gender'] as String? ?? '').toLowerCase().trim();
      final interval = switch (gender) {
        'man' || 'male' => config['maleIntervalDays'] as int?,
        'woman' || 'female' => config['femaleIntervalDays'] as int?,
        _ => null,
      };
      store
        ..setValue(
          'cooldownUntil',
          interval == null
              ? 0
              : occurredAt.add(Duration(days: interval)).millisecondsSinceEpoch,
        )
        ..setValue('donorStage', 'donated');
      _updateSharedRequest(
        'fulfilled',
        extra: {
          'donorOutcome': 'donated',
          'fulfilledAt': occurredAt.toIso8601String(),
        },
      );
    } else {
      store.setValue('donorStage', 'deferred');
      _updateSharedRequest('searching', extra: {'donorOutcome': 'deferred'});
    }
    _open(outcome == 'donated' ? 'D-12' : 'D-13');
  }

  Widget _arrivalCheckIn() {
    final token = _qrToken;
    final remaining = token == null ? 0 : _qrSecondsRemaining(token);
    final expired = token == null || !token.verify();
    final expiredBorder = (remaining / 60).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          _c('Show this at the desk', 'کاؤنٹر پر یہ دکھائیں'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        LLGlassCard(
          child: Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(LLSpacing.cardGap),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [LLColors.deepCrimson, LLColors.lifeRed],
                  ),
                  borderRadius: BorderRadius.circular(LLRadii.card),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.qr_code_2_rounded,
                      color: LLColors.pureWhite,
                      size: LLSpacing.heroIcon,
                    ),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _c('Check-in code', 'چیک اِن کوڈ'),
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(
                                  color: LLColors.pureWhite,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: LLSpacing.unit),
                          Text(
                            '${ltrIsolate(_requestText('bloodGroup', 'A+'))} · '
                            '${_shown('units', 'Sample units')}',
                            textDirection: TextDirection.ltr,
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(color: LLColors.pureWhite),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              Text(
                _c(
                  'Demo QR, simulate staff scan',
                  'ڈیمو کیو آر، اسٹاف اسکین کی نقل',
                ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 10),
              if (token != null && !expired && !_qrUsed)
                CustomPaint(
                  painter: _QrExpiryBorderPainter(progress: expiredBorder),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Semantics(
                      image: true,
                      label: _c(
                        'Demo-only locally signed check-in QR, cached on '
                            'this device.',
                        'صرف ڈیمو کے لیے مقامی طور پر دستخط شدہ '
                            'چیک اِن کیو آر، اس آلے پر محفوظ۔',
                      ),
                      child: QrImageView(
                        data: token.value,
                        size: 208,
                        backgroundColor: LLColors.pureWhite,
                        errorCorrectionLevel: QrErrorCorrectLevel.M,
                      ),
                    ),
                  ),
                )
              else if (_qrInitialized)
                Text(
                  _qrScanned
                      ? _c(
                          'This Demo QR was used.',
                          'یہ ڈیمو کیو آر استعمال ہو چکا ہے۔',
                        )
                      : _c(
                          'Demo QR expired. Refresh to continue.',
                          'ڈیمو کیو آر ختم ہو گیا۔ جاری رکھنے کے لیے '
                              'تازہ کریں۔',
                        ),
                  textAlign: TextAlign.center,
                )
              else
                const LLSkeleton(height: 220, radius: LLRadii.card),
              const SizedBox(height: 10),
              if (token != null && !expired && !_qrUsed)
                Semantics(
                  liveRegion: true,
                  label: _c(
                    'Demo QR expires in $remaining seconds.',
                    'ڈیمو کیو آر $remaining سیکنڈ میں ختم ہو گا۔',
                  ),
                  child: Text(
                    _c(
                      'Expires in $remaining seconds · Demo',
                      'اختتام میں $remaining سیکنڈ · ڈیمو',
                    ),
                  ),
                ),
              Text(
                _c(
                  'Demo key only · not valid for Live use.',
                  'صرف ڈیمو کلید · لائیو استعمال کے لیے درست نہیں۔',
                ),
                style: Theme.of(context).textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LLCard(
          child: Text(
            _c(
              'Final screening takes place at the centre.',
              'حتمی اسکریننگ مرکز پر ہوگی۔',
            ),
          ),
        ),
        const SizedBox(height: 16),
        if (!_qrScanned) ...[
          LLButton(
            label: _c('Simulate staff scan', 'اسٹاف اسکین کی نقل کریں'),
            icon: Icons.qr_code_scanner,
            onPressed: token != null && !expired && !_qrUsed
                ? _simulateStaffScan
                : null,
          ),
          if (expired) ...[
            const SizedBox(height: 8),
            LLButton(
              label: _c('Refresh Demo QR', 'ڈیمو کیو آر تازہ کریں'),
              variant: LLButtonVariant.outline,
              onPressed: _refreshDemoQr,
            ),
          ],
        ] else ...[
          Text(
            _c(
              'Choose the sample staff outcome',
              'نمونہ اسٹاف نتیجہ منتخب کریں',
            ),
          ),
          const SizedBox(height: 8),
          LLButton(
            label: _c('Donated', 'عطیہ کیا'),
            onPressed: () => _chooseScanOutcome('donated'),
          ),
          const SizedBox(height: 8),
          LLButton(
            label: _c('Deferred', 'ملتوی'),
            variant: LLButtonVariant.outline,
            onPressed: () => _chooseScanOutcome('deferred'),
          ),
        ],
      ],
    );
  }

  Widget _thankYou() {
    final recorded =
        DemoStoreScope.of(context).stringValue('donorOutcome') == 'donated';
    final reduceMotion = LLMotionPreferences.shouldDisableAnimations(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c(
            'Celebration illustration for a simulated Demo outcome.',
            'ڈیمو کے فرضی نتیجے کے لیے جشن کی تصویر۔',
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LLRadii.card),
            child: Container(
              height: 220,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [LLColors.deepCrimson, LLColors.lifeRed],
                ),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: reduceMotion ? Duration.zero : LLMotion.hero,
                curve: LLMotion.decelerate,
                builder: (context, progress, _) => CustomPaint(
                  painter: _CelebrationBurstPainter(
                    progress: progress,
                    color: LLColors.redTint50,
                  ),
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: LLColors.pureWhite.withValues(alpha: .16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: LLColors.pureWhite.withValues(alpha: .58),
                          width: 2,
                        ),
                      ),
                      child: const Padding(
                        padding: EdgeInsets.all(LLSpacing.cardGap),
                        child: Icon(
                          Icons.check_rounded,
                          size: LLSpacing.heroIcon,
                          color: LLColors.pureWhite,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Text(
          _c('Thank you for showing up', 'آنے کا شکریہ'),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: LLSpacing.cardGap),
        LLCard(
          child: Column(
            children: [
              Text(
                recorded
                    ? _c(
                        'Simulated staff saved this outcome locally in Demo; '
                            'it is not a Live donation record.',
                        'فرضی اسٹاف نے یہ نتیجہ ڈیمو میں '
                            'مقامی طور پر محفوظ کیا؛ یہ لائیو '
                            'عطیہ ریکارڈ نہیں۔',
                      )
                    : _c(
                        'Demo preview only. No donation record '
                            'has been created.',
                        'صرف ڈیمو پیش نظارہ۔ عطیہ ریکارڈ نہیں بنایا گیا۔',
                      ),
                textAlign: TextAlign.center,
              ),
              if (recorded) ...[
                const SizedBox(height: LLSpacing.cardGap),
                Chip(
                  avatar: const Icon(
                    Icons.science_outlined,
                    color: LLColors.lifeRed,
                  ),
                  label: Text(_c('Demo outcome saved', 'ڈیمو نتیجہ محفوظ')),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: LLSpacing.screen),
        LLButton(
          label: _c('View eligibility information', 'اہلیت کی معلومات دیکھیں'),
          variant: LLButtonVariant.outline,
          onPressed: () => _open('D-14'),
        ),
        const SizedBox(height: LLSpacing.unit * 2),
        LLButton(
          label: _c('View donation history', 'عطیات کی تاریخ دیکھیں'),
          variant: LLButtonVariant.outline,
          onPressed: () => context.go(LLRoutePaths.donorJourney('D-15')),
        ),
      ],
    );
  }

  Widget _deferral() {
    final store = DemoStoreScope.of(context);
    final remindersEnabled = store.boolValue('notifyReeligible');
    final reduceMotion = LLMotionPreferences.shouldDisableAnimations(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c(
            'Gentle water-drop illustration for a no-pressure deferral.',
            'بغیر دباؤ کے التوا کے لیے نرم قطرے کی تصویر۔',
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LLRadii.card),
            child: Container(
              height: 190,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [LLColors.deepCrimson, LLColors.lifeRed],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: .75, end: 1),
                duration: reduceMotion ? Duration.zero : LLMotion.hero,
                curve: LLMotion.decelerate,
                builder: (context, progress, _) => CustomPaint(
                  painter: _DeferralPainter(progress: progress),
                  child: Center(
                    child: Icon(
                      Icons.water_drop_rounded,
                      size: LLSpacing.heroIcon * progress,
                      color: LLColors.pureWhite.withValues(alpha: .92),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Text(
          _c('Not able to donate today', 'آج عطیہ ممکن نہیں'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: LLSpacing.cardGap),
        LLCard(
          child: Text(
            _deferred
                ? _c(
                    'Your response was saved in this demo. '
                        'No reason is needed.',
                    'آپ کا جواب اس ڈیمو میں محفوظ ہو گیا۔ '
                        'وجہ بتانا ضروری نہیں۔',
                  )
                : _c(
                    'No reason is needed. A re-eligibility date has not been '
                        'configured for this sample.',
                    'وجہ بتانا ضروری نہیں۔ اس نمونے کے لیے دوبارہ اہلیت کی '
                        'تاریخ ترتیب نہیں دی گئی۔',
                  ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        SwitchListTile.adaptive(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: LLSpacing.unit,
          ),
          value: remindersEnabled,
          onChanged: (value) {
            store.setValue('notifyReeligible', value);
            setState(() {});
          },
          title: Text(
            _c(
              'Remind me when I can check again',
              'دوبارہ جانچ کے وقت یاد دہانی',
            ),
          ),
          subtitle: Text(
            _c(
              'Demo preference only. No reminder is scheduled.',
              'صرف ڈیمو ترجیح۔ کوئی یاد دہانی شیڈول نہیں کی گئی۔',
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        if (!_deferred)
          LLButton(
            label: _c('Confirm for this demo', 'اس ڈیمو کے لیے تصدیق کریں'),
            onPressed: () {
              setState(() => _deferred = true);
              store
                ..setValue('donorOutcome', 'deferred')
                ..setValue('donorStage', 'deferred');
            },
          ),
        const SizedBox(height: LLSpacing.unit * 2),
        LLButton(
          label: _c(
            'Back to eligibility information',
            'اہلیت کی معلومات پر واپس جائیں',
          ),
          variant: LLButtonVariant.outline,
          onPressed: () => _open('D-14'),
        ),
      ],
    );
  }

  Widget _eligibility(AppLocalizations l10n) {
    final store = DemoStoreScope.of(context);
    final cooldownMillis = store.intValue('cooldownUntil');
    final nextEligible = cooldownMillis > 0
        ? DateTime.fromMillisecondsSinceEpoch(cooldownMillis)
        : null;
    final now = DateTime.now();
    final remainingDays = nextEligible == null
        ? 0
        : math.max(0, nextEligible.difference(now).inDays);
    final config = store.mapValue('eligibilityConfig');
    final configLabel =
        config['reviewLabel'] as String? ??
        'Sample configuration · medical review pending';
    final formattedDate = nextEligible == null
        ? ''
        : MaterialLocalizations.of(context).formatMediumDate(nextEligible);
    final dateLabel = nextEligible == null
        ? _c(
            'No next eligible date is configured for this sample profile.',
            'اس نمونہ پروفائل کے لیے اگلی اہلیت کی تاریخ ترتیب نہیں دی گئی۔',
          )
        : '${_c('Next eligible date · ', 'اگلی اہلیت کی تاریخ · ')}'
              '$formattedDate';
    final heroHeight = MediaQuery.textScalerOf(context).scale(1) > 1.4
        ? 360.0
        : 190.0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c(
            'Illustrative sample eligibility status; not a medical decision.',
            'اہلیت کی مثالی حالت؛ طبی فیصلہ نہیں۔',
          ),
          child: Container(
            height: heroHeight,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [LLColors.deepCrimson, LLColors.lifeRed],
              ),
              borderRadius: BorderRadius.circular(LLRadii.card),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(double.infinity, heroHeight),
                  painter: _EligibilityHaloPainter(
                    progress: remainingDays > 0 ? .38 : 1,
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      remainingDays > 0
                          ? Icons.hourglass_bottom_rounded
                          : Icons.favorite_rounded,
                      size: LLSpacing.heroIcon,
                      color: LLColors.pureWhite,
                    ),
                    const SizedBox(height: LLSpacing.unit * 2),
                    Text(
                      remainingDays > 0
                          ? _c('Sample cooldown', 'نمونہ وقفہ')
                          : _c('Sample eligibility', 'نمونہ اہلیت'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: LLColors.pureWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _c('Demonstration only', 'صرف مظاہرے کے لیے'),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: LLColors.pureWhite,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Text(
          _c('Eligibility and cooldown', 'اہلیت اور وقفہ'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        LLCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(configLabel, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 10),
              Text(dateLabel),
              if (remainingDays > 0) ...[
                const SizedBox(height: 6),
                Text('${_c('Days remaining · ', 'باقی دن · ')}$remainingDays'),
              ],
              const SizedBox(height: 10),
              Text(l10n.text('finalScreening')),
              const SizedBox(height: 10),
              Text(
                _c(
                  'This sample configuration is pending medical review; '
                      'it is not a medical decision.',
                  'یہ نمونہ ترتیب طبی جائزے کی منتظر ہے؛ یہ طبی فیصلہ نہیں۔',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LLButton(
          label: _c('View donation history', 'عطیات کی تاریخ دیکھیں'),
          variant: LLButtonVariant.outline,
          onPressed: () => context.go(LLRoutePaths.donorJourney('D-15')),
        ),
        const SizedBox(height: 8),
        LLButton(
          label: _c('Back to donor home', 'عطیہ دہندہ ہوم پر واپس جائیں'),
          onPressed: () => context.go(LLRoutePaths.donorJourney('D-06')),
        ),
      ],
    );
  }

  Widget _unknownScreen() => LLEmptyState(
    title: _c('Screen not available', 'اسکرین دستیاب نہیں'),
    message: _c(
      'This donor screen ID is not in this batch.',
      'یہ عطیہ دہندہ اسکرین شناخت اس بیچ میں نہیں ہے۔',
    ),
  );

  Future<void> _confirmCancel() async {
    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_c('Cancel this visit?', 'یہ وزٹ منسوخ کریں؟')),
        content: Text(
          _c(
            'This only changes the sample journey. No contact details '
                'are shared.',
            'یہ صرف نمونہ سفر بدلتا ہے۔ رابطہ معلومات شیئر نہیں ہوتیں۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(_c('Keep visit', 'وزٹ جاری رکھیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(_c('Cancel visit', 'وزٹ منسوخ کریں')),
          ),
        ],
      ),
    );
    if (shouldCancel == true && mounted) {
      setState(() => _cancelled = true);
      _open('D-10');
    }
  }

  void _open(String screenId) =>
      context.go(LLRoutePaths.donorJourney(screenId));
}

class _EligibilityHaloPainter extends CustomPainter {
  const _EligibilityHaloPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final haloPaint = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .11)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var index = 1; index <= 3; index++) {
      canvas.drawCircle(center, 28 + index * 24 * progress, haloPaint);
    }
    final orbit = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .65)
      ..style = PaintingStyle.fill;
    for (var index = 0; index < 6; index++) {
      final angle = math.pi * 2 * index / 6;
      final radius = 96 * progress;
      canvas.drawCircle(
        center.translate(math.cos(angle) * radius, math.sin(angle) * radius),
        3,
        orbit,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _EligibilityHaloPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

class _DeferralPainter extends CustomPainter {
  const _DeferralPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final center = size.center(Offset.zero);
    for (var ring = 1; ring <= 3; ring++) {
      canvas.drawCircle(
        center,
        size.shortestSide * (.17 + ring * .11) * progress,
        paint,
      );
    }
    final dotPaint = Paint()..color = LLColors.pureWhite.withValues(alpha: .56);
    for (var i = 0; i < 8; i++) {
      final angle = math.pi * 2 * i / 8;
      final radius = size.shortestSide * (.34 + .03 * math.sin(angle));
      canvas.drawCircle(
        center.translate(math.cos(angle) * radius, math.sin(angle) * radius),
        3.5,
        dotPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DeferralPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

class _CelebrationBurstPainter extends CustomPainter {
  const _CelebrationBurstPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final fade = (1 - progress).clamp(0.0, 1.0);
    final ringPaint = Paint()
      ..color = color.withValues(alpha: fade * .56)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas
      ..drawCircle(center, size.shortestSide * .18 * progress, ringPaint)
      ..drawCircle(center, size.shortestSide * .3 * progress, ringPaint);
    final dropPaint = Paint()..color = color.withValues(alpha: fade * .8);
    for (var i = 0; i < 12; i++) {
      final angle = math.pi * 2 * i / 12;
      final radius = size.shortestSide * (.22 + .2 * progress);
      final point = center.translate(
        math.cos(angle) * radius,
        math.sin(angle) * radius,
      );
      canvas.drawCircle(point, 3 + 3 * fade, dropPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CelebrationBurstPainter oldDelegate) =>
      progress != oldDelegate.progress || color != oldDelegate.color;
}

class _QrExpiryBorderPainter extends CustomPainter {
  const _QrExpiryBorderPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(3),
      const Radius.circular(LLRadii.card),
    );
    final track = Paint()
      ..color = LLColors.deepCrimson.withValues(alpha: .18)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;
    canvas.drawRRect(rrect, track);
    if (progress <= 0) return;
    final path = Path()..addRRect(rrect);
    final metric = path.computeMetrics().first;
    final sweep = metric.extractPath(0, metric.length * progress.clamp(0, 1));
    final border = Paint()
      ..color = progress < .2 ? LLColors.lifeRed : LLColors.deepCrimson
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(sweep, border);
  }

  @override
  bool shouldRepaint(covariant _QrExpiryBorderPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

class _IsometricRoutePainter extends CustomPainter {
  const _IsometricRoutePainter({
    required this.foreground,
    required this.route,
    required this.accent,
    required this.background,
    required this.progress,
  });

  final Color foreground;
  final Color route;
  final Color accent;
  final Color background;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [background, LLColors.pearlMist.withValues(alpha: .72)],
        ).createShader(bounds),
    );

    final grid = Paint()
      ..color = foreground.withValues(alpha: .055)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final cell = size.width / 5.2;
    for (var row = -2; row < 9; row++) {
      final y = size.height * .48 + row * cell * .48;
      final line = Path()
        ..moveTo(-size.width * .25, y)
        ..lineTo(size.width * 1.25, y - size.width * .72);
      canvas.drawPath(line, grid);
      final cross = Path()
        ..moveTo(-size.width * .25, y)
        ..lineTo(size.width * 1.25, y + size.width * .72);
      canvas.drawPath(cross, grid);
    }

    final blockPaint = Paint()..style = PaintingStyle.fill;
    final blocks = <Rect>[
      Rect.fromLTWH(size.width * .1, size.height * .16, cell * .9, cell * .5),
      Rect.fromLTWH(size.width * .62, size.height * .22, cell * .8, cell * .42),
      Rect.fromLTWH(size.width * .22, size.height * .43, cell * .7, cell * .42),
      Rect.fromLTWH(size.width * .68, size.height * .46, cell * .75, cell * .4),
    ];
    for (var i = 0; i < blocks.length; i++) {
      final rect = blocks[i];
      final shade = accent.withValues(alpha: i.isEven ? .16 : .1);
      blockPaint.color = shade;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(LLRadii.input)),
        blockPaint,
      );
      final roof = Path()
        ..moveTo(rect.left, rect.top)
        ..lineTo(rect.left + rect.width * .2, rect.top - 9)
        ..lineTo(rect.right + 8, rect.top - 9)
        ..lineTo(rect.right, rect.top)
        ..close();
      canvas.drawPath(roof, Paint()..color = foreground.withValues(alpha: .06));
    }

    final start = Offset(size.width * .13, size.height * .69);
    final end = Offset(size.width * .82, size.height * .35);
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..cubicTo(
        size.width * .24,
        size.height * .83,
        size.width * .34,
        size.height * .5,
        size.width * .49,
        size.height * .56,
      )
      ..cubicTo(
        size.width * .64,
        size.height * .62,
        size.width * .65,
        size.height * .28,
        end.dx,
        end.dy,
      );
    final metric = path.computeMetrics().first;
    final routePath = metric.extractPath(
      0,
      metric.length * progress.clamp(0.0, 1.0),
    );
    canvas
      ..drawPath(
        path,
        Paint()
          ..color = route.withValues(alpha: .13)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 12
          ..strokeCap = StrokeCap.round,
      )
      ..drawPath(
        routePath,
        Paint()
          ..color = route
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );

    final sourcePaint = Paint()..color = route.withValues(alpha: .18);
    canvas
      ..drawCircle(start, 19, sourcePaint)
      ..drawCircle(start, 8, Paint()..color = LLColors.pureWhite)
      ..drawCircle(
        start,
        8,
        Paint()
          ..color = route
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );

    final markerTangent = metric.getTangentForOffset(
      metric.length * progress.clamp(0.0, 1.0),
    );
    final marker = markerTangent?.position ?? start;
    canvas.drawCircle(
      marker.translate(0, 8),
      16,
      Paint()..color = route.withValues(alpha: .13),
    );
    final pin = Path()
      ..moveTo(marker.dx, marker.dy + 18)
      ..cubicTo(
        marker.dx - 2,
        marker.dy + 12,
        marker.dx - 13,
        marker.dy + 1,
        marker.dx - 13,
        marker.dy - 7,
      )
      ..arcToPoint(
        Offset(marker.dx + 13, marker.dy - 7),
        radius: const Radius.circular(13),
        clockwise: false,
      )
      ..cubicTo(
        marker.dx + 13,
        marker.dy + 1,
        marker.dx + 2,
        marker.dy + 12,
        marker.dx,
        marker.dy + 18,
      )
      ..close();
    canvas
      ..drawShadow(pin, LLColors.deepShadow.withValues(alpha: .24), 5, true)
      ..drawPath(pin, Paint()..color = route);
    final crossPaint = Paint()
      ..color = LLColors.pureWhite
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(marker.translate(-4, -7), marker.translate(4, -7), crossPaint)
      ..drawLine(marker.translate(0, -11), marker.translate(0, -3), crossPaint);
  }

  @override
  bool shouldRepaint(covariant _IsometricRoutePainter oldDelegate) =>
      progress != oldDelegate.progress ||
      foreground != oldDelegate.foreground ||
      route != oldDelegate.route ||
      accent != oldDelegate.accent ||
      background != oldDelegate.background;
}
