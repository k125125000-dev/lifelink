import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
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

enum DonorLibraryState { loading, empty, error, offline, success }

class _DonorLibraryScreenState extends State<DonorLibraryScreen> {
  late DonorLibraryState _state = widget.state ?? DonorLibraryState.success;
  bool _available = false;
  bool _quietHours = true;
  bool _bookingPreview = false;
  bool _preferencesHydrated = false;
  int _selectedCampaignIndex = 0;
  final Set<String> _campaignFilters = <String>{};
  String? _historyYear;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (!_preferencesHydrated && store.isLoaded) {
      _available = store.boolValue('availability');
      _quietHours = store.boolValue('quietHours', fallback: true);
      _preferencesHydrated = true;
    }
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
                  Text('$groupLabel · $recordLabel'),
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
                          'groups ${campaign.groups}',
                      '${campaign.slots} نمونہ سلاٹ · '
                          'گروپ ${campaign.groups}',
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

  Widget _campaignDetail() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Sample campaign', 'نمونہ مہم'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      LLCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _row(
              _c('Organizer', 'منتظم'),
              _c('Not configured', 'ترتیب نہیں دیا گیا'),
            ),
            _row(
              _c('Date and time', 'تاریخ اور وقت'),
              _c('Not configured', 'ترتیب نہیں دیا گیا'),
            ),
            _row(
              _c('Venue', 'مقام'),
              _c('Not configured', 'ترتیب نہیں دیا گیا'),
            ),
            const SizedBox(height: 8),
            Text(
              _c(
                'This preview does not reserve a place or confirm '
                    'eligibility. The partner centre completes screening.',
                'یہ پیش نظارہ جگہ محفوظ یا اہلیت کی تصدیق نہیں کرتا۔ '
                    'شراکت دار مرکز اسکریننگ کرے گا۔',
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      LLButton(
        label: _bookingPreview
            ? _c('Preview booking selected', 'بکنگ کا پیش نظارہ منتخب')
            : _c('Preview booking · Demo only', 'بکنگ کا پیش نظارہ · صرف ڈیمو'),
        icon: Icons.event_available_outlined,
        onPressed: () => setState(() => _bookingPreview = !_bookingPreview),
      ),
      if (_bookingPreview) ...[
        const SizedBox(height: 8),
        LLBanner(
          kind: LLBannerKind.info,
          message: _c(
            'No booking was sent. A published campaign and connected '
                'service are required.',
            'بکنگ نہیں بھیجی گئی۔ شائع شدہ مہم اور منسلک سروس درکار ہے۔',
          ),
        ),
      ],
    ],
  );

  Widget _badges() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Recognition', 'اعزاز'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 12),
      _empty(
        _c(
          'No badges are configured or earned in this demo.',
          'اس ڈیمو میں کوئی بیج ترتیب یا حاصل نہیں کیا گیا۔',
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _c(
          'Badges are appreciation only and do not indicate medical '
              'eligibility.',
          'بیجز صرف قدردانی کے لیے ہیں اور طبی اہلیت ظاہر نہیں کرتے۔',
        ),
      ),
    ],
  );

  Widget _availability() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Your preferences', 'آپ کی ترجیحات'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        _c(
          'These local demo controls do not publish availability or change '
              'matching.',
          'یہ مقامی ڈیمو کنٹرول دستیابی شائع یا میچنگ تبدیل نہیں کرتے۔',
        ),
      ),
      const SizedBox(height: 12),
      LLSwitchTile(
        title: _c('Available for requests', 'درخواستوں کے لیے دستیاب'),
        subtitle: _c(
          'Demo setting only; no alerts are sent.',
          'صرف ڈیمو ترتیب؛ کوئی الرٹ نہیں بھیجا جاتا۔',
        ),
        value: _available,
        onChanged: (value) {
          setState(() => _available = value);
          DemoStoreScope.of(context).setValue('availability', value);
        },
      ),
      const SizedBox(height: 8),
      LLSwitchTile(
        title: _c('Quiet hours', 'خاموش اوقات'),
        subtitle: _c(
          'Quiet-hour schedule is not configured.',
          'خاموش اوقات کا شیڈول ترتیب نہیں دیا گیا۔',
        ),
        value: _quietHours,
        onChanged: (value) {
          setState(() => _quietHours = value);
          DemoStoreScope.of(context).setValue('quietHours', value);
        },
      ),
      const SizedBox(height: 12),
      LLBanner(
        kind: LLBannerKind.info,
        message: _c(
          'You can change these demo switches at any time. No personal '
              'schedule is stored.',
          'آپ یہ ڈیمو سوئچ کسی بھی وقت بدل سکتے ہیں۔ کوئی ذاتی شیڈول محفوظ '
              'نہیں ہوتا۔',
        ),
      ),
    ],
  );

  Widget _centres() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        _c('Nearby centres', 'قریبی مراکز'),
        style: Theme.of(context).textTheme.headlineSmall,
      ),
      const SizedBox(height: 8),
      Text(
        _c(
          'Centre directory and location access are not configured in this '
              'demo.',
          'اس ڈیمو میں مرکز ڈائریکٹری اور مقام تک رسائی ترتیب نہیں دی گئی۔',
        ),
      ),
      const SizedBox(height: 12),
      _empty(
        _c(
          'No verified centre locations to show.',
          'دکھانے کے لیے کوئی تصدیق شدہ مرکز مقام نہیں۔',
        ),
      ),
    ],
  );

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
