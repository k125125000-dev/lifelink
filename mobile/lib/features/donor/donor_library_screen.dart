import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';

/// Demo-only donor history, campaigns, preferences, and centre directory.
/// No real donation, campaign, availability, or centre data is fabricated.
class DonorLibraryScreen extends StatefulWidget {
  const DonorLibraryScreen({super.key, required this.screenId, this.state});

  final String screenId;
  final DonorLibraryState? state;

  @override
  State<DonorLibraryScreen> createState() => _DonorLibraryScreenState();
}

enum DonorLibraryState {
  loading,
  empty,
  error,
  offline,
  success,
  locationOff,
  noCentres,
  stockUnverified,
  centreClosed,
  mapsDown,
}

class _DonorLibraryScreenState extends State<DonorLibraryScreen> {
  late DonorLibraryState _state = widget.state ?? DonorLibraryState.success;
  bool _available = false;
  bool _quietHours = true;
  int _quietStartMinutes = 23 * 60;
  int _quietEndMinutes = 6 * 60;
  bool _emergencyOverride = false;
  int _dailyAlertCap = 3;
  bool _doNotContact = false;
  final TextEditingController _availableUntilController =
      TextEditingController();
  String? _availabilityUntilError;
  bool _preferencesHydrated = false;
  int _selectedCampaignIndex = 0;
  int? _selectedCampaignSlot;
  bool _badgeAwardsHydrated = false;
  final Set<String> _newlyUnlockedBadgeIds = <String>{};
  final Set<String> _campaignFilters = <String>{};
  String? _historyYear;
  int _selectedCentreIndex = 0;
  bool _filterOpenNow = false;
  bool _filterAccepting = false;
  bool _filterCampaignToday = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (!_preferencesHydrated && store.isLoaded) {
      _available = store.boolValue('availability');
      _quietHours = store.boolValue('quietHours', fallback: true);
      _quietStartMinutes = store.intValue(
        'quietStartMinutes',
        fallback: 23 * 60,
      );
      _quietEndMinutes = store.intValue('quietEndMinutes', fallback: 6 * 60);
      _emergencyOverride = store.boolValue('emergencyOverride');
      _dailyAlertCap = store.intValue('dailyAlertCap', fallback: 3);
      _doNotContact = store.boolValue('doNotContact');
      _availableUntilController.text = store.stringValue('availabilityUntil');
      _preferencesHydrated = true;
    }
    if (widget.screenId == 'D-18' && store.isLoaded && !_badgeAwardsHydrated) {
      _badgeAwardsHydrated = true;
      final earned = _verifiedBadgeIds(store);
      final seen = store.mapValue('badgeCelebrationsSeen');
      final unseen = earned.where((id) => seen[id] != true).toSet();
      _newlyUnlockedBadgeIds.addAll(unseen);
      if (unseen.isNotEmpty) {
        final updated = {...seen, for (final id in unseen) id: true};
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            DemoStoreScope.of(
              context,
            ).setMapValue('badgeCelebrationsSeen', updated);
          }
        });
      }
    }
  }

  @override
  void dispose() {
    _availableUntilController.dispose();
    super.dispose();
  }

  bool get _isUrdu => Localizations.localeOf(context).languageCode == 'ur';
  String _c(String en, String ur) => _isUrdu ? ur : en;

  @override
  Widget build(BuildContext context) {
    final title = switch (widget.screenId) {
      'D-15' => _c('Donation history', 'عطیات کی تاریخ'),
      'D-16' => _c('Campaigns', 'مہمات'),
      'D-17' => _c('Campaign details', 'مہم کی تفصیل'),
      'D-18' => _c('Badges', 'بیجز'),
      'D-19' => _c('Availability and quiet hours', 'دستیابی اور خاموش اوقات'),
      'D-20' => _c('Nearby centres', 'قریبی مراکز'),
      _ => _c('Donor', 'عطیہ دہندہ'),
    };
    final noMotion = LLMotionPreferences.shouldDisableAnimations(context);
    return Scaffold(
      appBar: widget.screenId == 'D-15'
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
      bottomNavigationBar: widget.screenId == 'D-15'
          ? _activityNavigationBar()
          : null,
      body: SafeArea(
        top: widget.screenId == 'D-15',
        child: AnimatedSwitcher(
          duration: noMotion ? Duration.zero : LLMotion.fast,
          child: _body(key: ValueKey('${widget.screenId}-$_state')),
        ),
      ),
    );
  }

  static const _campaignSamples = <_DemoCampaign>[
    _DemoCampaign(
      id: 'community-drive',
      name: 'Community Blood Drive',
      day: 'SAT',
      date: '19 DEC',
      distance: '0.8 km',
      time: '9:00 AM – 3:00 PM',
      slots: '12',
      groups: 'O- · A+ · B+',
      thisWeek: true,
      groupMatch: true,
    ),
    _DemoCampaign(
      id: 'campus-camp',
      name: 'Campus Blood Camp',
      day: 'WED',
      date: '6 JAN',
      distance: '3.4 km',
      time: '10:00 AM – 2:00 PM',
      slots: '4',
      groups: 'A+ · O+',
      thisWeek: false,
      groupMatch: true,
    ),
    _DemoCampaign(
      id: 'masjid-camp',
      name: 'Masjid Road Health Camp',
      day: 'SUN',
      date: '24 JAN',
      distance: '7.9 km',
      time: '9:00 AM – 1:00 PM',
      slots: '0',
      groups: 'O- · B+',
      thisWeek: false,
      groupMatch: false,
    ),
  ];

  Widget _body({required Key key}) {
    if (_state == DonorLibraryState.loading) {
      return ListView(
        key: key,
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: const [
          LLSkeleton(height: 96),
          SizedBox(height: 14),
          LLSkeleton(height: 120),
          SizedBox(height: 14),
          LLSkeleton(height: 56),
        ],
      );
    }
    if (_state == DonorLibraryState.empty) {
      return ListView(
        key: key,
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _demoBanner(),
          const SizedBox(height: LLSpacing.screen),
          _empty(_emptyMessage),
          const SizedBox(height: LLSpacing.cardGap),
          LLButton(
            label: _c('Try again', 'دوبارہ کوشش کریں'),
            variant: LLButtonVariant.outline,
            onPressed: () => setState(() => _state = DonorLibraryState.success),
          ),
        ],
      );
    }
    return ListView(
      key: key,
      padding: const EdgeInsets.fromLTRB(
        LLSpacing.screen,
        8,
        LLSpacing.screen,
        32,
      ),
      children: [
        if (widget.screenId == 'D-15') _activityHeader() else _demoBanner(),
        if (_state == DonorLibraryState.offline) ...[
          const SizedBox(height: 12),
          LLBanner(
            kind: LLBannerKind.offline,
            message: _c(
              'Offline. Cached information may be out of date.',
              'آف لائن ہیں۔ محفوظ معلومات پرانی ہو سکتی ہیں۔',
            ),
          ),
        ],
        if (_state == DonorLibraryState.error) ...[
          const SizedBox(height: 12),
          LLBanner(
            kind: LLBannerKind.error,
            message: _c(
              'This information could not be refreshed.',
              'یہ معلومات تازہ نہیں ہو سکیں۔',
            ),
          ),
          const SizedBox(height: 8),
          LLButton(
            label: _c('Try again', 'دوبارہ کوشش کریں'),
            variant: LLButtonVariant.outline,
            onPressed: () => setState(() => _state = DonorLibraryState.success),
          ),
        ],
        const SizedBox(height: 12),
        switch (widget.screenId) {
          'D-15' => _history(),
          'D-16' => _campaigns(),
          'D-17' => _campaignDetail(),
          'D-18' => _badges(),
          'D-19' => _availability(),
          'D-20' => _centres(),
          _ => _empty(
            _c('This screen is not available.', 'یہ اسکرین دستیاب نہیں۔'),
          ),
        },
      ],
    );
  }

  Widget _demoBanner() => Semantics(
    label: _c(
      'Sample data. Demonstration only.',
      'نمونہ ڈیٹا۔ صرف مظاہرے کے لیے۔',
    ),
    child: LLCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          const Icon(Icons.science_outlined, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _c(
                'Demo preview · no live donor records',
                'ڈیمو پیش نظارہ · حقیقی ریکارڈ نہیں',
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _activityHeader() => Container(
    padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.card + 8),
      gradient: const RadialGradient(
        center: Alignment(1, -.8),
        radius: 1.4,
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
        Text(
          _c('Activity', 'سرگرمی'),
          style: Theme.of(context).textTheme.headlineLarge?.copyWith(
            color: LLColors.pureWhite,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: LLColors.pureWhite.withValues(alpha: .12),
            borderRadius: BorderRadius.circular(LLRadii.pill),
            border: Border.all(
              color: LLColors.pureWhite.withValues(alpha: .24),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: LLColors.pureWhite,
                    borderRadius: BorderRadius.circular(LLRadii.pill),
                  ),
                  child: Text(
                    _c('Donations', 'عطیات'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: LLColors.deepShadow,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Semantics(
                  button: true,
                  label: _c('Requests', 'درخواستیں'),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(LLRadii.pill),
                    onTap: () => context.go(LLRoutePaths.mobileScreen('R-11')),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        _c('Requests', 'درخواستیں'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: LLColors.pureWhite,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _c('Demo mode · sample records', 'ڈیمو موڈ · نمونہ ریکارڈ'),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: LLColors.pureWhite.withValues(alpha: .82),
          ),
        ),
      ],
    ),
  );

  Widget _history() {
    final history = DemoStoreScope.of(context).listValue('donorHistory');
    final years =
        history
            .map(
              (entry) => DateTime.tryParse(entry['donatedAt'] as String? ?? ''),
            )
            .whereType<DateTime>()
            .map((date) => date.year.toString())
            .toSet()
            .toList()
          ..sort((a, b) => b.compareTo(a));
    final filtered =
        history.where((entry) {
          if (_historyYear == null) return true;
          final date = DateTime.tryParse(entry['donatedAt'] as String? ?? '');
          return date?.year.toString() == _historyYear;
        }).toList()..sort((a, b) {
          final first = DateTime.tryParse(a['donatedAt'] as String? ?? '');
          final second = DateTime.tryParse(b['donatedAt'] as String? ?? '');
          return (second ?? DateTime(0)).compareTo(first ?? DateTime(0));
        });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LLGlassCard(
          child: Row(
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: LLColors.redTint50, width: 6),
                  color: LLColors.deepCrimson,
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: LLColors.pureWhite,
                  size: 42,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _c('Eligibility information', 'اہلیت کی معلومات'),
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _c(
                        'This Demo shows saved sample history only. '
                            'Eligibility is not assessed here.',
                        'یہ ڈیمو صرف محفوظ نمونہ تاریخ دکھاتا ہے۔ '
                            'یہاں اہلیت کا فیصلہ نہیں ہوتا۔',
                      ),
                    ),
                    TextButton(
                      onPressed: () => _open('D-14'),
                      child: Text(
                        _c('See eligibility details', 'اہلیت کی تفصیل دیکھیں'),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _historyYearChip(null, _c('All', 'تمام')),
            for (final year in years) _historyYearChip(year, year),
          ],
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          _empty(
            _c(
              'No confirmed donations are recorded in this demo.',
              'اس ڈیمو میں تصدیق شدہ عطیات کا کوئی ریکارڈ نہیں۔',
            ),
          )
        else
          for (var index = 0; index < filtered.length; index++)
            _historyEntry(
              filtered[index],
              isLast: index == filtered.length - 1,
            ),
        const SizedBox(height: 12),
        LLButton(
          label: _c('View badges', 'بیجز دیکھیں'),
          variant: LLButtonVariant.outline,
          onPressed: () => _open('D-18'),
        ),
      ],
    );
  }

  Widget _historyYearChip(String? year, String label) => ChoiceChip(
    label: Text(label),
    selected: _historyYear == year,
    onSelected: (_) => setState(() => _historyYear = year),
  );

  Widget _historyEntry(Map<String, Object?> entry, {required bool isLast}) {
    final date = DateTime.tryParse(entry['donatedAt'] as String? ?? '');
    final dateLabel = date == null
        ? _c('Date unavailable', 'تاریخ دستیاب نہیں')
        : MaterialLocalizations.of(context).formatMediumDate(date.toLocal());
    final groupLabel =
        entry['bloodGroup'] as String? ??
        _c('Blood group not set', 'بلڈ گروپ درج نہیں');
    final recordLabel = _c(
      'Sample donation · staff-recorded',
      'اسٹاف ریکارڈ نمونہ عطیہ',
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32,
            child: Column(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: const BoxDecoration(
                    color: LLColors.lifeRed,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.water_drop_rounded,
                    color: LLColors.pureWhite,
                    size: 18,
                  ),
                ),
                if (!isLast)
                  Container(width: 2, height: 92, color: LLColors.redTint50),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: LLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          dateLabel,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: LLColors.deepCrimson,
                          borderRadius: BorderRadius.circular(LLRadii.pill),
                        ),
                        child: Text(
                          _c('Sample record', 'نمونہ ریکارڈ'),
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: LLColors.pureWhite,
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    entry['hospital'] as String? ??
                        _c('Centre unavailable', 'مرکز دستیاب نہیں'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text('${ltrIsolate(groupLabel)} · $recordLabel'),
                  const SizedBox(height: 6),
                  Text(
                    _c(
                      'Read-only sample history',
                      'صرف مطالعے کے لیے نمونہ تاریخ',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _activityNavigationBar() {
    final labels = [
      _c('Home', 'گھر'),
      _c('Activity', 'سرگرمی'),
      _c('Need blood', 'خون چاہیے'),
      _c('Inbox', 'ان باکس'),
      _c('Profile', 'پروفائل'),
    ];
    final unread = DemoStoreScope.of(
      context,
    ).listValue('inbox').where((item) => item['read'] != true).length;
    return LLBottomNav(
      selectedIndex: 1,
      labels: labels,
      inboxBadge: unread,
      onDestinationSelected: (index) {
        final path = switch (index) {
          0 => LLRoutePaths.donorJourney('D-06'),
          1 => LLRoutePaths.donorJourney('D-15'),
          2 => LLRoutePaths.mobileScreen('R-01'),
          3 => LLRoutePaths.mobileScreen('G-11'),
          _ => LLRoutePaths.mobileScreen('G-12'),
        };
        context.go(path);
      },
    );
  }

  Widget _campaigns() {
    const campaigns = _campaignSamples;
    final profile = DemoStoreScope.of(context).mapValue('profile');
    final selectedGroup = profile['bloodGroup'] as String? ?? 'A+';
    final filters = [
      _c('Near me · 20 km', 'قریب · 20 کلومیٹر'),
      _c('This week', 'اس ہفتے'),
      _c('My blood group', 'میرا بلڈ گروپ'),
    ];
    final visible = campaigns.where((campaign) {
      if (_campaignFilters.contains(filters[1]) && !campaign.thisWeek) {
        return false;
      }
      if (_campaignFilters.contains(filters[2]) &&
          (!campaign.groupMatch || !campaign.groups.contains(selectedGroup))) {
        return false;
      }
      return true;
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c(
            'Illustrated community campaign scene',
            'کمیونٹی مہم کی تصویری جھلک',
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LLRadii.card),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: LLMotionPreferences.shouldDisableAnimations(context)
                  ? Duration.zero
                  : LLMotion.hero,
              curve: LLMotion.decelerate,
              builder: (context, progress, _) => CustomPaint(
                size: const Size(double.infinity, 184),
                painter: _CampaignHeroPainter(progress: progress),
                child: SizedBox(
                  height: 184,
                  child: Padding(
                    padding: const EdgeInsets.all(LLSpacing.screen),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        _c('Campaigns near you', 'آپ کے قریب مہمات'),
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: LLColors.pureWhite,
                              fontWeight: FontWeight.w800,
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
          _c(
            'All event details below are Demo sample data, '
                'not live availability.',
            'ذیل میں تقریب کی تمام تفصیل ڈیمو نمونہ ہے، '
                'لائیو دستیابی نہیں۔',
          ),
        ),
        const SizedBox(height: LLSpacing.unit * 2),
        Wrap(
          spacing: LLSpacing.unit * 2,
          runSpacing: LLSpacing.unit * 2,
          children: [
            for (final filter in filters)
              FilterChip(
                label: Text(filter),
                selected: _campaignFilters.contains(filter),
                onSelected: (selected) => setState(() {
                  if (selected) {
                    _campaignFilters.add(filter);
                  } else {
                    _campaignFilters.remove(filter);
                  }
                }),
              ),
          ],
        ),
        const SizedBox(height: LLSpacing.cardGap),
        if (visible.isEmpty)
          _empty(
            _c(
              'No sample campaigns match these filters.',
              'ان فلٹرز سے کوئی نمونہ مہم نہیں ملی۔',
            ),
          )
        else
          for (var index = 0; index < visible.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: .92, end: 1),
                duration: LLMotionPreferences.shouldDisableAnimations(context)
                    ? Duration.zero
                    : LLMotion.fast,
                curve: LLMotion.decelerate,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  alignment: Alignment.topCenter,
                  child: child,
                ),
                child: _campaignCard(
                  visible[index],
                  _campaignSamples.indexOf(visible[index]) ==
                      _selectedCampaignIndex,
                ),
              ),
            ),
        LLButton(
          label: _c('Nearby centres', 'قریبی مراکز'),
          icon: Icons.location_on_outlined,
          variant: LLButtonVariant.outline,
          onPressed: () => _open('D-20'),
        ),
      ],
    );
  }

  Widget _campaignCard(_DemoCampaign campaign, bool selected) => Semantics(
    button: true,
    label: _c(
      'Demo sample campaign ${campaign.name}. '
          '${campaign.slots} sample slots. Open details.',
      'ڈیمو نمونہ مہم ${campaign.name}۔ '
          '${campaign.slots} نمونہ سلاٹ۔ تفصیل کھولیں۔',
    ),
    child: InkWell(
      borderRadius: BorderRadius.circular(LLRadii.card),
      onTap: () {
        setState(
          () => _selectedCampaignIndex = _campaignSamples.indexWhere(
            (item) => item.id == campaign.id,
          ),
        );
        _open('D-17');
      },
      child: LLGlassCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 68,
              padding: const EdgeInsets.symmetric(vertical: LLSpacing.unit * 2),
              decoration: BoxDecoration(
                color: LLColors.lifeRed,
                borderRadius: BorderRadius.circular(LLRadii.input),
              ),
              child: Column(
                children: [
                  Text(
                    campaign.day,
                    style: const TextStyle(color: LLColors.pureWhite),
                  ),
                  Text(
                    campaign.date,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: LLColors.pureWhite,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    campaign.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Text('${campaign.time} · ${campaign.distance}'),
                  const SizedBox(height: LLSpacing.unit),
                  Text(
                    _c(
                      '${campaign.slots} sample slots · '
                          'groups ${ltrIsolate(campaign.groups)}',
                      '${campaign.slots} نمونہ سلاٹ · '
                          'گروپ ${ltrIsolate(campaign.groups)}',
                    ),
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Chip(
                    avatar: const Icon(Icons.science_outlined, size: 18),
                    label: Text(
                      selected
                          ? _c('Selected · Demo sample', 'منتخب · ڈیمو نمونہ')
                          : _c('Demo sample', 'ڈیمو نمونہ'),
                    ),
                  ),
                  LLButton(
                    label: _c('View campaign details', 'مہم کی تفصیل دیکھیں'),
                    variant: LLButtonVariant.outline,
                    onPressed: () {
                      setState(
                        () => _selectedCampaignIndex = _campaignSamples
                            .indexWhere((item) => item.id == campaign.id),
                      );
                      _open('D-17');
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _campaignDetail() {
    const slotTimes = [
      '9:00 AM',
      '9:30 AM',
      '10:00 AM',
      '10:30 AM',
      '11:00 AM',
      '11:30 AM',
    ];
    const sampleOpenSlots = [4, 3, 5, 2, 4, 6];
    final campaign =
        _campaignSamples[_selectedCampaignIndex.clamp(
          0,
          _campaignSamples.length - 1,
        )];
    final store = DemoStoreScope.of(context);
    final bookings = store.listValue('campaignBookings');
    final bookingIndex = bookings.indexWhere(
      (item) =>
          item['campaignId'] == campaign.id && item['status'] != 'cancelled',
    );
    final booking = bookingIndex < 0 ? null : bookings[bookingIndex];
    final isBooked = booking?['status'] == 'booked';
    final isWaitlisted = booking?['status'] == 'waitlisted';
    final fullCampaign = campaign.slots == '0';
    final slotIndex = booking?['slotIndex'] as int?;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c(
            'Illustrated community blood drive scene',
            'کمیونٹی بلڈ ڈرائیو کی تصویری جھلک',
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LLRadii.card),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: .92, end: 1),
              duration: LLMotionPreferences.shouldDisableAnimations(context)
                  ? Duration.zero
                  : LLMotion.hero,
              curve: LLMotion.decelerate,
              builder: (context, scale, child) =>
                  Transform.scale(scale: scale, child: child),
              child: CustomPaint(
                size: const Size(double.infinity, 210),
                painter: const _CampaignDetailPainter(),
                child: SizedBox(
                  height: 210,
                  child: Padding(
                    padding: const EdgeInsets.all(LLSpacing.screen),
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: Text(
                        campaign.date,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: LLColors.pureWhite,
                              fontWeight: FontWeight.w800,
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
        Text(campaign.name, style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: LLSpacing.unit),
        Chip(
          avatar: const Icon(Icons.science_outlined, size: 18),
          label: Text(_c('Demo sample campaign', 'ڈیمو نمونہ مہم')),
        ),
        LLGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _row(
                _c('Organizer', 'منتظم'),
                _c('Sample blood bank', 'نمونہ بلڈ بینک'),
              ),
              _row(
                _c('Date and time', 'تاریخ اور وقت'),
                '${campaign.day} ${campaign.date} · ${campaign.time}',
              ),
              _row(
                _c('Venue', 'مقام'),
                _c(
                  'Sample venue · not configured',
                  'نمونہ مقام · ترتیب نہیں دیا گیا',
                ),
              ),
              _row(_c('Distance · sample', 'فاصلہ · نمونہ'), campaign.distance),
              _row(
                _c('Groups · sample', 'گروپ · نمونہ'),
                ltrIsolate(campaign.groups),
              ),
              Text(
                _c(
                  'Final screening is done by blood bank staff. This Demo '
                      'preview does not confirm a place or a medical decision.',
                  'حتمی اسکریننگ بلڈ بینک کا عملہ کرتا ہے۔ یہ ڈیمو '
                      'پیش نظارہ جگہ یا طبی فیصلے کی تصدیق نہیں کرتا۔',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: LLSpacing.screen),
        if (isBooked) ...[
          Text(
            _c('Your sample slot is booked', 'آپ کا نمونہ سلاٹ بک ہو گیا'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: LLSpacing.cardGap),
          LLGlassCard(
            child: Column(
              children: [
                Text(
                  '${_c('Selected sample slot', 'منتخب نمونہ سلاٹ')} · '
                  '${slotTimes[slotIndex ?? 0]}',
                ),
                const SizedBox(height: LLSpacing.cardGap),
                Semantics(
                  image: true,
                  label: _c(
                    'Demo campaign check-in QR preview. '
                        'Not accepted by a centre.',
                    'ڈیمو مہم چیک اِن کیو آر پیش نظارہ۔ '
                        'مرکز پر قابل قبول نہیں۔',
                  ),
                  child: QrImageView(
                    data:
                        'lifelink-demo-campaign:'
                        '${campaign.id}:${slotIndex ?? 0}',
                    size: 180,
                    backgroundColor: LLColors.pureWhite,
                    errorCorrectionLevel: QrErrorCorrectLevel.M,
                  ),
                ),
                const SizedBox(height: LLSpacing.unit),
                Text(
                  _c(
                    'Demo-only QR preview · not valid for live check-in',
                    'صرف ڈیمو کیو آر پیش نظارہ · لائیو چیک اِن '
                        'کے لیے درست نہیں',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: LLSpacing.cardGap),
          LLButton(
            label: _c('Cancel sample booking', 'نمونہ بکنگ منسوخ کریں'),
            variant: LLButtonVariant.outline,
            onPressed: () => _confirmCampaignCancel(bookingIndex),
          ),
        ] else if (isWaitlisted) ...[
          LLBanner(
            kind: LLBannerKind.info,
            message: _c(
              'You joined the local Demo waitlist. '
                  'No live service was contacted.',
              'آپ ڈیمو کی مقامی ویٹ لسٹ میں شامل ہوئے۔ '
                  'کسی لائیو سروس سے رابطہ نہیں ہوا۔',
            ),
          ),
        ] else ...[
          Text(
            _c('Choose a sample time slot', 'نمونہ وقت منتخب کریں'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: LLSpacing.unit * 2),
          Wrap(
            spacing: LLSpacing.unit * 2,
            runSpacing: LLSpacing.unit * 2,
            children: [
              for (var index = 0; index < slotTimes.length; index++)
                ChoiceChip(
                  label: Text(
                    _campaignSlotLabel(
                      slotTimes[index],
                      fullCampaign,
                      sampleOpenSlots[index],
                    ),
                  ),
                  selected: _selectedCampaignSlot == index,
                  onSelected: (selected) => setState(
                    () => _selectedCampaignSlot = selected ? index : null,
                  ),
                  avatar: Icon(
                    fullCampaign ? Icons.hourglass_full : Icons.schedule,
                    size: LLSpacing.navIcon,
                  ),
                ),
            ],
          ),
          const SizedBox(height: LLSpacing.cardGap),
          LLButton(
            label: _selectedCampaignSlot != null && fullCampaign
                ? _c('Join waitlist', 'ویٹ لسٹ میں شامل ہوں')
                : _c('Book this sample slot', 'یہ نمونہ سلاٹ بک کریں'),
            icon: _selectedCampaignSlot != null && fullCampaign
                ? Icons.hourglass_bottom
                : Icons.event_available_outlined,
            onPressed: _selectedCampaignSlot == null
                ? null
                : () => _saveCampaignBooking(
                    campaign,
                    _selectedCampaignSlot!,
                    fullCampaign ? 'waitlisted' : 'booked',
                  ),
          ),
        ],
        const SizedBox(height: LLSpacing.cardGap),
        LLButton(
          label: _c('Back to campaigns', 'مہمات پر واپس جائیں'),
          variant: LLButtonVariant.outline,
          onPressed: () => _open('D-16'),
        ),
      ],
    );
  }

  String _campaignSlotLabel(String time, bool full, int sampleSpaces) => full
      ? _c('$time · Full', '$time · مکمل')
      : _c(
          '$time · $sampleSpaces sample spaces',
          '$time · $sampleSpaces نمونہ جگہیں',
        );

  void _saveCampaignBooking(
    _DemoCampaign campaign,
    int slotIndex,
    String status,
  ) {
    final store = DemoStoreScope.of(context);
    final bookings = store.listValue('campaignBookings')
      ..removeWhere((item) => item['campaignId'] == campaign.id)
      ..add({
        'id': 'demo-booking-${campaign.id}',
        'campaignId': campaign.id,
        'slotIndex': slotIndex,
        'status': status,
        'sample': true,
        'createdAt': DateTime.now().toUtc().toIso8601String(),
      });
    store.setValue('campaignBookings', bookings);
    setState(() {});
  }

  Future<void> _confirmCampaignCancel(int bookingIndex) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _c('Cancel this sample booking?', 'یہ نمونہ بکنگ منسوخ کریں؟'),
        ),
        content: Text(
          _c(
            'This removes the local Demo booking from this device. '
                'No live place is released.',
            'اس سے اس آلے کی مقامی ڈیمو بکنگ ہٹے گی۔ '
                'کوئی لائیو جگہ خالی نہیں ہوگی۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_c('Keep booking', 'بکنگ برقرار رکھیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_c('Remove Demo booking', 'ڈیمو بکنگ ہٹائیں')),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    final bookings = DemoStoreScope.of(context).listValue('campaignBookings');
    if (bookingIndex >= 0 && bookingIndex < bookings.length) {
      bookings[bookingIndex] = {
        ...bookings[bookingIndex],
        'status': 'cancelled',
      };
      DemoStoreScope.of(context).setValue('campaignBookings', bookings);
      setState(() {});
    }
  }

  Set<String> _verifiedBadgeIds(DemoStore store) {
    final ids = <String>{};
    for (final entry in store.listValue('donorHistory')) {
      if (entry['verified'] != true) continue;
      final awards = entry['earnedBadges'];
      if (awards is List) ids.addAll(awards.whereType<String>());
    }
    return ids;
  }

  Widget _badges() {
    final earned = _verifiedBadgeIds(DemoStoreScope.of(context));
    const badges = [
      (id: 'first_drop', title: 'First Drop', icon: Icons.water_drop_rounded),
      (
        id: 'lifesaver',
        title: 'Lifesaver',
        icon: Icons.volunteer_activism_rounded,
      ),
      (id: 'hero', title: 'Hero', icon: Icons.military_tech_rounded),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c('Illustrated recognition path', 'اعزاز کے راستے کی تصویر'),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LLRadii.card),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: LLMotionPreferences.shouldDisableAnimations(context)
                  ? Duration.zero
                  : LLMotion.hero,
              curve: LLMotion.decelerate,
              builder: (context, progress, _) => CustomPaint(
                size: const Size(double.infinity, 170),
                painter: _BadgePathPainter(
                  progress: progress,
                  unlockedIds: earned,
                  celebratingIds: _newlyUnlockedBadgeIds,
                ),
                child: SizedBox(
                  height: 170,
                  child: Center(
                    child: Text(
                      _c('Recognition · Release 2', 'اعزاز · ریلیز 2'),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: LLColors.pureWhite,
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        LLBanner(
          kind: LLBannerKind.info,
          message: _c(
            'Release 2 recognition is based only on blood-bank '
                'verified award records. Demo creates no awards.',
            'ریلیز 2 کا اعزاز صرف بلڈ بینک کے تصدیق شدہ ریکارڈ پر ہے۔ '
                'ڈیمو کوئی اعزاز نہیں بناتا۔',
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        for (final badge in badges)
          Padding(
            padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
            child: _badgeCard(
              badge.title,
              badge.icon,
              earned.contains(badge.id),
            ),
          ),
        LLGlassCard(
          child: Text(
            _c(
              'Badges are optional appreciation only. They do not describe '
                  'a medical result or rank donors.',
              'بیجز صرف اختیاری قدردانی ہیں۔ یہ طبی نتیجہ یا '
                  'عطیہ دہندگان کی درجہ بندی نہیں۔',
            ),
          ),
        ),
      ],
    );
  }

  Widget _badgeCard(String title, IconData icon, bool unlocked) => LLGlassCard(
    child: Row(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: unlocked
                ? LLColors.lifeRed.withValues(alpha: .12)
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(LLSpacing.cardGap),
            child: Icon(
              icon,
              size: LLSpacing.heroIcon / 2,
              color: unlocked
                  ? LLColors.lifeRed
                  : Theme.of(context).disabledColor,
              semanticLabel: _c(
                unlocked ? 'Unlocked $title' : 'Locked $title',
                unlocked ? '$title کھلا' : '$title مقفل',
              ),
            ),
          ),
        ),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: LLSpacing.unit),
              Text(
                unlocked
                    ? _c(
                        'Recorded from a verified award.',
                        'تصدیق شدہ اعزاز سے درج۔',
                      )
                    : _c(
                        'Locked · award criteria not configured.',
                        'مقفل · اعزاز کے معیار ترتیب نہیں دیے گئے۔',
                      ),
              ),
            ],
          ),
        ),
        Icon(
          unlocked ? Icons.verified_rounded : Icons.lock_outline_rounded,
          color: unlocked ? LLColors.lifeRed : Theme.of(context).disabledColor,
          semanticLabel: unlocked
              ? _c('Verified award', 'تصدیق شدہ اعزاز')
              : _c('Locked', 'مقفل'),
        ),
      ],
    ),
  );

  Widget _availability() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Semantics(
        image: true,
        label: _c(
          'Quiet hours dial illustration; adjust times with controls below.',
          'خاموش اوقات کا ڈائل؛ نیچے کنٹرول سے وقت بدلیں۔',
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LLRadii.card),
          child: CustomPaint(
            size: const Size(double.infinity, 190),
            painter: _AvailabilityDialPainter(
              startMinutes: _quietStartMinutes,
              endMinutes: _quietEndMinutes,
              enabled: _quietHours,
            ),
            child: SizedBox(
              height: 190,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.nightlight_round,
                      size: LLSpacing.heroIcon,
                      color: LLColors.pureWhite,
                    ),
                    const SizedBox(height: LLSpacing.unit * 2),
                    Text(
                      _quietHours
                          ? '${_formatQuietTime(_quietStartMinutes)} – '
                                '${_formatQuietTime(_quietEndMinutes)}'
                          : _c('Quiet hours off', 'خاموش اوقات بند'),
                      textDirection: TextDirection.ltr,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: LLColors.pureWhite,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      LLBanner(
        kind: LLBannerKind.info,
        message: _c(
          'Demo preferences are saved on this device. They do not publish '
              'availability or send alerts.',
          'ڈیمو ترجیحات اس آلے پر محفوظ ہیں۔ دستیابی شائع یا '
              'الرٹس ارسال نہیں ہوتے۔',
        ),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      LLSwitchTile(
        title: _c('Available for requests', 'درخواستوں کے لیے دستیاب'),
        subtitle: _c(
          'Turn on or off whenever you choose.',
          'جب چاہیں دستیابی آن یا آف کریں۔',
        ),
        value: _available,
        onChanged: (value) {
          setState(() => _available = value);
          DemoStoreScope.of(context).setValue('availability', value);
        },
      ),
      LLGlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _c(
                'Available until · optional',
                'دستیابی کی آخری تاریخ · اختیاری',
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: LLSpacing.unit * 2),
            TextField(
              controller: _availableUntilController,
              keyboardType: TextInputType.datetime,
              textDirection: TextDirection.ltr,
              decoration: InputDecoration(
                labelText: _c('Date · YYYY-MM-DD', 'تاریخ · YYYY-MM-DD'),
                hintText: 'YYYY-MM-DD',
                errorText: _availabilityUntilError,
                prefixIcon: const Icon(Icons.event_outlined),
              ),
              onChanged: (value) {
                final parsed = value.trim().isEmpty
                    ? null
                    : _parseAvailabilityDate(value.trim());
                setState(
                  () => _availabilityUntilError =
                      value.trim().isNotEmpty && parsed == null
                      ? _c(
                          'Enter a date in YYYY-MM-DD format.',
                          'تاریخ YYYY-MM-DD کی شکل میں درج کریں۔',
                        )
                      : null,
                );
                DemoStoreScope.of(context).setValue(
                  'availabilityUntil',
                  parsed == null ? '' : value.trim(),
                );
              },
            ),
            const SizedBox(height: LLSpacing.unit),
            Text(
              _c(
                'Leave blank for no end date.',
                'آخری تاریخ نہ ہو تو خالی چھوڑیں۔',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      LLSwitchTile(
        title: _c('Quiet hours', 'خاموش اوقات'),
        subtitle: _c(
          'Default sample schedule · 23:00 to 06:00.',
          'نمونہ طے شدہ اوقات · 23:00 سے 06:00۔',
        ),
        value: _quietHours,
        onChanged: (value) {
          setState(() => _quietHours = value);
          DemoStoreScope.of(context).setValue('quietHours', value);
        },
      ),
      if (_quietHours) ...[
        LLGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _quietTimeControl(
                label: _c('Quiet starts', 'خاموشی شروع'),
                value: _quietStartMinutes,
                onChanged: (value) => _setQuietTime(value, start: true),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              _quietTimeControl(
                label: _c('Quiet ends', 'خاموشی ختم'),
                value: _quietEndMinutes,
                onChanged: (value) => _setQuietTime(value, start: false),
              ),
            ],
          ),
        ),
        LLSwitchTile(
          title: _c('Emergency override', 'ہنگامی اووررائیڈ'),
          subtitle: _c(
            'Only emergency alerts may pass quiet hours if enabled. '
                'Demo sends none.',
            'فعال ہونے پر صرف ہنگامی الرٹ خاموش اوقات میں آ سکتا ہے۔ '
                'ڈیمو کچھ نہیں بھیجتا۔',
          ),
          value: _emergencyOverride,
          onChanged: (value) {
            setState(() => _emergencyOverride = value);
            DemoStoreScope.of(context).setValue('emergencyOverride', value);
          },
        ),
      ],
      LLGlassCard(
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _c('Daily alert cap', 'روزانہ الرٹ حد'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    _c(
                      'Sample default · 3 · lower as you prefer',
                      'نمونہ طے شدہ · 3 · اپنی مرضی سے کم کریں',
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: _c('Lower daily cap', 'روزانہ حد کم کریں'),
              onPressed: _dailyAlertCap == 0
                  ? null
                  : () => _setDailyAlertCap(_dailyAlertCap - 1),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Semantics(
              liveRegion: true,
              label: _c(
                'Daily alert cap $_dailyAlertCap',
                'روزانہ الرٹ حد $_dailyAlertCap',
              ),
              child: Text('$_dailyAlertCap', textDirection: TextDirection.ltr),
            ),
            IconButton(
              tooltip: _c(
                'Raise daily cap to the sample default',
                'روزانہ حد نمونہ طے شدہ تک بڑھائیں',
              ),
              onPressed: _dailyAlertCap >= 3
                  ? null
                  : () => _setDailyAlertCap(_dailyAlertCap + 1),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      LLGlassCard(
        child: SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          value: _doNotContact,
          onChanged: (value) {
            if (value) {
              unawaited(_confirmDoNotContact());
            } else {
              setState(() => _doNotContact = false);
              DemoStoreScope.of(context).setValue('doNotContact', false);
            }
          },
          title: Text(_c('Do not contact', 'رابطہ نہ کریں')),
          subtitle: Text(
            _c(
              'Opt out of request contact while keeping your account.',
              'اکاؤنٹ برقرار رکھتے ہوئے درخواست سے رابطہ بند کریں۔',
            ),
          ),
        ),
      ),
      if (_doNotContact) ...[
        const SizedBox(height: LLSpacing.unit),
        Text(
          _c(
            'Do not contact is on. You can turn it off here at any time.',
            'رابطہ نہ کریں آن ہے۔ آپ اسے یہاں کسی بھی وقت بند کر سکتے ہیں۔',
          ),
        ),
      ],
      const SizedBox(height: LLSpacing.cardGap),
      LLButton(
        label: _c('Save preferences', 'ترجیحات محفوظ کریں'),
        icon: Icons.check_rounded,
        onPressed: _saveAvailabilityPreferences,
      ),
    ],
  );

  Widget _quietTimeControl({
    required String label,
    required int value,
    required ValueChanged<int> onChanged,
  }) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label · ${_formatQuietTime(value)}'),
      Slider(
        value: value.toDouble(),
        min: 0,
        max: 1410,
        divisions: 47,
        label: _formatQuietTime(value),
        onChanged: (next) => onChanged(next.round()),
      ),
    ],
  );

  void _setQuietTime(int value, {required bool start}) {
    final key = start ? 'quietStartMinutes' : 'quietEndMinutes';
    setState(() {
      if (start) {
        _quietStartMinutes = value;
      } else {
        _quietEndMinutes = value;
      }
    });
    DemoStoreScope.of(context).setValue(key, value);
  }

  void _setDailyAlertCap(int value) {
    final capped = value.clamp(0, 3);
    setState(() => _dailyAlertCap = capped);
    DemoStoreScope.of(context).setValue('dailyAlertCap', capped);
  }

  String _formatQuietTime(int minutes) {
    final hour = (minutes ~/ 60).toString().padLeft(2, '0');
    final minute = (minutes % 60).toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  DateTime? _parseAvailabilityDate(String value) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(value)) return null;
    final date = DateTime.tryParse(value);
    if (date == null ||
        date.year != int.parse(value.substring(0, 4)) ||
        date.month != int.parse(value.substring(5, 7)) ||
        date.day != int.parse(value.substring(8, 10))) {
      return null;
    }
    return date;
  }

  void _saveAvailabilityPreferences() {
    final until = _availableUntilController.text.trim();
    if (until.isNotEmpty && _parseAvailabilityDate(until) == null) {
      setState(
        () => _availabilityUntilError = _c(
          'Enter a valid date in YYYY-MM-DD format.',
          'درست تاریخ YYYY-MM-DD کی شکل میں درج کریں۔',
        ),
      );
      return;
    }
    final store = DemoStoreScope.of(context)
      ..setValue('availability', _available)
      ..setValue('quietHours', _quietHours)
      ..setValue('quietStartMinutes', _quietStartMinutes)
      ..setValue('quietEndMinutes', _quietEndMinutes)
      ..setValue('emergencyOverride', _emergencyOverride)
      ..setValue('dailyAlertCap', _dailyAlertCap)
      ..setValue('doNotContact', _doNotContact)
      ..setValue('availabilityUntil', _availableUntilController.text.trim());
    unawaited(store.flush());
  }

  Future<void> _confirmDoNotContact() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_c('Turn on Do not contact?', 'رابطہ نہ کریں آن کریں؟')),
        content: Text(
          _c(
            'You will stop receiving request contact. Your account remains '
                'available for account messages.',
            'آپ کو درخواست کے رابطے نہیں ملیں گے۔ اکاؤنٹ کے پیغامات '
                'جاری رہیں گے۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_c('Keep current settings', 'موجودہ ترتیبات رکھیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_c('Turn on', 'آن کریں')),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    setState(() => _doNotContact = true);
    DemoStoreScope.of(context).setValue('doNotContact', true);
  }

  static const _demoCentres = <_DemoCentre>[
    _DemoCentre(
      name: "St. Mary's Blood Bank",
      distance: '2.0 km',
      accepting: true,
      openUntil: '8:00 PM',
      campaignToday: true,
    ),
    _DemoCentre(
      name: 'Lakeside Blood Center',
      distance: '4.6 km',
      accepting: true,
      openUntil: '6:00 PM',
      campaignToday: false,
    ),
    _DemoCentre(
      name: 'City Donor Center',
      distance: '6.1 km',
      accepting: false,
      openUntil: '',
      campaignToday: false,
      nextOpen: '9:00 AM',
    ),
  ];

  Widget _centres() {
    if (_state == DonorLibraryState.noCentres) {
      return Column(
        children: [
          const SizedBox(height: LLSpacing.screen),
          const Icon(Icons.location_off_outlined, size: LLSpacing.heroIcon),
          Text(
            _c(
              'No centres nearby right now. Try again later.',
              'ابھی قریب کوئی مرکز نہیں۔ بعد میں دوبارہ کوشش کریں۔',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: LLSpacing.cardGap),
          LLButton(
            label: _c('Try again', 'دوبارہ کوشش کریں'),
            variant: LLButtonVariant.outline,
            onPressed: () => setState(() => _state = DonorLibraryState.success),
          ),
        ],
      );
    }

    final filtered = _demoCentres.indexed.where((entry) {
      final centre = entry.$2;
      if (_filterOpenNow && centre.openUntil.isEmpty) return false;
      if (_filterAccepting && !centre.accepting) return false;
      if (_filterCampaignToday && !centre.campaignToday) return false;
      return true;
    }).toList();
    final selectedIsVisible = filtered.any(
      (entry) => entry.$1 == _selectedCentreIndex,
    );
    final activeCentreIndex = selectedIsVisible
        ? _selectedCentreIndex
        : (filtered.isEmpty ? 0 : filtered.first.$1);
    final activeCentre = _demoCentres[activeCentreIndex];
    final locationOff = _state == DonorLibraryState.locationOff;
    final unverified = _state == DonorLibraryState.stockUnverified;
    final closed = _state == DonorLibraryState.centreClosed;
    final mapsDown = _state == DonorLibraryState.mapsDown;
    final stockGroups = ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          image: true,
          label: _c(
            'Illustrative map with three sample centre pins. Map positions '
                'and distances are not live.',
            'تین نمونہ مراکز والا نمائشی نقشہ۔ مقامات اور فاصلے براہ راست '
                'نہیں۔',
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(LLRadii.card),
            child: CustomPaint(
              painter: _CentreMapPainter(
                selectedIndex: activeCentreIndex,
                darkMode: Theme.of(context).brightness == Brightness.dark,
              ),
              child: const SizedBox(height: 210),
            ),
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        if (locationOff)
          LLBanner(
            kind: LLBannerKind.info,
            message: _c(
              'Location is off. Showing sample centres by district; no device '
                  'location is used.',
              'مقام بند ہے۔ ضلع کے مطابق نمونہ مراکز دکھائے گئے ہیں؛ آلے کا '
                  'مقام استعمال نہیں ہوتا۔',
            ),
          ),
        if (mapsDown) ...[
          LLBanner(
            kind: LLBannerKind.error,
            message: _c(
              'Directions are unavailable in this Demo preview. You can still '
                  'view the sample centre details.',
              'اس ڈیمو میں راستے دستیاب نہیں۔ نمونہ مرکز کی تفصیل دیکھی جا '
                  'سکتی ہے۔',
            ),
          ),
          const SizedBox(height: LLSpacing.cardGap),
        ],
        Text(
          _c('Filter sample centres', 'نمونہ مراکز فلٹر کریں'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Wrap(
          spacing: LLSpacing.unit,
          runSpacing: LLSpacing.unit,
          children: [
            _centreFilter(
              _c('Open now', 'ابھی کھلا'),
              _filterOpenNow,
              (value) => setState(() => _filterOpenNow = value),
            ),
            _centreFilter(
              _c('Accepting donors', 'عطیات قبول'),
              _filterAccepting,
              (value) => setState(() => _filterAccepting = value),
            ),
            _centreFilter(
              _c('Campaign today', 'آج مہم'),
              _filterCampaignToday,
              (value) => setState(() => _filterCampaignToday = value),
            ),
          ],
        ),
        if (filtered.isEmpty)
          _empty(
            _c(
              'No sample centres match these filters.',
              'ان فلٹرز سے کوئی نمونہ مرکز نہیں ملا۔',
            ),
          )
        else
          for (final entry in filtered)
            Padding(
              padding: const EdgeInsets.only(bottom: LLSpacing.cardGap),
              child: _centreCard(
                entry.$1,
                entry.$2,
                active: entry.$1 == activeCentreIndex,
                unverified: unverified,
                closedOverride: closed,
              ),
            ),
        LLGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _c('Sample blood-group stock', 'نمونہ بلڈ گروپ اسٹاک'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: LLSpacing.unit),
              Text(
                activeCentre.name,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: LLSpacing.cardGap),
              Wrap(
                spacing: LLSpacing.unit,
                runSpacing: LLSpacing.unit,
                children: [
                  for (var i = 0; i < stockGroups.length; i++)
                    _stockPill(
                      stockGroups[i],
                      i,
                      activeCentreIndex,
                      unverified,
                    ),
                ],
              ),
              const SizedBox(height: LLSpacing.cardGap),
              Text(
                unverified
                    ? _c(
                        'Sample status unverified · older than 24 hours.',
                        'نمونہ حالت کی تصدیق نہیں · 24 گھنٹے سے پرانی۔',
                      )
                    : _c(
                        'Sample status only · sample update age 12 minutes.',
                        'صرف نمونہ حالت · نمونہ اپڈیٹ کی عمر 12 منٹ۔',
                      ),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        Text(
          _c(
            'All names, distances, hours, campaigns, and stock shown here are '
                'illustrative sample data, not live centre information.',
            'تمام نام، فاصلے، اوقات، مہمات اور اسٹاک نمائشی نمونہ ڈیٹا ہیں، '
                'براہ راست مرکز کی معلومات نہیں۔',
          ),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }

  Widget _centreFilter(
    String label,
    bool selected,
    ValueChanged<bool> onSelected,
  ) => FilterChip(
    label: Text(label),
    selected: selected,
    onSelected: onSelected,
  );

  Widget _centreCard(
    int index,
    _DemoCentre centre, {
    required bool active,
    required bool unverified,
    required bool closedOverride,
  }) => Semantics(
    button: true,
    selected: active,
    child: LLGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  centre.name,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(centre.distance, textDirection: TextDirection.ltr),
            ],
          ),
          const SizedBox(height: LLSpacing.unit),
          Text(
            closedOverride || centre.openUntil.isEmpty
                ? _c('Closed · opens ', 'بند · کھلے گا ') +
                      (centre.nextOpen.isEmpty ? '9:00 AM' : centre.nextOpen)
                : _c('Open now until ', 'ابھی کھلا ہے تا ') + centre.openUntil,
            textDirection: TextDirection.ltr,
          ),
          Text(
            centre.accepting
                ? _c('Accepting donors', 'عطیات قبول')
                : _c('Not accepting today', 'آج قبول نہیں'),
          ),
          if (centre.campaignToday)
            Text(_c('Campaign today · sample', 'آج مہم · نمونہ')),
          if (unverified)
            Text(
              _c('Stock unverified', 'اسٹاک کی تصدیق نہیں'),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          const SizedBox(height: LLSpacing.unit),
          Wrap(
            spacing: LLSpacing.unit,
            children: [
              OutlinedButton.icon(
                onPressed: () => _showCentreAction(
                  _c(
                    'Directions are a Demo preview only; no map was opened.',
                    'راستہ صرف ڈیمو پیش نظارہ ہے؛ کوئی نقشہ نہیں کھولا گیا۔',
                  ),
                ),
                icon: const Icon(Icons.directions_outlined),
                label: Text(_c('Directions', 'راستہ')),
              ),
              OutlinedButton.icon(
                onPressed: () => _showCentreAction(
                  _c(
                    'Demo only; no call was placed.',
                    'صرف ڈیمو؛ کوئی کال نہیں کی گئی۔',
                  ),
                ),
                icon: const Icon(Icons.call_outlined),
                label: Text(_c('Call', 'کال')),
              ),
              TextButton(
                onPressed: () => setState(() => _selectedCentreIndex = index),
                child: Text(
                  active
                      ? _c('Selected', 'منتخب')
                      : _c('Show stock', 'اسٹاک دیکھیں'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  Widget _stockPill(
    String group,
    int groupIndex,
    int centreIndex,
    bool unverified,
  ) {
    final statusIndex = (groupIndex * 7 + centreIndex) % 5;
    final status = unverified
        ? _c('Unverified', 'غیر تصدیق شدہ')
        : statusIndex < 3
        ? _c('OK', 'ٹھیک')
        : statusIndex < 4
        ? _c('LOW', 'کم')
        : _c('OUT', 'ختم');
    final icon = unverified
        ? Icons.help_outline
        : statusIndex < 3
        ? Icons.check_circle_outline
        : statusIndex < 4
        ? Icons.remove_circle_outline
        : Icons.cancel_outlined;
    return Semantics(
      label: '${ltrIsolate(group)} · $status',
      child: Chip(
        avatar: Icon(icon, size: 16),
        label: Text('$group  $status', textDirection: TextDirection.ltr),
      ),
    );
  }

  void _showCentreAction(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String get _emptyMessage => switch (widget.screenId) {
    'D-16' => _c(
      'No sample campaigns are available right now.',
      'اس وقت کوئی نمونہ مہم دستیاب نہیں۔',
    ),
    'D-17' => _c(
      'Campaign details are unavailable. Return to the list and try again.',
      'مہم کی تفصیل دستیاب نہیں۔ فہرست پر واپس جائیں اور دوبارہ کوشش کریں۔',
    ),
    'D-18' => _c(
      'No badge information is configured for this demo.',
      'اس ڈیمو کے لیے بیج کی معلومات ترتیب نہیں دی گئیں۔',
    ),
    'D-19' => _c(
      'Availability settings could not be loaded.',
      'دستیابی کی ترتیبات لوڈ نہیں ہو سکیں۔',
    ),
    'D-20' => _c(
      'No sample centre locations are available.',
      'نمونہ مراکز کے مقامات دستیاب نہیں۔',
    ),
    _ => _c('No configured data.', 'کوئی ترتیب شدہ ڈیٹا نہیں۔'),
  };

  Widget _empty(String message) => LLEmptyState(
    title: _c('No configured data', 'کوئی ترتیب شدہ ڈیٹا نہیں'),
    message: message,
  );

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );

  void _open(String id) => context.go(LLRoutePaths.donorJourney(id));
}

class _DemoCentre {
  const _DemoCentre({
    required this.name,
    required this.distance,
    required this.accepting,
    required this.openUntil,
    required this.campaignToday,
    this.nextOpen = '',
  });

  final String name;
  final String distance;
  final bool accepting;
  final String openUntil;
  final bool campaignToday;
  final String nextOpen;
}

class _CentreMapPainter extends CustomPainter {
  const _CentreMapPainter({
    required this.selectedIndex,
    required this.darkMode,
  });

  final int selectedIndex;
  final bool darkMode;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..color = darkMode ? const Color(0xFF26352F) : const Color(0xFFE9F0E8),
    );
    final parkPaint = Paint()
      ..color = darkMode ? const Color(0xFF354D3E) : const Color(0xFFD0E4CF);
    canvas
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .04,
            size.height * .08,
            size.width * .28,
            size.height * .28,
          ),
          const Radius.circular(24),
        ),
        parkPaint,
      )
      ..drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .68,
            size.height * .58,
            size.width * .26,
            size.height * .28,
          ),
          const Radius.circular(28),
        ),
        parkPaint,
      );
    final roadPaint = Paint()
      ..color = darkMode ? const Color(0xFF68756D) : const Color(0xFFFAFCF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 17
      ..strokeCap = StrokeCap.round;
    final road = Path()
      ..moveTo(size.width * -.05, size.height * .72)
      ..cubicTo(
        size.width * .25,
        size.height * .32,
        size.width * .57,
        size.height * .92,
        size.width * 1.05,
        size.height * .2,
      );
    canvas.drawPath(road, roadPaint);
    final minorRoad = Paint()
      ..color = darkMode ? const Color(0xFF68756D) : const Color(0xFFFAFCF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    canvas.drawLine(
      Offset(size.width * .14, size.height * .05),
      Offset(size.width * .83, size.height * .95),
      minorRoad,
    );
    final routePaint = Paint()
      ..color = LLColors.lifeRed.withValues(alpha: .58)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final route = Path()
      ..moveTo(size.width * .44, size.height * .38)
      ..cubicTo(
        size.width * .35,
        size.height * .31,
        size.width * .28,
        size.height * .28,
        size.width * .22,
        size.height * .25,
      )
      ..cubicTo(
        size.width * .49,
        size.height * .52,
        size.width * .61,
        size.height * .61,
        size.width * .67,
        size.height * .71,
      );
    canvas.drawPath(route, routePaint);
    const points = [Offset(.44, .38), Offset(.22, .25), Offset(.67, .71)];
    for (var i = 0; i < points.length; i++) {
      final point = Offset(
        points[i].dx * size.width,
        points[i].dy * size.height,
      );
      final selected = i == selectedIndex;
      canvas
        ..drawCircle(
          point,
          selected ? 17 : 13,
          Paint()..color = LLColors.deepCrimson,
        )
        ..drawCircle(
          point,
          selected ? 7 : 5,
          Paint()..color = LLColors.pureWhite,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _CentreMapPainter oldDelegate) =>
      selectedIndex != oldDelegate.selectedIndex ||
      darkMode != oldDelegate.darkMode;
}

class _AvailabilityDialPainter extends CustomPainter {
  const _AvailabilityDialPainter({
    required this.startMinutes,
    required this.endMinutes,
    required this.enabled,
  });

  final int startMinutes;
  final int endMinutes;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.lifeRed],
        ).createShader(bounds),
    );
    final center = size.center(Offset.zero);
    final radius = math.min(size.width * .25, size.height * .39);
    final rect = Rect.fromCircle(center: center, radius: radius);
    final track = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .24)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (!enabled) return;
    final startAngle = -math.pi / 2 + startMinutes / 1440 * math.pi * 2;
    final quietLength = (endMinutes - startMinutes + 1440) % 1440;
    final sweep = quietLength == 0
        ? math.pi * 2
        : quietLength / 1440 * math.pi * 2;
    canvas.drawArc(
      rect,
      startAngle,
      sweep,
      false,
      Paint()
        ..color = LLColors.redTint50
        ..style = PaintingStyle.stroke
        ..strokeWidth = 12
        ..strokeCap = StrokeCap.round,
    );
    for (final minute in [startMinutes, endMinutes]) {
      final angle = -math.pi / 2 + minute / 1440 * math.pi * 2;
      canvas.drawCircle(
        center.translate(math.cos(angle) * radius, math.sin(angle) * radius),
        8,
        Paint()..color = LLColors.pureWhite,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _AvailabilityDialPainter oldDelegate) =>
      startMinutes != oldDelegate.startMinutes ||
      endMinutes != oldDelegate.endMinutes ||
      enabled != oldDelegate.enabled;
}

class _BadgePathPainter extends CustomPainter {
  const _BadgePathPainter({
    required this.progress,
    required this.unlockedIds,
    required this.celebratingIds,
  });

  final double progress;
  final Set<String> unlockedIds;
  final Set<String> celebratingIds;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.lifeRed],
        ).createShader(bounds),
    );
    final points = [
      Offset(size.width * .2, size.height * .7),
      Offset(size.width * .5, size.height * .35),
      Offset(size.width * .8, size.height * .7),
    ];
    final path = Path()
      ..moveTo(points.first.dx, points.first.dy)
      ..cubicTo(
        size.width * .28,
        size.height * .25,
        size.width * .4,
        size.height * .25,
        points[1].dx,
        points[1].dy,
      )
      ..cubicTo(
        size.width * .6,
        size.height * .25,
        size.width * .72,
        size.height * .3,
        points.last.dx,
        points.last.dy,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: .38)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    const badgeIds = ['first_drop', 'lifesaver', 'hero'];
    for (var index = 0; index < points.length; index++) {
      final badgeId = badgeIds[index];
      final isUnlocked = unlockedIds.contains(badgeId);
      final point = points[index];
      final radius = 16 + 9 * progress;
      canvas
        ..drawCircle(
          point,
          radius + 8,
          Paint()..color = LLColors.pureWhite.withValues(alpha: .12),
        )
        ..drawCircle(
          point,
          radius,
          Paint()
            ..color = isUnlocked ? LLColors.redTint50 : LLColors.deepCrimson
            ..style = PaintingStyle.fill,
        )
        ..drawCircle(
          point,
          radius,
          Paint()
            ..color = LLColors.pureWhite.withValues(alpha: .8)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2,
        );
      if (celebratingIds.contains(badgeId) && progress < .75) {
        final sparkle = Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .9 * (1 - progress));
        for (var ray = 0; ray < 4; ray++) {
          final angle = math.pi / 2 * ray;
          final tip = point.translate(
            math.cos(angle) * (radius + 7 + progress * 12),
            math.sin(angle) * (radius + 7 + progress * 12),
          );
          canvas.drawCircle(tip, 2.2, sparkle);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BadgePathPainter oldDelegate) =>
      progress != oldDelegate.progress ||
      unlockedIds != oldDelegate.unlockedIds ||
      celebratingIds != oldDelegate.celebratingIds;
}

class _CampaignDetailPainter extends CustomPainter {
  const _CampaignDetailPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.lifeRed],
        ).createShader(bounds),
    );
    final ground = Path()
      ..moveTo(0, size.height * .77)
      ..quadraticBezierTo(
        size.width * .45,
        size.height * .61,
        size.width,
        size.height * .78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      ground,
      Paint()..color = LLColors.deepShadow.withValues(alpha: .35),
    );
    final pavilion = Path()
      ..moveTo(size.width * .24, size.height * .42)
      ..lineTo(size.width * .5, size.height * .2)
      ..lineTo(size.width * .76, size.height * .42)
      ..close();
    canvas
      ..drawPath(
        pavilion,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .24),
      )
      ..drawPath(
        pavilion,
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .74)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    final hall = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * .29,
        size.height * .41,
        size.width * .42,
        size.height * .39,
      ),
      const Radius.circular(LLRadii.input),
    );
    canvas.drawRRect(
      hall,
      Paint()..color = LLColors.pureWhite.withValues(alpha: .13),
    );
    final bunting = Paint()..style = PaintingStyle.fill;
    for (var index = 0; index < 7; index++) {
      final x = size.width * (.28 + index * .074);
      final flag = Path()
        ..moveTo(x, size.height * .3)
        ..lineTo(x + size.width * .06, size.height * .33)
        ..lineTo(x, size.height * .39)
        ..close();
      bunting.color = index.isEven ? LLColors.pureWhite : LLColors.redTint50;
      canvas.drawPath(flag, bunting);
    }
    final dropCenter = Offset(size.width * .51, size.height * .59);
    final drop = Path()
      ..moveTo(dropCenter.dx, dropCenter.dy - 25)
      ..cubicTo(
        dropCenter.dx - 9,
        dropCenter.dy - 10,
        dropCenter.dx - 18,
        dropCenter.dy + 2,
        dropCenter.dx - 18,
        dropCenter.dy + 10,
      )
      ..arcToPoint(
        Offset(dropCenter.dx + 18, dropCenter.dy + 10),
        radius: const Radius.circular(18),
      )
      ..cubicTo(
        dropCenter.dx + 18,
        dropCenter.dy + 2,
        dropCenter.dx + 9,
        dropCenter.dy - 10,
        dropCenter.dx,
        dropCenter.dy - 25,
      )
      ..close();
    canvas.drawPath(drop, Paint()..color = LLColors.redTint50);
    for (var index = 0; index < 3; index++) {
      final x = size.width * (.34 + index * .16);
      canvas.drawCircle(
        Offset(x, size.height * .81),
        11,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .75),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CampaignDetailPainter oldDelegate) => false;
}

class _CampaignHeroPainter extends CustomPainter {
  const _CampaignHeroPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.lifeRed],
        ).createShader(bounds),
    );
    final glow = Paint()..color = LLColors.redTint50.withValues(alpha: .14);
    canvas
      ..drawCircle(
        Offset(size.width * .82, size.height * .15),
        size.height * (.28 + .03 * progress),
        glow,
      )
      ..drawCircle(
        Offset(size.width * .55, size.height * .72),
        size.height * .42,
        Paint()..color = LLColors.deepShadow.withValues(alpha: .2),
      );
    final line = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .22)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final canopy = Path()
      ..moveTo(size.width * .58, size.height * .46)
      ..lineTo(size.width * .78, size.height * .28)
      ..lineTo(size.width * .98, size.height * .46)
      ..lineTo(size.width * .94, size.height * .48)
      ..lineTo(size.width * .94, size.height * .86)
      ..lineTo(size.width * .62, size.height * .86)
      ..lineTo(size.width * .62, size.height * .48)
      ..close();
    canvas
      ..drawPath(
        canopy,
        Paint()..color = LLColors.pureWhite.withValues(alpha: .1),
      )
      ..drawPath(canopy, line);
    for (var index = 0; index < 5; index++) {
      final x = size.width * (.65 + index * .067);
      final color = index.isEven ? LLColors.pureWhite : LLColors.redTint50;
      final flag = Path()
        ..moveTo(x, size.height * .3)
        ..lineTo(x + size.width * .05, size.height * .33)
        ..lineTo(x, size.height * .39)
        ..close();
      canvas.drawPath(flag, Paint()..color = color.withValues(alpha: .8));
    }
    final dropPath = Path()
      ..moveTo(size.width * .78, size.height * .54)
      ..cubicTo(
        size.width * .75,
        size.height * .59,
        size.width * .72,
        size.height * .63,
        size.width * .72,
        size.height * .67,
      )
      ..arcToPoint(
        Offset(size.width * .84, size.height * .67),
        radius: Radius.circular(size.height * .08),
      )
      ..cubicTo(
        size.width * .84,
        size.height * .63,
        size.width * .81,
        size.height * .59,
        size.width * .78,
        size.height * .54,
      )
      ..close();
    canvas.drawPath(
      dropPath,
      Paint()..color = LLColors.redTint50.withValues(alpha: .82),
    );
  }

  @override
  bool shouldRepaint(covariant _CampaignHeroPainter oldDelegate) =>
      progress != oldDelegate.progress;
}

class _DemoCampaign {
  const _DemoCampaign({
    required this.id,
    required this.name,
    required this.day,
    required this.date,
    required this.distance,
    required this.time,
    required this.slots,
    required this.groups,
    required this.thisWeek,
    required this.groupMatch,
  });

  final String id;
  final String name;
  final String day;
  final String date;
  final String distance;
  final String time;
  final String slots;
  final String groups;
  final bool thisWeek;
  final bool groupMatch;
}
