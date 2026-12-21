import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';

/// FR-DON-001..008: donor registration steps.
/// Medical questions stay configured; no eligibility decision is fabricated
/// when the Demo configuration is empty.
class DonorRegistrationScreen extends StatefulWidget {
  const DonorRegistrationScreen({
    super.key,
    required this.screenId,
    this.state = 'success',
  });

  final String screenId;
  final String state;

  @override
  State<DonorRegistrationScreen> createState() =>
      _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState extends State<DonorRegistrationScreen> {
  final _name = TextEditingController();
  final _birthMonth = TextEditingController();
  final _gender = TextEditingController();
  final _weight = TextEditingController();
  final _cityArea = TextEditingController();
  String? _error;
  String? _bloodGroup;
  bool _areaConsent = false;
  bool _liveConsent = false;
  bool _available = false;
  bool _didRestoreDemoData = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didRestoreDemoData) return;
    _didRestoreDemoData = true;
    final store = DemoStoreScope.of(context);
    final profile = store.mapValue('profile');
    _name.text = profile['name'] as String? ?? '';
    final month = profile['birthMonth'] as String? ?? '';
    final year = profile['birthYear'] as String? ?? '';
    _birthMonth.text = month.isEmpty || year.isEmpty ? '' : '$month/$year';
    _gender.text = profile['gender'] as String? ?? '';
    _weight.text = profile['weightKg'] as String? ?? '';
    _cityArea.text = profile['cityArea'] as String? ?? '';
    _bloodGroup = profile['bloodGroup'] as String?;
    _areaConsent = store.boolValue('approximateLocation');
    _liveConsent = store.boolValue('liveLocationConsent');
    _available = store.boolValue('availability');
  }

  @override
  void dispose() {
    _name.dispose();
    _birthMonth.dispose();
    _gender.dispose();
    _weight.dispose();
    _cityArea.dispose();
    super.dispose();
  }

  bool get _isUrdu => Localizations.localeOf(context).languageCode == 'ur';
  String _copy(String en, String ur) => _isUrdu ? ur : en;

  String get _title => switch (widget.screenId) {
    'D-01' => _copy('Donor basics', 'عطیہ دہندہ کی بنیادی معلومات'),
    'D-02' => _copy('Blood group', 'بلڈ گروپ'),
    'D-03' => _copy('Health questionnaire', 'صحت سے متعلق سوالنامہ'),
    'D-04' => _copy('Location consent', 'مقام کی اجازت'),
    'D-05' => _copy('Registration complete', 'رجسٹریشن مکمل'),
    'D-06' => _copy('Donor home', 'عطیہ دہندہ ہوم'),
    _ => _copy('Donor setup', 'عطیہ دہندہ ترتیب'),
  };

  @override
  Widget build(BuildContext context) {
    if (widget.state != 'success') return _stateScreen();
    return Scaffold(
      appBar: LLAppBar(
        title: _title,
        leading: IconButton(
          tooltip: _copy('Back', 'واپس'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('G-10')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: switch (widget.screenId) {
          'D-01' => _basics(),
          'D-02' => _bloodGroupScreen(),
          'D-03' => _questionnaire(),
          'D-04' => _locationConsent(),
          'D-05' => _complete(),
          'D-06' => _home(),
          _ => _stateScreen(),
        },
      ),
    );
  }

  Widget _stateScreen() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.screen),
          child: switch (widget.state) {
            'loading' => const LLSkeleton(height: 240, radius: LLRadii.card),
            'empty' => LLEmptyState(
              title: _copy('No setup information', 'ترتیب کی معلومات نہیں'),
              message: _copy(
                'Continue when the Demo setup '
                    'is available.',
                'ڈیمو ترتیب دستیاب ہونے پر جاری '
                    'رکھیں۔',
              ),
              action: _nextButton('D-01'),
            ),
            'offline' => _stateMessage(
              Icons.wifi_off,
              _copy('You are offline', 'آپ آف لائن ہیں'),
              _copy(
                'Saved setup details remain on '
                    'this device.',
                'محفوظ ترتیب کی تفصیل اس آلے پر '
                    'موجود ہے۔',
              ),
            ),
            'error' => _stateMessage(
              Icons.error_outline,
              _copy('Setup could not load', 'ترتیب لوڈ نہیں ہو سکی'),
              _copy(
                'Try again or return to the '
                    'previous step.',
                'دوبارہ کوشش کریں یا پچھلے '
                    'مرحلے پر جائیں۔',
              ),
            ),
            _ => _stateMessage(
              Icons.info_outline,
              _copy('Ready', 'تیار'),
              _copy(
                'Continue with Demo setup.',
                'ڈیمو ترتیب کے ساتھ جاری رکھیں۔',
              ),
            ),
          },
        ),
      ),
    ),
  );

  Widget _stateMessage(IconData icon, String title, String message) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: LLColors.lifeRed, size: 44),
      const SizedBox(height: 12),
      Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      _nextButton(widget.screenId),
    ],
  );

  Widget _basics() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      _demoNotice(),
      const SizedBox(height: 12),
      const LinearProgressIndicator(
        value: 0.2,
        color: LLColors.lifeRed,
        backgroundColor: LLColors.pearlMist,
      ),
      const SizedBox(height: 8),
      Text(_copy('Step 1 of 5', 'مرحلہ 1 از 5')),
      const SizedBox(height: 16),
      _hero(
        Icons.person_outline,
        _copy('Start with the basics', 'بنیادی معلومات سے آغاز کریں'),
      ),
      const SizedBox(height: 16),
      TextField(
        controller: _name,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(labelText: _copy('Full name', 'پورا نام')),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _birthMonth,
        keyboardType: TextInputType.datetime,
        decoration: InputDecoration(
          labelText: _copy(
            'Birth month and year · MM/YYYY',
            'پیدائش کا مہینہ اور سال · '
                'MM/YYYY',
          ),
          helperText: _copy(
            'Only month and year are '
                'requested.',
            'صرف مہینہ اور سال درکار ہیں۔',
          ),
        ),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _gender,
        decoration: InputDecoration(labelText: _copy('Gender', 'جنس')),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _weight,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: _copy('Weight · kg', 'وزن · کلوگرام'),
        ),
      ),
      const SizedBox(height: 10),
      TextField(
        controller: _cityArea,
        decoration: InputDecoration(
          labelText: _copy('City and area', 'شہر اور علاقہ'),
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 8),
        LLBanner(message: _error!, kind: LLBannerKind.error),
      ],
      const SizedBox(height: 16),
      LLButton(
        label: _copy('Continue', 'جاری رکھیں'),
        onPressed: _submitBasics,
      ),
    ],
  );

  void _submitBasics() {
    final parts = _birthMonth.text.trim().split('/');
    if (_name.text.trim().isEmpty ||
        _gender.text.trim().isEmpty ||
        _weight.text.trim().isEmpty ||
        _cityArea.text.trim().isEmpty ||
        parts.length != 2) {
      setState(
        () => _error = _copy(
          'Complete each required field '
              'and enter birth month as '
              'MM/YYYY.',
          'تمام لازمی خانے پُر کریں اور '
              'پیدائش کا مہینہ MM/YYYY میں '
              'درج کریں۔',
        ),
      );
      return;
    }
    final month = int.tryParse(parts[0]);
    final year = int.tryParse(parts[1]);
    final now = DateTime.now();
    if (month == null ||
        month < 1 ||
        month > 12 ||
        year == null ||
        year > now.year) {
      setState(
        () => _error = _copy(
          'Enter a valid birth month and '
              'year.',
          'پیدائش کا درست مہینہ اور سال '
              'درج کریں۔',
        ),
      );
      return;
    }
    final age = now.year - year - (now.month < month ? 1 : 0);
    if (age < 18 || age > 60) {
      setState(
        () => _error = age < 18
            ? _copy(
                'You must be at least 18 to '
                    'register as a donor.',
                'عطیہ دہندہ کے طور پر رجسٹر '
                    'ہونے کے لیے عمر کم از کم 18 '
                    'سال ہونی چاہیے۔',
              )
            : _copy(
                'Donor registration is '
                    'available up to age 60.',
                'عطیہ دہندہ رجسٹریشن 60 سال کی '
                    'عمر تک دستیاب ہے۔',
              ),
      );
      return;
    }
    final profile = DemoStoreScope.of(context).mapValue('profile')
      ..addAll({
        'name': _name.text.trim(),
        'birthMonth': month.toString().padLeft(2, '0'),
        'birthYear': year.toString(),
        'gender': _gender.text.trim(),
        'weightKg': _weight.text.trim(),
        'cityArea': _cityArea.text.trim(),
        'donorRole': true,
      });
    DemoStoreScope.of(context).setMapValue('profile', profile);
    context.go(LLRoutePaths.donorJourney('D-02'));
  }

  Widget _bloodGroupScreen() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      _demoNotice(),
      const SizedBox(height: 14),
      _hero(
        Icons.bloodtype_outlined,
        _bloodGroup ??
            _copy('Choose your blood group', 'اپنا بلڈ گروپ منتخب کریں'),
      ),
      const SizedBox(height: 14),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final group in const [
            'A+',
            'A-',
            'B+',
            'B-',
            'AB+',
            'AB-',
            'O+',
            'O-',
          ])
            ChoiceChip(
              label: Text(group, textDirection: TextDirection.ltr),
              selected: _bloodGroup == group,
              onSelected: (_) {
                setState(() => _bloodGroup = group);
                final profile = DemoStoreScope.of(context).mapValue('profile')
                  ..['bloodGroup'] = group;
                DemoStoreScope.of(context).setMapValue('profile', profile);
              },
            ),
        ],
      ),
      const SizedBox(height: 12),
      Text(
        _copy(
          'Self-declared · confirmation '
              'by a blood bank is required.',
          'خود بیان کردہ · بلڈ بینک سے '
              'تصدیق ضروری ہے۔',
        ),
      ),
      TextButton(
        onPressed: _showUnsureHelp,
        child: Text(_copy('I am not sure', 'مجھے معلوم نہیں')),
      ),
      LLButton(
        label: _copy('Continue', 'جاری رکھیں'),
        onPressed: _bloodGroup == null
            ? null
            : () => context.go(LLRoutePaths.donorJourney('D-03')),
      ),
    ],
  );

  Future<void> _showUnsureHelp() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_copy('Blood group help', 'بلڈ گروپ کی مدد')),
      content: Text(
        _copy(
          'A blood bank can confirm your '
              'blood group at your first '
              'donation. Continue after it is '
              'confirmed.',
          'پہلے عطیے کے وقت بلڈ بینک آپ '
              'کے بلڈ گروپ کی تصدیق کر سکتا '
              'ہے۔ تصدیق کے بعد جاری رکھیں۔',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_copy('Close', 'بند کریں')),
        ),
      ],
    ),
  );

  Widget _questionnaire() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      _demoNotice(),
      const SizedBox(height: 14),
      _hero(
        Icons.fact_check_outlined,
        _copy('Health questionnaire', 'صحت سے متعلق سوالنامہ'),
      ),
      const SizedBox(height: 14),
      LLBanner(
        message: _copy(
          'Sample configuration · medical '
              'review pending. No eligibility '
              'decision is made in Demo.',
          'نمونہ ترتیب · طبی جائزہ باقی '
              'ہے۔ ڈیمو میں اہلیت کا فیصلہ '
              'نہیں کیا جاتا۔',
        ),
        kind: LLBannerKind.info,
      ),
      const SizedBox(height: 12),
      Text(
        _copy(
          'Health questions are provided '
              'by approved configuration. '
              'None are configured for this '
              'Demo.',
          'صحت سے متعلق سوالات منظور شدہ '
              'ترتیب سے آتے ہیں۔ اس ڈیمو کے '
              'لیے کوئی سوال ترتیب نہیں دیا '
              'گیا۔',
        ),
      ),
      const SizedBox(height: 12),
      Text(
        _copy(
          'LifeLink does not determine '
              'medical fitness. Final '
              'screening takes place at the '
              'centre.',
          'LifeLink طبی اہلیت کا فیصلہ '
              'نہیں کرتا۔ حتمی اسکریننگ مرکز '
              'پر ہوتی ہے۔',
        ),
      ),
      const SizedBox(height: 16),
      _nextButton('D-04'),
    ],
  );

  Widget _locationConsent() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      _demoNotice(),
      const SizedBox(height: 12),
      _hero(
        Icons.map_outlined,
        _copy(
          'You can change this any time',
          'آپ اسے کسی بھی وقت تبدیل کر '
              'سکتے ہیں',
        ),
      ),
      const SizedBox(height: 12),
      LLConsentTile(
        title: _copy(
          'Approximate area for matching',
          'تلاش کے لیے اندازاً علاقہ',
        ),
        description: _copy(
          'Uses a coarse area or district '
              'when enabled.',
          'فعال ہونے پر عمومی علاقہ یا '
              'ضلع استعمال ہوتا ہے۔',
        ),
        value: _areaConsent,
        onChanged: (value) {
          final enabled = value ?? false;
          setState(() => _areaConsent = enabled);
          DemoStoreScope.of(context).setValue('approximateLocation', enabled);
        },
      ),
      LLConsentTile(
        title: _copy(
          'Live location during an '
              'accepted request',
          'قبول شدہ درخواست کے دوران '
              'لائیو مقام',
        ),
        description: _copy(
          'Separate, default-off '
              'permission for an active '
              'accepted request.',
          'فعال قبول شدہ درخواست کے لیے '
              'الگ، پہلے سے بند اجازت۔',
        ),
        value: _liveConsent,
        onChanged: (value) {
          final enabled = value ?? false;
          setState(() => _liveConsent = enabled);
          DemoStoreScope.of(context).setValue('liveLocationConsent', enabled);
        },
      ),
      const SizedBox(height: 12),
      Text(
        _copy(
          'Location permissions are not '
              'connected in this Demo build.',
          'اس ڈیمو میں مقام کی اجازت '
              'منسلک نہیں۔',
        ),
      ),
      const SizedBox(height: 16),
      _nextButton('D-05'),
    ],
  );

  Widget _complete() => Center(
    child: Padding(
      padding: const EdgeInsets.all(LLSpacing.screen),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _hero(
            Icons.check_circle_outline,
            _copy('Registration complete · Demo', 'رجسٹریشن مکمل · ڈیمو'),
          ),
          const SizedBox(height: 14),
          LLGlassCard(
            child: Text(
              _copy(
                'First Drop badge preview · '
                    'release 2',
                'First Drop بیج کا پیش نظارہ · '
                    'ریلیز 2',
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _copy(
              'You can manage availability '
                  'and review eligibility from '
                  'your donor home.',
              'آپ عطیہ دہندہ ہوم سے دستیابی '
                  'اور اہلیت دیکھ سکتے ہیں۔',
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          _nextButton('D-06'),
        ],
      ),
    ),
  );

  Widget _home() {
    final store = DemoStoreScope.of(context);
    final activeRequests = store.listValue('requests').where((request) {
      return !const {
        'fulfilled',
        'cancelled',
        'rejected',
        'expired',
      }.contains(request['state']);
    }).toList();
    final requestAlert = activeRequests.isEmpty ? null : activeRequests.last;
    final inboxAlert = store.listValue('inbox').where((item) {
      return item['id'] == 'sample-alert-01';
    });
    final sampleInbox = inboxAlert.isEmpty ? null : inboxAlert.first;
    final alertTitle = requestAlert != null
        ? _copy(
            'Requester-submitted sample request',
            'درخواست گزار کی نمونہ درخواست',
          )
        : sampleInbox?['title'] as String? ??
              _copy('Sample donor alert', 'نمونہ عطیہ دہندہ الرٹ');
    final alertMessage = requestAlert != null
        ? '${_copy('Sample request', 'نمونہ درخواست')} · '
              '${requestAlert['bloodGroup'] ?? ''} · '
              '${requestAlert['units'] ?? ''} · '
              '${requestAlert['hospital'] ?? ''}'
        : sampleInbox?['message'] as String? ??
              _copy(
                'Sample request details unavailable.',
                'نمونہ درخواست کی تفصیل دستیاب نہیں۔',
              );
    final activeRequestId = requestAlert?['id'] as String? ?? 'sample-alert-01';
    return ListView(
      padding: const EdgeInsets.all(LLSpacing.screen),
      children: [
        _demoNotice(),
        const SizedBox(height: 12),
        _hero(
          Icons.bloodtype_outlined,
          _copy('Your donor home', 'آپ کا عطیہ دہندہ ہوم'),
        ),
        const SizedBox(height: 12),
        LLSwitchTile(
          title: _copy('Available for requests', 'درخواستوں کے لیے دستیاب'),
          subtitle: _copy(
            'You can turn availability off '
                'at any time.',
            'آپ کسی بھی وقت دستیابی بند کر '
                'سکتے ہیں۔',
          ),
          value: _available,
          onChanged: (value) {
            setState(() => _available = value);
            DemoStoreScope.of(context).setValue('availability', value);
          },
        ),
        const SizedBox(height: 12),
        LLCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(alertTitle, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 6),
              Text(alertMessage),
              const SizedBox(height: 10),
              LLButton(
                label: _copy('Review sample alert', 'نمونہ الرٹ دیکھیں'),
                onPressed: () {
                  store.setValue('activeDonorRequestId', activeRequestId);
                  context.go(LLRoutePaths.donorJourney('D-07'));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        LLCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _copy('Sample donor campaign', 'نمونہ عطیہ دہندہ مہم'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _copy(
                  'Campaign details are sample configuration.',
                  'مہم کی تفصیل نمونہ ترتیب ہے۔',
                ),
              ),
              TextButton(
                onPressed: () => context.go(LLRoutePaths.donorJourney('D-16')),
                child: Text(_copy('View sample campaign', 'نمونہ مہم دیکھیں')),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LLListTile(
          title: _copy(
            'Availability end time · optional',
            'دستیابی کا اختتامی وقت · اختیاری',
          ),
          subtitle: _copy(
            'Sample configuration; not '
                'saved in Demo.',
            'نمونہ ترتیب؛ ڈیمو میں محفوظ '
                'نہیں۔',
          ),
          leading: const Icon(Icons.schedule),
          onTap: _showDemoInfo,
        ),
        const SizedBox(height: 12),
        LLCard(
          child: Column(
            children: [
              Text(
                _copy('Eligibility information', 'اہلیت کی معلومات'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(
                _copy(
                  'Eligibility is not available '
                      'in this Demo build. Final '
                      'screening takes place at the '
                      'centre.',
                  'اس ڈیمو میں اہلیت کی معلومات '
                      'دستیاب نہیں۔ حتمی اسکریننگ '
                      'مرکز پر ہوگی۔',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _copy(
            'Verified donation history appears when available.',
            'تصدیق شدہ عطیات کی تاریخ دستیاب ہونے پر دکھائی جائے گی۔',
          ),
        ),
        const SizedBox(height: 12),
        _nextButton('D-07'),
      ],
    );
  }

  Widget _hero(IconData icon, String label) => Center(
    child: Semantics(
      image: true,
      label: label,
      child: Container(
        width: LLSpacing.heroMedium,
        height: LLSpacing.heroMedium,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              LLColors.redTint25,
              LLColors.deepCrimson,
              LLColors.deepShadow,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: LLColors.redGlowShadow,
              blurRadius: LLSpacing.heroGlowBlur,
              spreadRadius: LLSpacing.heroGlowSpread,
            ),
          ],
        ),
        child: Icon(icon, color: LLColors.pureWhite, size: LLSpacing.heroIcon),
      ),
    ),
  );

  Widget _demoNotice() => const LLBanner(
    message: 'Demo mode · sample data',
    kind: LLBannerKind.info,
  );

  Widget _nextButton(String screenId) => LLButton(
    label: _copy('Continue · Demo', 'جاری رکھیں · ڈیمو'),
    onPressed: () => context.go(LLRoutePaths.donorJourney(screenId)),
  );

  Future<void> _showDemoInfo() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_copy('Demo only', 'صرف ڈیمو')),
      content: Text(
        _copy(
          'This preference is not saved '
              'in the Demo build.',
          'یہ ترجیح ڈیمو میں محفوظ نہیں '
              'ہوتی۔',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(_copy('Close', 'بند کریں')),
        ),
      ],
    ),
  );
}
