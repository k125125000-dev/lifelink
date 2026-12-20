import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';

/// FR-GEN-001/002, FR-AUTH-001/002/003/005/009/010: general onboarding screens.
/// Inputs and authentication remain explicitly simulated while in Demo mode.
class GeneralScreen extends StatefulWidget {
  const GeneralScreen({
    super.key,
    required this.screenId,
    required this.onLocaleChanged,
    this.state = 'success',
  });

  final String screenId;
  final ValueChanged<String> onLocaleChanged;
  final String state;

  @override
  State<GeneralScreen> createState() => _GeneralScreenState();
}

class _GeneralScreenState extends State<GeneralScreen> {
  int _slide = 0;
  String _language = 'en';
  String? _selectedRole;
  String _phone = '';
  String _otp = '';
  String? _phoneError;
  String? _otpError;

  bool get _isUrdu => _language == 'ur';
  String _copy(String en, String ur) => _isUrdu ? ur : en;
  late final PageController _onboardingController = PageController();

  @override
  void dispose() {
    _onboardingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context).languageCode;
    if (_language == 'en' && currentLocale == 'ur') _language = 'ur';
    if (widget.state != 'success') return _stateScaffold();
    return switch (widget.screenId) {
      'G-02' => _languageScreen(),
      'G-03' => _onboardingScreen(),
      'G-04' => _welcomeScreen(),
      'G-05' => _phoneScreen(),
      'G-06' => _otpScreen(),
      'G-07' => _roleChoiceScreen(),
      _ => _unavailableScreen(),
    };
  }

  Widget _stateScaffold() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.screen),
          child: switch (widget.state) {
            'loading' => const LLSkeleton(height: 240, radius: LLRadii.card),
            'empty' => LLEmptyState(
              title: _copy('No information yet', 'ابھی معلومات دستیاب نہیں'),
              message: _copy(
                'Continue to set up '
                    'LifeLink.',
                'لائف لنک سیٹ اپ کرنے کے '
                    'لیے جاری رکھیں۔',
              ),
              icon: Icons.volunteer_activism_outlined,
              action: _continueButton(),
            ),
            'offline' => _stateMessage(
              Icons.wifi_off,
              _copy('You are offline', 'آپ آف لائن ہیں'),
              _copy(
                'You can continue with the '
                    'saved Demo '
                    'experience. Live sign-in '
                    'needs a '
                    'connection.',
                'محفوظ ڈیمو جاری رکھا جا '
                    'سکتا ہے۔ لائیو '
                    'سائن اِن کے لیے کنکشن '
                    'درکار ہے۔',
              ),
            ),
            'error' => _stateMessage(
              Icons.error_outline,
              _copy('This screen could not load', 'یہ اسکرین لوڈ نہیں ہو سکی'),
              _copy(
                'Try again, or continue '
                    'with Demo.',
                'دوبارہ کوشش کریں یا ڈیمو '
                    'جاری رکھیں۔',
              ),
            ),
            _ => _stateMessage(
              Icons.check_circle_outline,
              _copy('Ready', 'تیار'),
              _copy(
                'Continue when you are '
                    'ready.',
                'تیار ہونے پر جاری رکھیں۔',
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
      Icon(icon, size: 44, color: LLColors.lifeRed),
      const SizedBox(height: 12),
      Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      _continueButton(),
    ],
  );

  String get _title => switch (widget.screenId) {
    'G-02' => _copy('Choose language', 'زبان منتخب کریں'),
    'G-03' => _copy('Welcome to LifeLink', 'لائف لنک میں خوش آمدید'),
    'G-04' => 'LifeLink',
    'G-05' => _copy(
      'Sign in or create an '
          'account',
      'سائن اِن کریں یا اکاؤنٹ '
          'بنائیں',
    ),
    'G-06' => _copy('Verify your number', 'اپنے نمبر کی تصدیق کریں'),
    'G-07' => _copy('Choose how to take part', 'اپنا کردار منتخب کریں'),
    _ => _copy('LifeLink', 'لائف لنک'),
  };

  Widget _languageScreen() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: Directionality(
        textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            _demoNotice(),
            const SizedBox(height: 18),
            _heroMark(
              Icons.translate,
              _copy(
                'A language that feels like '
                    'yours',
                'اپنی پسند کی زبان',
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _copy('Choose a language', 'زبان منتخب کریں'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            _languageCard(
              'en',
              'English',
              'LifeLink · Connecting '
                  'Humanity. Saving '
                  'Lives.',
            ),
            const SizedBox(height: 12),
            _languageCard(
              'ur',
              'اردو',
              'لائف لنک · انسانیت کو '
                  'جوڑیں، زندگیاں '
                  'بچائیں',
            ),
            const SizedBox(height: 18),
            LLGlassCard(
              child: Directionality(
                textDirection: _isUrdu ? TextDirection.rtl : TextDirection.ltr,
                child: Row(
                  children: [
                    const Icon(
                      Icons.visibility_outlined,
                      color: LLColors.lifeRed,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _copy(
                          'Preview: the layout '
                              'mirrors when Urdu is '
                              'selected.',
                          'پیش نظارہ: اردو منتخب کرنے '
                              'پر ترتیب دائیں '
                              'سے بائیں ہو جاتی ہے۔',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            _continueButton(
              onPressed: () {
                widget.onLocaleChanged(_language);
                context.go(LLRoutePaths.mobileScreen('G-03'));
              },
            ),
            const SizedBox(height: 8),
            _textButton(
              _copy('Skip for now', 'ابھی چھوڑیں'),
              () => context.go(LLRoutePaths.mobileScreen('G-04')),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _languageCard(String code, String label, String preview) {
    final selected = _language == code;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label${selected ? ', selected' : ''}',
      child: LLGlassCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(LLRadii.card),
          onTap: () => setState(() => _language = code),
          child: Row(
            children: [
              AnimatedContainer(
                duration: LLMotion.fast,
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: selected ? LLColors.lifeRed : LLColors.pearlMist,
                  border: Border.all(
                    color: selected ? LLColors.lifeRed : LLColors.deepCrimson,
                  ),
                ),
                child: Icon(
                  selected ? Icons.check : Icons.language,
                  color: selected ? LLColors.pureWhite : LLColors.deepCrimson,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(preview, style: Theme.of(context).textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _onboardingScreen() {
    const titles = [
      ('One drop. Two lives.', 'ایک قطرہ، دو زندگیاں'),
      (
        'Help is closer than you '
            'think.',
        'مدد آپ کے قریب ہے',
      ),
      (
        'Your blood. Their '
            'tomorrow.',
        'آپ کا خون، ان کا کل',
      ),
    ];
    const descriptions = [
      (
        'A small act can connect '
            'people when it '
            'matters.',
        'ایک چھوٹا قدم ضرورت کے وقت '
            'لوگوں کو جوڑ '
            'سکتا ہے۔',
      ),
      (
        'LifeLink coordinates '
            'requests with '
            'participating blood banks.',
        'لائف لنک درخواستوں کو شریک '
            'بلڈ بینکس سے '
            'مربوط کرتا ہے۔',
      ),
      (
        'Get alerted. Decide '
            'freely. The centre '
            'makes the final screening.',
        'الرٹ پائیں۔ اپنی مرضی سے '
            'فیصلہ کریں۔ حتمی '
            'اسکریننگ مرکز پر ہوگی۔',
      ),
    ];
    const icons = [
      Icons.favorite_outline,
      Icons.hub_outlined,
      Icons.bloodtype_outlined,
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                12,
                LLSpacing.screen,
                4,
              ),
              child: Row(
                children: [
                  _wordmark(),
                  const Spacer(),
                  TextButton(
                    onPressed: () =>
                        context.go(LLRoutePaths.mobileScreen('G-04')),
                    child: Text(_copy('Skip', 'چھوڑیں')),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                itemCount: titles.length,
                controller: _onboardingController,
                onPageChanged: (value) => setState(() => _slide = value),
                itemBuilder: (context, index) => Padding(
                  padding: const EdgeInsets.all(LLSpacing.screen),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _heroMark(
                        icons[index],
                        _isUrdu ? titles[index].$2 : titles[index].$1,
                        size: 220,
                      ),
                      const SizedBox(height: 32),
                      Text(
                        _isUrdu ? titles[index].$2 : titles[index].$1,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _isUrdu
                            ? descriptions[index].$2
                            : descriptions[index].$1,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (index == 2) ...[
                        const SizedBox(height: 18),
                        TextButton(
                          onPressed: _showSafetyNote,
                          child: Text(
                            _copy(
                              'Medical safety information',
                              'طبی حفاظت کی معلومات',
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                8,
                LLSpacing.screen,
                24,
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => AnimatedContainer(
                        duration: LLMotion.fast,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _slide == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _slide == index
                              ? LLColors.lifeRed
                              : LLColors.deepCrimson.withValues(alpha: .25),
                          borderRadius: BorderRadius.circular(LLRadii.pill),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _continueButton(
                    label: _slide == 2
                        ? _copy('Continue', 'جاری رکھیں')
                        : _copy('Next', 'اگلا'),
                    onPressed: () {
                      if (_slide < 2) {
                        _onboardingController.animateToPage(
                          _slide + 1,
                          duration: LLMotion.base,
                          curve: LLMotion.standard,
                        );
                      } else {
                        context.go(LLRoutePaths.mobileScreen('G-04'));
                      }
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _welcomeScreen() => Scaffold(
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          const SizedBox(height: 8),
          _wordmark(),
          const SizedBox(height: 18),
          _heroMark(
            Icons.public,
            _copy(
              'A verified process, built '
                  'around people',
              'لوگوں کے لیے ایک تصدیق شدہ '
                  'عمل',
            ),
            size: 248,
          ),
          const SizedBox(height: 18),
          Text(
            _copy(
              'Connecting Humanity. '
                  'Saving Lives.',
              'انسانیت کو جوڑیں، زندگیاں '
                  'بچائیں۔',
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 10),
          Text(
            _copy(
              'Coordinate blood requests '
                  'with '
                  'participating centres. '
                  'LifeLink does not '
                  'provide medical screening.',
              'شریک مراکز کے ساتھ خون کی '
                  'درخواستوں میں '
                  'تعاون کریں۔ لائف لنک طبی '
                  'اسکریننگ فراہم '
                  'نہیں کرتا۔',
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          _demoNotice(),
          const SizedBox(height: 18),
          _continueButton(
            label: _copy('Sign in', 'سائن اِن کریں'),
            icon: Icons.login,
            onPressed: () => context.go(LLRoutePaths.mobileScreen('G-05')),
          ),
          const SizedBox(height: 10),
          LLButton(
            label: _copy('Create account', 'اکاؤنٹ بنائیں'),
            variant: LLButtonVariant.outline,
            icon: Icons.person_add_alt_1,
            onPressed: () => context.go(LLRoutePaths.mobileScreen('G-05')),
          ),
          const SizedBox(height: 10),
          _textButton(
            _copy('Continue as guest', 'بطور مہمان جاری رکھیں'),
            () => context.go(LLRoutePaths.mobileScreen('G-17')),
          ),
          const SizedBox(height: 10),
          Text(
            _copy(
              'Sample counts are '
                  'intentionally not shown. '
                  'Live aggregate counts '
                  'appear only when '
                  'connected to verified '
                  'data.',
              'نمونہ اعداد نہیں دکھائے '
                  'گئے۔ براہِ راست '
                  'مجموعی اعداد صرف تصدیق شدہ '
                  'ڈیٹا سے منسلک '
                  'ہونے پر دکھائے جاتے ہیں۔',
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );

  Widget _roleChoiceScreen() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _demoNotice(),
          const SizedBox(height: 20),
          _heroMark(
            Icons.volunteer_activism_outlined,
            _copy(
              'Choose your LifeLink role',
              'لائف لنک میں اپنا کردار منتخب کریں',
            ),
            size: 164,
          ),
          const SizedBox(height: 20),
          Text(
            _copy(
              'How would you like to take part?',
              'آپ کس طرح حصہ لینا چاہیں گے؟',
            ),
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          _roleCard(
            'donor',
            Icons.bloodtype_outlined,
            _copy('I want to donate', 'میں عطیہ دینا چاہتا ہوں'),
            _copy(
              'Receive relevant requests and decide freely.',
              'متعلقہ درخواستیں دیکھیں اور اپنی مرضی سے فیصلہ کریں۔',
            ),
          ),
          const SizedBox(height: 12),
          _roleCard(
            'requester',
            Icons.volunteer_activism_outlined,
            _copy('I need blood', 'مجھے خون درکار ہے'),
            _copy(
              'Coordinate a request with participating centres.',
              'شریک مراکز کے ساتھ درخواست میں تعاون کریں۔',
            ),
          ),
          const SizedBox(height: 12),
          _roleCard(
            'both',
            Icons.swap_horiz,
            _copy('Both', 'دونوں'),
            _copy(
              'Use both donor and requester features.',
              'عطیہ دہندہ اور درخواست گزار، دونوں سہولتیں استعمال کریں۔',
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _copy(
              'You can change roles later in your profile.',
              'آپ بعد میں اپنے پروفائل میں کردار تبدیل کر سکتے ہیں۔',
            ),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          LLButton(
            label: _copy('Continue', 'جاری رکھیں'),
            onPressed: _selectedRole == null
                ? null
                : () => context.go(LLRoutePaths.mobileScreen('G-08')),
          ),
        ],
      ),
    ),
  );

  Widget _roleCard(String role, IconData icon, String title, String detail) {
    final selected = _selectedRole == role;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title. $detail',
      child: LLGlassCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(LLRadii.card),
          onTap: () => setState(() => _selectedRole = role),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                AnimatedContainer(
                  duration: LLMotion.fast,
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: selected ? LLColors.lifeRed : LLColors.pearlMist,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected ? LLColors.lifeRed : LLColors.deepCrimson,
                    ),
                  ),
                  child: Icon(
                    selected ? Icons.check : icon,
                    color: selected ? LLColors.pureWhite : LLColors.deepCrimson,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        detail,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phoneScreen() => Scaffold(
    appBar: LLAppBar(
      title: _title,
      leading: IconButton(
        tooltip: _copy('Back', 'واپس'),
        onPressed: () => context.go(LLRoutePaths.mobileScreen('G-04')),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _demoNotice(),
          const SizedBox(height: 20),
          _heroMark(
            Icons.bloodtype_outlined,
            _copy('Your number stays private', 'آپ کا نمبر نجی رہتا ہے'),
            size: 150,
          ),
          const SizedBox(height: 18),
          Text(
            _copy('Mobile number', 'موبائل نمبر'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
                decoration: BoxDecoration(
                  color: LLColors.pearlMist,
                  borderRadius: BorderRadius.circular(LLRadii.input),
                  border: Border.all(color: LLColors.deepCrimson),
                ),
                child: const Text(
                  '+92',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  key: const ValueKey('phone-input'),
                  keyboardType: TextInputType.phone,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  onChanged: (value) => setState(() {
                    _phone = value;
                    _phoneError = null;
                  }),
                  decoration: InputDecoration(
                    labelText: _copy('Phone number', 'فون نمبر'),
                    hintText: '3XX XXX XXXX',
                    errorText: _phoneError,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _copy(
              'We use your number for '
                  'sign-in and '
                  'essential request updates. '
                  'It is not shown '
                  'to requesters before you '
                  'accept.',
              'آپ کا نمبر سائن اِن اور '
                  'ضروری اپ ڈیٹس کے '
                  'لیے استعمال ہوتا ہے۔ قبول '
                  'کرنے سے پہلے یہ '
                  'درخواست گزار کو نہیں '
                  'دکھایا جاتا۔',
            ),
          ),
          const SizedBox(height: 18),
          _continueButton(
            label: _copy('Continue', 'جاری رکھیں'),
            onPressed: _submitPhone,
          ),
          const SizedBox(height: 10),
          _textButton(
            _copy(
              'Use Demo without SMS',
              'SMS کے بغیر ڈیمو استعمال '
                  'کریں',
            ),
            () => context.go(LLRoutePaths.mobileScreen('G-07')),
          ),
        ],
      ),
    ),
  );

  void _submitPhone() {
    final digits = _phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(
        () => _phoneError = _copy(
          'Enter a 10-digit mobile '
              'number after +92.',
          '+92 کے بعد 10 ہندسوں کا '
              'موبائل نمبر درج '
              'کریں۔',
        ),
      );
      return;
    }
    context.go(LLRoutePaths.mobileScreen('G-06'));
  }

  Widget _otpScreen() => Scaffold(
    appBar: LLAppBar(
      title: _title,
      leading: IconButton(
        tooltip: _copy('Back', 'واپس'),
        onPressed: () => context.go(LLRoutePaths.mobileScreen('G-05')),
        icon: const Icon(Icons.arrow_back),
      ),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _demoNotice(),
          const SizedBox(height: 18),
          _heroMark(
            Icons.sms_outlined,
            _copy(
              'A code will verify your '
                  'number',
              'ایک کوڈ آپ کے نمبر کی '
                  'تصدیق کرے گا',
            ),
            size: 170,
          ),
          const SizedBox(height: 18),
          Text(
            _copy('Enter the 6-digit code', '6 ہندسوں کا کوڈ درج کریں'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Semantics(
            label: _copy(
              'Six-digit verification code',
              'چھ ہندسوں کا تصدیقی کوڈ',
            ),
            textField: true,
            child: SizedBox(
              height: 58,
              child: Stack(
                children: [
                  ExcludeSemantics(
                    child: Row(
                      children: List.generate(6, (index) {
                        final digit = index < _otp.length ? _otp[index] : '';
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsetsDirectional.only(
                              end: index == 5 ? 0 : 6,
                            ),
                            child: AnimatedContainer(
                              duration: LLMotion.fast,
                              decoration: BoxDecoration(
                                color: digit.isEmpty
                                    ? Theme.of(context).colorScheme.surface
                                    : LLColors.pearlMist,
                                borderRadius: BorderRadius.circular(
                                  LLRadii.input,
                                ),
                                border: Border.all(
                                  color: digit.isEmpty
                                      ? Theme.of(context).colorScheme.outline
                                      : LLColors.lifeRed,
                                  width: digit.isEmpty ? 1 : 2,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  digit,
                                  style: Theme.of(context).textTheme.titleLarge,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  Positioned.fill(
                    child: TextField(
                      key: const ValueKey('otp-input'),
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      showCursor: false,
                      style: TextStyle(
                        color: LLColors.deepShadow.withValues(alpha: 0),
                        fontSize: 1,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        counterText: '',
                        contentPadding: EdgeInsets.zero,
                      ),
                      onChanged: (value) => setState(() {
                        _otp = value;
                        _otpError = null;
                      }),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _copy(
              'SMS auto-fill is available when the service is configured.',
              'سروس ترتیب ہونے پر SMS خودکار طور پر درج ہو سکتا ہے۔',
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (_otpError != null) ...[
            const SizedBox(height: 4),
            Text(
              _otpError!,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: LLColors.lifeRed),
              semanticsLabel: _otpError,
            ),
          ],
          const SizedBox(height: 8),
          Text(
            _copy(
              'Codes expire after 5 '
                  'minutes. Resend '
                  'becomes available after 30 '
                  'seconds; up to '
                  '3 messages per hour.',
              'کوڈ 5 منٹ بعد ختم ہو جاتا '
                  'ہے۔ 30 سیکنڈ بعد '
                  'دوبارہ بھیجیں؛ فی گھنٹہ '
                  'زیادہ سے زیادہ 3 '
                  'پیغامات۔',
            ),
          ),
          const SizedBox(height: 16),
          LLButton(label: _copy('Verify', 'تصدیق کریں'), onPressed: _verifyOtp),
          const SizedBox(height: 8),
          LLButton(
            label: _copy('Resend code', 'کوڈ دوبارہ بھیجیں'),
            variant: LLButtonVariant.outline,
          ),
          const SizedBox(height: 14),
          LLBanner(
            message: _copy(
              'SMS delivery is not '
                  'configured in this '
                  'Demo build. No code was '
                  'sent.',
              'اس ڈیمو میں SMS سروس ترتیب '
                  'نہیں دی گئی۔ '
                  'کوئی کوڈ نہیں بھیجا گیا۔',
            ),
            kind: LLBannerKind.info,
          ),
          const SizedBox(height: 10),
          _textButton(
            _copy(
              'Continue with Demo account',
              'ڈیمو اکاؤنٹ کے ساتھ جاری '
                  'رکھیں',
            ),
            () => context.go(LLRoutePaths.mobileScreen('G-07')),
          ),
        ],
      ),
    ),
  );

  void _verifyOtp() {
    if (_otp.length != 6) {
      setState(
        () =>
            _otpError = _copy('Enter all 6 digits.', 'تمام 6 ہندسے درج کریں۔'),
      );
      return;
    }
    setState(
      () => _otpError = _copy(
        'OTP is not available in '
            'Demo mode. Use the '
            'Demo account to continue.',
        'ڈیمو موڈ میں OTP دستیاب '
            'نہیں۔ جاری رکھنے '
            'کے لیے ڈیمو اکاؤنٹ استعمال '
            'کریں۔',
      ),
    );
  }

  Widget _heroMark(IconData icon, String label, {double size = 180}) => Center(
    child: Semantics(
      image: true,
      label: label,
      child: Container(
        width: size,
        height: size,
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
              blurRadius: 26,
              spreadRadius: 3,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * .72,
              height: size * .72,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: LLColors.pureWhite.withValues(alpha: .45),
                  width: 1.5,
                ),
              ),
            ),
            Icon(icon, color: LLColors.pureWhite, size: size * .36),
          ],
        ),
      ),
    ),
  );

  Widget _demoNotice() => Semantics(
    label: _copy(
      'Sample data, demonstration '
          'only',
      'نمونہ ڈیٹا، صرف مظاہرے کے '
          'لیے',
    ),
    child: LLCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      child: Row(
        children: [
          const Icon(Icons.science_outlined, color: LLColors.lifeRed, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _copy(
                'Demo mode · sample '
                    'experience',
                'ڈیمو موڈ · نمونہ تجربہ',
              ),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _wordmark() => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      const Icon(Icons.bloodtype, color: LLColors.lifeRed, size: 30),
      const SizedBox(width: 6),
      Text(
        'Life',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: LLColors.lifeRed,
          fontWeight: FontWeight.w800,
        ),
      ),
      Text(
        'Link',
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          color: Theme.of(context).colorScheme.onSurface,
          fontWeight: FontWeight.w800,
        ),
      ),
    ],
  );

  Widget _continueButton({
    String? label,
    VoidCallback? onPressed,
    IconData? icon,
  }) => LLButton(
    label: label ?? _copy('Continue', 'جاری رکھیں'),
    icon: icon,
    onPressed:
        onPressed ??
        () => context.go(LLRoutePaths.mobileScreen(widget.screenId)),
  );

  Widget _textButton(String label, VoidCallback onPressed) =>
      TextButton(onPressed: onPressed, child: Text(label));

  Future<void> _showSafetyNote() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_copy('Medical safety', 'طبی حفاظت')),
      content: Text(
        _copy(
          'LifeLink coordinates '
              'requests. It does not '
              'determine medical fitness. '
              'Final screening '
              'takes place at the centre.',
          'لائف لنک درخواستوں میں '
              'تعاون کرتا ہے۔ یہ '
              'طبی اہلیت کا فیصلہ نہیں '
              'کرتا۔ حتمی '
              'اسکریننگ مرکز پر ہوگی۔',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(_copy('Close', 'بند کریں')),
        ),
      ],
    ),
  );

  Widget _unavailableScreen() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: Text(
          _copy(
            'This screen is being '
                'prepared.',
            'یہ اسکرین تیار کی جا رہی '
                'ہے۔',
          ),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
