import 'dart:async' show unawaited;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/permissions/permission_service.dart';
import '../../core/text/bidi.dart';
import '../../core/text/sample_copy.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/batch_3b_hero.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';
import 'health_question_set.dart';

/// FR-DON-001..008: donor registration steps.
/// Medical questions stay configured; no eligibility decision is fabricated
/// when the Demo configuration is empty.
class DonorRegistrationScreen extends StatefulWidget {
  const DonorRegistrationScreen({
    super.key,
    required this.screenId,
    this.state = 'success',
    this.returnTo,
  });

  final String screenId;
  final String state;
  final String? returnTo;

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
  bool _didCheckLocationPermission = false;
  bool _permissionBusy = false;
  LocationOutcome? _locationOutcome;
  HealthQuestionSet _healthQuestionSet = HealthQuestionSet.demoSample;
  final Map<String, bool> _healthAnswers = {};
  int _healthQuestionIndex = 0;
  bool _didRestoreHealthAnswers = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (!_didRestoreDemoData) {
      if (!store.isLoaded) return;
      _didRestoreDemoData = true;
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
    if (widget.screenId == 'D-03' &&
        store.isLoaded &&
        !_didRestoreHealthAnswers) {
      _didRestoreHealthAnswers = true;
      final configured = store.mapValue('healthQuestionSet');
      if (configured.isNotEmpty) {
        _healthQuestionSet = HealthQuestionSet.fromConfiguration(configured);
      }
      final profile = store.mapValue('profile');
      final answers = profile['healthAnswers'];
      if (answers is Map) {
        for (final entry in answers.entries) {
          if (entry.key is String && entry.value is bool) {
            _healthAnswers[entry.key as String] = entry.value as bool;
          }
        }
      }
      final savedIndex = profile['healthQuestionIndex'];
      if (savedIndex is int) {
        final bounded = savedIndex.clamp(
          0,
          _healthQuestionSet.questions.length,
        );
        final firstMissing = _healthQuestionSet.questions.indexWhere(
          (question) => !_healthAnswers.containsKey(question.id),
        );
        _healthQuestionIndex = firstMissing >= 0 && bounded > firstMissing
            ? firstMissing
            : bounded;
      }
    }
    if (widget.screenId == 'D-04' &&
        store.isLoaded &&
        !_didCheckLocationPermission) {
      _didCheckLocationPermission = true;
      unawaited(_checkDonorLocationPermission());
    }
  }

  @override
  void didUpdateWidget(covariant DonorRegistrationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.screenId != 'D-04' &&
        widget.screenId == 'D-04' &&
        !_didCheckLocationPermission) {
      _didCheckLocationPermission = true;
      unawaited(_checkDonorLocationPermission());
    }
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

  String _shownSample(Object? value) =>
      localizedSample('${value ?? ''}', urdu: _isUrdu);
  String get _initials => _name.text
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.substring(0, 1).toUpperCase())
      .join();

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
      appBar:
          widget.screenId == 'D-06' ||
              widget.screenId == 'D-01' ||
              widget.screenId == 'D-02' ||
              widget.screenId == 'D-04' ||
              widget.screenId == 'D-03' ||
              widget.screenId == 'D-05'
          ? null
          : LLAppBar(
              title: _title,
              leading: IconButton(
                tooltip: _copy('Back', 'واپس'),
                onPressed: () => context.go(LLRoutePaths.mobileScreen('G-10')),
                icon: const Icon(Icons.arrow_back),
              ),
            ),
      bottomNavigationBar: widget.screenId == 'D-06'
          ? _homeNavigationBar()
          : null,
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
      Batch3BHero(
        kind: Batch3BHeroKind.donor,
        height: 352,
        artTop: 206,
        onBack: () => context.go(LLRoutePaths.mobileScreen('G-10')),
        title: _copy('Tell us about you', 'اپنے بارے میں بتائیں'),
        subtitle: _copy(
          'We only keep what we need.',
          'ہم صرف وہی رکھتے ہیں جو ضروری ہو۔',
        ),
        step: _copy('Step 1 of 5', 'مرحلہ 1 از 5'),
        initials: _initials,
        areaEnabled: _areaConsent,
      ),
      const SizedBox(height: 12),
      LLBanner(
        message: _copy(
          'Your profile and availability are self-reported, not medical '
              'clearance. Donation-centre staff determine eligibility during '
              'screening.',
          'آپ کا پروفائل اور دستیابی آپ کی بتائی ہوئی معلومات ہیں، طبی '
              'منظوری نہیں۔ عطیہ مرکز کا عملہ اسکریننگ کے دوران اہلیت کا '
              'فیصلہ کرتا ہے۔',
        ),
        kind: LLBannerKind.info,
      ),
      const SizedBox(height: 12),
      TextField(
        controller: _name,
        onChanged: (_) => setState(() {}),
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
                'You must be at least 18 to register as a donor.',
                'عطیہ دہندہ کے طور پر رجسٹر ہونے کے لیے عمر کم از کم '
                    '18 سال ہونی چاہیے۔',
              )
            : _copy(
                'Donor registration is available up to age 60 in this Demo.',
                'اس ڈیمو میں عطیہ دہندہ رجسٹریشن 60 سال کی عمر تک دستیاب ہے۔',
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
      Batch3BHero(
        kind: Batch3BHeroKind.bloodGroup,
        height: 420,
        artTop: 204,
        onBack: () => context.go(LLRoutePaths.donorJourney('D-01')),
        title: _copy('Your blood group', 'آپ کا بلڈ گروپ'),
        subtitle: _copy(
          'Tap the drop that matches you',
          'اپنے گروپ والی بوند پر ٹیپ کریں',
        ),
        step: _copy('Step 2 of 5', 'مرحلہ 2 از 5'),
        bloodGroup: _bloodGroup,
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

  Widget _questionnaire() {
    final questions = _healthQuestionSet.questions;
    if (questions.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _healthQuestionNotice(),
          LLEmptyState(
            title: _copy(
              'No questions in this configuration',
              'اس ترتیب میں سوالات نہیں',
            ),
            message: _copy(
              'The blood bank has not supplied a question set. '
                  'You can use the labelled Demo sample set.',
              'بلڈ بینک نے سوالات فراہم نہیں کیے۔ آپ واضح طور پر نشان زد '
                  'ڈیمو نمونہ استعمال کر سکتے ہیں۔',
            ),
            action: LLButton(
              label: _copy(
                'Load Demo sample questions',
                'ڈیمو کے نمونہ سوالات لوڈ کریں',
              ),
              onPressed: () => setState(() {
                _healthQuestionSet = HealthQuestionSet.demoSample;
                _healthQuestionIndex = 0;
                _healthAnswers.clear();
                _saveHealthAnswers();
              }),
            ),
          ),
        ],
      );
    }
    final summary = _healthQuestionIndex >= questions.length;
    final question = summary
        ? null
        : questions[_healthQuestionIndex.clamp(0, questions.length - 1)];
    final answered = _healthAnswers.length;
    return ListView(
      padding: const EdgeInsets.all(LLSpacing.screen),
      children: [
        Batch3BHero(
          kind: Batch3BHeroKind.shield,
          height: MediaQuery.textScalerOf(context).scale(1) > 1.4 ? 320 : 260,
          artTop: 142,
          onBack: () => summary || _healthQuestionIndex > 0
              ? _previousHealthQuestion()
              : context.go(LLRoutePaths.donorJourney('D-02')),
          title: _copy('Health questionnaire', 'صحت سے متعلق سوالنامہ'),
          subtitle: summary
              ? _copy('Review your answers', 'اپنے جوابات کا جائزہ لیں')
              : _copy(
                  'Question ${_healthQuestionIndex + 1} of ${questions.length}',
                  'سوال ${_healthQuestionIndex + 1} از ${questions.length}',
                ),
          step: _copy('Step 3 of 5', 'مرحلہ 3 از 5'),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        _healthQuestionNotice(),
        const SizedBox(height: LLSpacing.cardGap),
        Semantics(
          liveRegion: true,
          label: summary
              ? _copy(
                  'All questions answered. Review your responses.',
                  'تمام سوالات کے جواب محفوظ ہیں۔ اپنے جوابات دیکھیں۔',
                )
              : _copy(
                  'Question ${_healthQuestionIndex + 1} '
                      'of ${questions.length}. $answered answered.',
                  'سوال ${_healthQuestionIndex + 1} از ${questions.length}۔ '
                      '$answered کے جواب محفوظ ہیں۔',
                ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(
                value: summary ? 1 : answered / questions.length,
                minHeight: 8,
                borderRadius: BorderRadius.circular(LLRadii.pill),
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest,
                color: LLColors.lifeRed,
              ),
              const SizedBox(height: LLSpacing.unit * 2),
              Text(
                summary
                    ? _copy(
                        'Final summary · $answered of ${questions.length} '
                            'answered',
                        'آخری خلاصہ · $answered از ${questions.length} '
                            'جواب محفوظ',
                      )
                    : _copy(
                        'Your response · ${_healthQuestionIndex + 1} / '
                            '${questions.length}',
                        'آپ کا جواب · ${_healthQuestionIndex + 1} / '
                            '${questions.length}',
                      ),
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ],
          ),
        ),
        const SizedBox(height: LLSpacing.cardGap),
        if (summary)
          ...questions.map((item) {
            final answer = _healthAnswers[item.id];
            return Padding(
              padding: const EdgeInsets.only(bottom: LLSpacing.unit * 2),
              child: LLCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      answer == true
                          ? Icons.check_circle_outline
                          : Icons.highlight_off,
                      color: LLColors.lifeRed,
                      semanticLabel: answer == true
                          ? _copy('Yes', 'ہاں')
                          : _copy('No', 'نہیں'),
                    ),
                    const SizedBox(width: LLSpacing.unit * 2),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.text(
                              urdu:
                                  Localizations.localeOf(
                                    context,
                                  ).languageCode ==
                                  'ur',
                            ),
                          ),
                          const SizedBox(height: LLSpacing.unit),
                          Text(
                            answer == true
                                ? _copy('Yes', 'ہاں')
                                : _copy('No', 'نہیں'),
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          })
        else ...[
          LLCard(
            key: ValueKey('health-question-${question!.id}'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    question.text(
                      urdu:
                          Localizations.localeOf(context).languageCode == 'ur',
                    ),
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: LLSpacing.screen),
                _answerChoice(question.id, true),
                const SizedBox(height: LLSpacing.unit * 2),
                _answerChoice(question.id, false),
              ],
            ),
          ),
          if (_healthAnswers[question.id] == true) ...[
            const SizedBox(height: LLSpacing.cardGap),
            LLBanner(
              kind: LLBannerKind.info,
              message: _copy(
                'Saved for discussion with blood bank staff. This answer '
                    'does not block Demo registration; staff make '
                    'decisions during final screening.',
                'بلڈ بینک کے عملے سے بات کے لیے محفوظ کیا گیا۔ یہ جواب '
                    'ڈیمو رجسٹریشن نہیں روکتا؛ حتمی اسکریننگ میں '
                    'عملہ فیصلہ کرتا ہے۔',
              ),
            ),
          ],
        ],
        const SizedBox(height: LLSpacing.cardGap),
        if (summary) ...[
          LLButton(
            label: _copy('Edit answers', 'جوابات میں ترمیم کریں'),
            variant: LLButtonVariant.outline,
            onPressed: () => setState(() => _healthQuestionIndex = 0),
          ),
          const SizedBox(height: LLSpacing.unit * 2),
          LLButton(
            label: _copy('Complete and continue', 'مکمل کریں اور جاری رکھیں'),
            onPressed: () {
              final profile = DemoStoreScope.of(context).mapValue('profile')
                ..['healthAnswersConfirmedAt'] = DateTime.now()
                    .toUtc()
                    .toIso8601String();
              DemoStoreScope.of(context).setMapValue('profile', profile);
              context.go(
                LLRoutePaths.donorJourney(
                  widget.returnTo == 'D-08' ? 'D-08' : 'D-04',
                ),
              );
            },
          ),
        ] else ...[
          Row(
            children: [
              Expanded(
                child: LLButton(
                  label: _copy('Back', 'واپس'),
                  variant: LLButtonVariant.outline,
                  onPressed: _healthQuestionIndex == 0
                      ? null
                      : _previousHealthQuestion,
                ),
              ),
              const SizedBox(width: LLSpacing.unit * 2),
              Expanded(
                child: LLButton(
                  label: _healthQuestionIndex == questions.length - 1
                      ? _copy('Review answers', 'جوابات دیکھیں')
                      : _copy('Next', 'اگلا'),
                  onPressed: _healthAnswers.containsKey(question!.id)
                      ? _nextHealthQuestion
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: LLSpacing.unit * 2),
          Center(
            child: TextButton.icon(
              onPressed: _saveHealthAnswers,
              icon: const Icon(Icons.save_outlined),
              label: Text(
                _copy(
                  'Saved on this device · Save now',
                  'اس آلے پر محفوظ · ابھی محفوظ کریں',
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: LLSpacing.cardGap),
        LLBanner(
          kind: LLBannerKind.info,
          message: _copy(
            'This is a self-declaration, not medical advice. '
                'Final screening is done by the blood bank.',
            'یہ آپ کا خود بیان کردہ جواب ہے، طبی مشورہ نہیں۔ '
                'حتمی اسکریننگ بلڈ بینک کرتا ہے۔',
          ),
        ),
      ],
    );
  }

  Widget _healthQuestionNotice() => LLBanner(
    kind: LLBannerKind.info,
    message: _copy(
      'Sample questions, medical review pending (OQ-03)',
      'نمونہ سوالات، طبی جائزہ باقی ہے (OQ-03)',
    ),
  );

  Widget _answerChoice(String questionId, bool yes) {
    final selected = _healthAnswers[questionId] == yes;
    final label = yes ? _copy('Yes', 'ہاں') : _copy('No', 'نہیں');
    return Semantics(
      button: true,
      selected: selected,
      label: _copy('Answer $label', 'جواب $label'),
      child: LLButton(
        label: label,
        icon: selected ? Icons.check_circle : Icons.circle_outlined,
        variant: selected ? LLButtonVariant.primary : LLButtonVariant.outline,
        onPressed: () {
          setState(() => _healthAnswers[questionId] = yes);
          _saveHealthAnswers();
        },
      ),
    );
  }

  void _saveHealthAnswers() {
    final store = DemoStoreScope.of(context);
    final profile = store.mapValue('profile')
      ..['healthAnswers'] = Map<String, bool>.from(_healthAnswers)
      ..['healthQuestionIndex'] = _healthQuestionIndex
      ..['healthQuestionSetVersion'] = _healthQuestionSet.version;
    store.setMapValue('profile', profile);
  }

  void _nextHealthQuestion() {
    if (_healthQuestionIndex >= _healthQuestionSet.questions.length) return;
    setState(() => _healthQuestionIndex++);
    _saveHealthAnswers();
  }

  void _previousHealthQuestion() {
    if (_healthQuestionIndex <= 0) return;
    setState(() => _healthQuestionIndex--);
    _saveHealthAnswers();
  }

  Future<void> _checkDonorLocationPermission() async {
    final state = await PermissionServiceScope.of(
      context,
    ).checkForegroundLocation();
    if (!mounted) return;
    final blocked =
        state == LocationOutcome.denied ||
        state == LocationOutcome.permanentlyDenied ||
        state == LocationOutcome.restricted;
    setState(() {
      _locationOutcome = state;
      if (blocked) {
        _areaConsent = false;
        _liveConsent = false;
      }
    });
    if (blocked) {
      DemoStoreScope.of(context)
        ..setValue('approximateLocation', false)
        ..setValue('liveLocationConsent', false);
    }
  }

  Future<void> _setDonorLocationConsent({
    required bool enabled,
    required bool live,
  }) async {
    if (!enabled) {
      setState(() {
        if (live) {
          _liveConsent = false;
        } else {
          _areaConsent = false;
        }
      });
      DemoStoreScope.of(
        context,
      ).setValue(live ? 'liveLocationConsent' : 'approximateLocation', false);
      return;
    }
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    final service = PermissionServiceScope.of(context);
    LocationOutcome result;
    try {
      result = live
          ? await service.requestPreciseLocation()
          : await service.requestAreaLocation();
    } on Exception catch (_) {
      result = LocationOutcome.denied;
    }
    if (!mounted) return;
    final accepted = live
        ? result == LocationOutcome.precise
        : result == LocationOutcome.precise ||
              result == LocationOutcome.approximate;
    setState(() {
      _permissionBusy = false;
      _locationOutcome = result;
      if (live) {
        _liveConsent = accepted;
      } else {
        _areaConsent = accepted;
      }
    });
    DemoStoreScope.of(
      context,
    ).setValue(live ? 'liveLocationConsent' : 'approximateLocation', accepted);
  }

  Future<void> _openDonorLocationSettings() async {
    await PermissionServiceScope.of(context).openSettings();
    if (mounted) await _checkDonorLocationPermission();
  }

  Widget _locationConsent() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      Batch3BHero(
        kind: Batch3BHeroKind.map,
        height: 380,
        artTop: 178,
        showContinuityDrop: false,
        onBack: () => context.go(LLRoutePaths.donorJourney('D-03')),
        title: _copy('Your location, your choice', 'آپ کا مقام، آپ کا اختیار'),
        subtitle: _copy(
          'Two separate choices, both off until you decide',
          'دو الگ اختیارات، آپ کے فیصلے تک بند',
        ),
        areaEnabled: _areaConsent,
        liveEnabled: _liveConsent,
      ),
      LLConsentTile(
        title: _copy(
          'Approximate area for matching',
          'میچنگ کے لیے تقریبی علاقہ',
        ),
        description: _copy(
          'We use your area, not your exact position.',
          'ہم آپ کا علاقہ استعمال کرتے ہیں، درست مقام نہیں۔',
        ),
        value: _areaConsent,
        onChanged: (value) =>
            _setDonorLocationConsent(enabled: value ?? false, live: false),
      ),
      const SizedBox(height: 8),
      LLConsentTile(
        title: _copy(
          'Live location during an active request',
          'فعال درخواست کے دوران لائیو لوکیشن',
        ),
        description: _copy(
          'Precise location is used only while you are on your way to donate.',
          'درست لوکیشن صرف عطیہ دینے کے لیے راستے میں ہونے پر استعمال ہوتی ہے۔',
        ),
        value: _liveConsent,
        onChanged: (value) =>
            _setDonorLocationConsent(enabled: value ?? false, live: true),
      ),
      const SizedBox(height: 8),
      Text(switch (_locationOutcome) {
        LocationOutcome.approximate => _copy(
          'Approximate access is available. Live sharing needs precise '
              'access and a separate opt-in.',
          'اندازاً اجازت دستیاب ہے۔ لائیو شیئرنگ کے لیے درست اجازت '
              'اور الگ رضامندی درکار ہے۔',
        ),
        LocationOutcome.precise => _copy(
          'Precise foreground access is available. Sharing stays off '
              'until you opt in above.',
          'درست پیش منظر اجازت دستیاب ہے۔ آپ کی رضامندی تک شیئرنگ '
              'بند رہے گی۔',
        ),
        LocationOutcome.permanentlyDenied => _copy(
          'Location is blocked in system settings. You can continue '
              'without it.',
          'سسٹم ترتیبات میں مقام بند ہے۔ آپ اس کے بغیر جاری '
              'رکھ سکتے ہیں۔',
        ),
        LocationOutcome.restricted => _copy(
          'Location access is restricted on this device. You can '
              'continue without it.',
          'اس ڈیوائس پر مقام کی اجازت محدود ہے۔ آپ اس کے بغیر '
              'جاری رکھ سکتے ہیں۔',
        ),
        LocationOutcome.denied => _copy(
          'Location access is off. You can continue without it.',
          'مقام کی اجازت بند ہے۔ آپ اس کے بغیر جاری رکھ سکتے ہیں۔',
        ),
        null => _copy(
          'Location access has not been requested.',
          'مقام کی اجازت کی درخواست نہیں کی گئی۔',
        ),
      }, textAlign: TextAlign.center),
      if (_locationOutcome == LocationOutcome.permanentlyDenied)
        TextButton.icon(
          onPressed: _openDonorLocationSettings,
          icon: const Icon(Icons.settings_outlined),
          label: Text(_copy('Open settings', 'ترتیبات کھولیں')),
        ),
      const SizedBox(height: 16),
      LLButton(
        label: _permissionBusy
            ? _copy('Requesting…', 'درخواست جاری ہے…')
            : _copy('Continue · Demo', 'جاری رکھیں · ڈیمو'),
        onPressed: _permissionBusy
            ? null
            : () => context.go(LLRoutePaths.donorJourney('D-05')),
      ),
      TextButton(
        onPressed: _permissionBusy
            ? null
            : () => context.go(LLRoutePaths.donorJourney('D-05')),
        child: Text(_copy('Not now', 'ابھی نہیں')),
      ),
    ],
  );

  Widget _complete() => ListView(
    padding: const EdgeInsets.all(LLSpacing.screen),
    children: [
      Batch3BHero(
        kind: Batch3BHeroKind.shield,
        height: 392,
        artTop: 206,
        onBack: () => context.go(LLRoutePaths.donorJourney('D-04')),
        title: _copy('Registration complete', 'رجسٹریشن مکمل'),
        subtitle: _copy(
          'Step 5 of 5 · Demo profile',
          'مرحلہ 5 از 5 · ڈیمو پروفائل',
        ),
        step: _copy('Step 5 of 5', 'مرحلہ 5 از 5'),
      ),
      const SizedBox(height: 16),
      LLCard(
        child: Column(
          children: [
            Text(
              _copy(
                'You are ready to continue',
                'آپ جاری رکھنے کے لیے تیار ہیں',
              ),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              _copy(
                'Manage availability and review eligibility from your donor '
                    'home. Final screening takes place at the centre.',
                'اپنے عطیہ دہندہ ہوم سے دستیابی اور اہلیت دیکھیں۔ حتمی '
                    'اسکریننگ مرکز پر ہوگی۔',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      LLBanner(
        message: _copy(
          'Badges and levels · coming later (Release 2)',
          'بیجز اور لیولز · بعد میں دستیاب (ریلیز 2)',
        ),
        kind: LLBannerKind.info,
      ),
      const SizedBox(height: 18),
      _nextButton('D-06'),
    ],
  );

  Widget _home() {
    final store = DemoStoreScope.of(context);
    final profile = store.mapValue('profile');
    final name = localizedSample(
      profile['name'] as String? ?? _copy('Sample donor', 'نمونہ عطیہ دہندہ'),
      urdu: _isUrdu,
    );
    final group =
        profile['bloodGroup'] as String? ?? _copy('Not set', 'درج نہیں');
    final history = store.listValue('donorHistory');
    final cooldownMillis = store.intValue('cooldownUntil');
    final eligibleDate = cooldownMillis > 0
        ? DateTime.fromMillisecondsSinceEpoch(cooldownMillis)
        : null;
    final eligibleLabel = eligibleDate == null
        ? _copy('Not configured', 'ترتیب نہیں دی گئی')
        : MaterialLocalizations.of(context).formatMediumDate(eligibleDate);
    final activeRequests = store.listValue('requests').where((request) {
      return !const {
        'fulfilled',
        'cancelled',
        'rejected',
        'expired',
      }.contains(request['state']);
    }).toList();
    final requestAlert = activeRequests.isEmpty ? null : activeRequests.last;
    final inboxAlert = store
        .listValue('inbox')
        .where((item) => item['id'] == 'sample-alert-01');
    final sampleInbox = inboxAlert.isEmpty ? null : inboxAlert.first;
    final alertTitle = requestAlert != null
        ? _copy(
            'Requester-submitted sample request',
            'درخواست گزار کی نمونہ درخواست',
          )
        : localizedSample(
            sampleInbox?['title'] as String? ?? 'Sample donor alert',
            urdu: _isUrdu,
          );
    final alertMessage = requestAlert != null
        ? '${_copy('Sample request', 'نمونہ درخواست')} · '
              '${ltrIsolate('${requestAlert['bloodGroup'] ?? ''}')} · '
              '${_shownSample(requestAlert['units'])} · '
              '${_shownSample(requestAlert['hospital'])}'
        : localizedSample(
            sampleInbox?['message'] as String? ??
                _copy(
                  'Sample request details unavailable.',
                  'نمونہ درخواست کی تفصیل دستیاب نہیں۔',
                ),
            urdu: _isUrdu,
          );
    final activeRequestId = requestAlert?['id'] as String? ?? 'sample-alert-01';
    final quietHours = store.boolValue('quietHours', fallback: true);
    final initials = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final unreadCount = store
        .listValue('inbox')
        .where((item) => item['read'] != true)
        .length;
    final width = MediaQuery.sizeOf(context).width;
    final statWidth = (width - 72) / 3;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(LLRadii.card + 8),
            gradient: const RadialGradient(
              center: Alignment(1, -.8),
              radius: 1.35,
              colors: [LLColors.deepCrimson, LLColors.deepShadow],
            ),
            border: Border.all(
              color: LLColors.pureWhite.withValues(alpha: .14),
            ),
            boxShadow: const [
              BoxShadow(
                color: LLColors.redGlowShadow,
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Semantics(
                    image: true,
                    label: _copy(
                      'Sample donor profile',
                      'نمونہ عطیہ دہندہ پروفائل',
                    ),
                    child: CircleAvatar(
                      radius: 28,
                      backgroundColor: LLColors.pearlMist,
                      foregroundColor: LLColors.deepShadow,
                      child: Text(
                        initials.isEmpty ? 'D' : initials,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _copy('Your donor home', 'آپ کا عطیہ دہندہ ہوم'),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: LLColors.pureWhite.withValues(
                                  alpha: .78,
                                ),
                              ),
                        ),
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: LLColors.pureWhite,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: _copy('Inbox', 'ان باکس'),
                    onPressed: () =>
                        context.go(LLRoutePaths.mobileScreen('G-11')),
                    icon: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        const Icon(
                          Icons.notifications_none_rounded,
                          color: LLColors.pureWhite,
                          size: 28,
                        ),
                        if (unreadCount > 0)
                          Positioned(
                            top: -7,
                            right: -8,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: LLColors.lifeRed,
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                '$unreadCount',
                                style: const TextStyle(
                                  color: LLColors.pureWhite,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: LLColors.pureWhite.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(LLRadii.pill),
                    border: Border.all(
                      color: LLColors.pureWhite.withValues(alpha: .2),
                    ),
                  ),
                  child: Text(
                    _copy('Demo mode · sample data', 'ڈیمو موڈ · نمونہ ڈیٹا'),
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: LLColors.pureWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Container(
                    width: 104,
                    height: 116,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: LLColors.lifeRed.withValues(alpha: .17),
                      boxShadow: const [
                        BoxShadow(
                          color: LLColors.redGlowShadow,
                          blurRadius: 24,
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.water_drop_rounded,
                      color: LLColors.pureWhite,
                      size: 94,
                      shadows: [
                        Shadow(color: LLColors.redGlowShadow, blurRadius: 22),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _copy('Eligibility information', 'اہلیت کی معلومات'),
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(
                                color: LLColors.pureWhite,
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          _copy(
                            'No medical eligibility decision is configured '
                                'for this sample profile.',
                            'اس نمونہ پروفائل کے لیے طبی اہلیت کا فیصلہ ترتیب '
                                'نہیں دیا گیا۔',
                          ),
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: LLColors.pureWhite.withValues(
                                  alpha: .84,
                                ),
                              ),
                        ),
                        const SizedBox(height: 8),
                        TextButton.icon(
                          onPressed: () =>
                              context.go(LLRoutePaths.donorJourney('D-14')),
                          icon: const Icon(Icons.info_outline, size: 18),
                          label: Text(_copy('View details', 'تفصیل دیکھیں')),
                          style: TextButton.styleFrom(
                            foregroundColor: LLColors.pureWhite,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        LLGlassCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _copy('Available for alerts', 'الرٹس کے لیے دستیاب'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      quietHours
                          ? _copy(
                              'Quiet hours are enabled · Demo preference',
                              'خاموش اوقات فعال ہیں · ڈیمو ترجیح',
                            )
                          : _copy(
                              'Quiet hours are off · Demo preference',
                              'خاموش اوقات بند ہیں · ڈیمو ترجیح',
                            ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: _available,
                onChanged: (value) {
                  setState(() => _available = value);
                  DemoStoreScope.of(context).setValue('availability', value);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _homeStat(
              width: statWidth,
              title: _copy('Blood group', 'بلڈ گروپ'),
              value: ltrIsolate(group),
              note: _copy('Self-declared sample', 'خود درج کردہ نمونہ'),
              icon: Icons.verified_user_outlined,
            ),
            _homeStat(
              width: statWidth,
              title: _copy('Donations', 'عطیات'),
              value: '${history.length}',
              note: _copy(
                'Staff-recorded sample history',
                'اسٹاف ریکارڈ نمونہ تاریخ',
              ),
              icon: Icons.favorite_outline,
            ),
            _homeStat(
              width: statWidth,
              title: _copy('Next eligible', 'اگلی اہلیت'),
              value: eligibleDate == null
                  ? _copy('Not set', 'درج نہیں')
                  : eligibleLabel,
              note: _copy('Sample configuration only', 'صرف نمونہ ترتیب'),
              icon: Icons.calendar_month_outlined,
            ),
          ],
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: Text(
                _copy('Needs you nearby', 'آپ کی ضرورت قریب میں'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              _copy('Sample alerts', 'نمونہ الرٹس'),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: LLColors.deepCrimson,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        LLGlassCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [LLColors.redTint25, LLColors.pureWhite],
                      ),
                    ),
                    child: Icon(
                      Icons.water_drop_rounded,
                      color: Theme.of(context).colorScheme.primary,
                      size: 42,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          alertTitle,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(alertMessage),
                        const SizedBox(height: 7),
                        Text(
                          _copy(
                            'Demo alert · no real distance shown',
                            'ڈیمو الرٹ · حقیقی فاصلہ نہیں دکھایا گیا',
                          ),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              LLButton(
                label: _copy('Review sample alert', 'نمونہ الرٹ دیکھیں'),
                icon: Icons.chevron_right_rounded,
                onPressed: () {
                  store.setValue('activeDonorRequestId', activeRequestId);
                  context.go(LLRoutePaths.donorJourney('D-07'));
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        LLGlassCard(
          child: Row(
            children: [
              const Icon(
                Icons.campaign_outlined,
                color: LLColors.lifeRed,
                size: 30,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _copy('Campaigns near you', 'آپ کے قریب مہمات'),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      _copy(
                        'Sample campaign configuration only',
                        'صرف نمونہ مہم کی ترتیب',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: _copy('View campaigns', 'مہمات دیکھیں'),
                onPressed: () => context.go(LLRoutePaths.donorJourney('D-16')),
                icon: const Icon(Icons.arrow_forward_ios_rounded, size: 18),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go(LLRoutePaths.donorJourney('D-15')),
                icon: const Icon(Icons.history),
                label: Text(_copy('Donation history', 'عطیات کی تاریخ')),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go(LLRoutePaths.donorJourney('D-19')),
                icon: const Icon(Icons.tune),
                label: Text(_copy('Preferences', 'ترجیحات')),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _homeStat({
    required double width,
    required String title,
    required String value,
    required String note,
    required IconData icon,
  }) => SizedBox(
    width: width,
    child: LLGlassCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: LLColors.deepCrimson, size: 20),
          const SizedBox(height: 6),
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 4),
          Text(note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    ),
  );

  Widget _homeNavigationBar() {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    final labels = [
      l10n.text('home'),
      l10n.text('activity'),
      l10n.text('needBlood'),
      l10n.text('inbox'),
      l10n.text('profile'),
    ];
    final unread = store
        .listValue('inbox')
        .where((item) => item['read'] != true)
        .length;
    return LLBottomNav(
      selectedIndex: 0,
      labels: labels,
      inboxBadge: unread,
      onDestinationSelected: (index) {
        final route = switch (index) {
          0 => LLRoutePaths.donorJourney('D-06'),
          1 => LLRoutePaths.mobileScreen('R-11'),
          2 => LLRoutePaths.mobileScreen('R-01'),
          3 => LLRoutePaths.mobileScreen('G-11'),
          _ => LLRoutePaths.mobileScreen('G-12'),
        };
        context.go(route);
      },
    );
  }

  Widget _nextButton(String screenId) => LLButton(
    label: _copy('Continue · Demo', 'جاری رکھیں · ڈیمو'),
    onPressed: () => context.go(LLRoutePaths.donorJourney(screenId)),
  );
}
