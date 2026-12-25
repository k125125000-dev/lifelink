import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/permissions/permission_service.dart';
import '../../core/text/bidi.dart';
import '../../core/text/sample_copy.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/icons/ll_vector_icon.dart';
import '../../design_system/motion_preferences.dart';
import '../../design_system/motion_tokens.dart';
import '../../design_system/widgets/batch_3b_hero.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../design_system/widgets/hero_widgets.dart';
import 'onboarding_art.dart';
import 'profile_map_painter.dart';

/// Title pair and bilingual chapters of one help guide.
typedef _Guide = (String, String, List<(String, String, String, String)>);

/// FR-GEN-001/002, FR-AUTH-001/002/003/005/009/010: general onboarding screens.
/// Inputs and authentication remain explicitly simulated while in Demo mode.
class GeneralScreen extends StatefulWidget {
  const GeneralScreen({
    super.key,
    required this.screenId,
    required this.onLocaleChanged,
    required this.onThemeChanged,
    required this.themeMode,
    required this.onLargeSimpleChanged,
    required this.largeSimpleMode,
    this.state = 'success',
    this.topic = 'don',
  });

  final String screenId;
  final ValueChanged<String> onLocaleChanged;
  final ValueChanged<ThemeMode> onThemeChanged;
  final ThemeMode themeMode;
  final ValueChanged<bool> onLargeSimpleChanged;
  final bool largeSimpleMode;
  final String state;
  final String topic;

  @override
  State<GeneralScreen> createState() => _GeneralScreenState();
}

class _GeneralScreenState extends State<GeneralScreen> {
  int _slide = 0;
  String _language = 'en';
  String? _selectedRole;
  bool _didRestoreRole = false;
  bool _didRestoreReport = false;
  bool _didCheckConnectivity = false;
  bool _didCheckPermissions = false;
  bool _permissionBusy = false;
  PermissionOutcome? _notificationOutcome;
  LocationOutcome? _locationOutcome;
  bool _checkingConnectivity = false;
  String _phone = '';
  String _otp = '';
  String? _phoneError;
  String? _otpError;

  bool get _isUrdu => _language == 'ur';
  String _copy(String en, String ur) => _isUrdu ? ur : en;

  String get _sentTo => ltrIsolate('+92 ${_phone.trim()}');
  late final PageController _onboardingController = PageController();
  late final ScrollController _consentController = ScrollController();
  bool _consentAtEnd = false;
  bool _consentUpdateScheduled = false;
  double _consentProgress = 0;
  bool _notificationsEnabled = false;
  bool _areaLocationEnabled = false;
  bool _liveLocationEnabled = false;
  String _inboxFilter = 'all';
  final TextEditingController _profileNameController = TextEditingController();
  final TextEditingController _profileBirthYearController =
      TextEditingController();
  final TextEditingController _profileWeightController =
      TextEditingController();
  final TextEditingController _profileAreaController = TextEditingController();
  final TextEditingController _profileEmailController = TextEditingController();
  Map<String, Object?> _savedProfile = <String, Object?>{};
  String _birthMonth = '06';
  String _birthYear = '1990';
  String _profileGender = 'Not set';
  bool _didRestoreEditableProfile = false;
  bool _profileNameInvalid = false;
  bool _profileWeightInvalid = false;
  bool _profileAreaInvalid = false;
  bool _profileEmailInvalid = false;
  bool _profileYearInvalid = false;
  final GlobalKey _profileFormKey = GlobalKey();
  final GlobalKey _settingsAlertsKey = GlobalKey();
  final GlobalKey _settingsPrivacyKey = GlobalKey();
  final GlobalKey _settingsDataKey = GlobalKey();
  final GlobalKey _settingsAccessibilityKey = GlobalKey();
  final TextEditingController _helpSearchController = TextEditingController();
  final TextEditingController _reportDescriptionController =
      TextEditingController();
  String _helpQuery = '';
  String _reportCategory = 'bug';
  bool _reportSubmitted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (!_didCheckPermissions &&
        (widget.screenId == 'G-09' || widget.screenId == 'G-10')) {
      _didCheckPermissions = true;
      unawaited(_checkPermissionState());
    }
    if (!_didRestoreRole && store.isLoaded) {
      _didRestoreRole = true;
      final savedRole = store.stringValue('role');
      if (const {'donor', 'requester', 'both'}.contains(savedRole)) {
        _selectedRole = savedRole;
      }
      _notificationsEnabled = store.boolValue('notificationsEnabled');
      _areaLocationEnabled = store.boolValue('approximateLocation');
      _liveLocationEnabled = store.boolValue('liveLocationConsent');
    }
    if (!_didRestoreEditableProfile &&
        store.isLoaded &&
        widget.screenId == 'G-13') {
      _didRestoreEditableProfile = true;
      _savedProfile = store.mapValue('profile');
      _profileNameController.text = _savedProfile['name'] as String? ?? '';
      _birthMonth = _savedProfile['birthMonth'] as String? ?? '06';
      _birthYear = _savedProfile['birthYear'] as String? ?? '1990';
      _profileBirthYearController.text = _birthYear;
      _profileGender = _savedProfile['gender'] as String? ?? 'Not set';
      _profileWeightController.text =
          _savedProfile['weightKg']?.toString() ?? '';
      _profileAreaController.text = _savedProfile['cityArea'] as String? ?? '';
      _profileEmailController.text = _savedProfile['email'] as String? ?? '';
    }
    if (!_didRestoreReport && store.isLoaded) {
      _didRestoreReport = true;
      final draft = store.mapValue('reportDraft');
      _reportCategory = draft['category'] as String? ?? 'bug';
      _reportDescriptionController.text = draft['description'] as String? ?? '';
      _reportSubmitted = draft['submitted'] as bool? ?? false;
    }
    if (widget.screenId == 'G-22' && !_didCheckConnectivity && store.isLoaded) {
      _didCheckConnectivity = true;
      unawaited(_refreshConnectivity());
    }
  }

  @override
  void dispose() {
    _onboardingController.dispose();
    _consentController.dispose();
    _profileNameController.dispose();
    _profileBirthYearController.dispose();
    _profileWeightController.dispose();
    _profileAreaController.dispose();
    _profileEmailController.dispose();
    _helpSearchController.dispose();
    _reportDescriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final currentLocale = Localizations.localeOf(context).languageCode;
    if (currentLocale == 'en' || currentLocale == 'ur') {
      _language = currentLocale;
    }
    if (widget.screenId == 'G-22') return _systemStatesScreen();
    final profileVariant =
        widget.screenId == 'G-13' &&
        const {
          'requester',
          'conflict',
          'bloodGroupPending',
          'phonePending',
        }.contains(widget.state);
    final settingsVariant =
        widget.screenId == 'G-14' &&
        const {
          'permissionDenied',
          'availabilityOff',
          'exportPending',
          'deletionPending',
        }.contains(widget.state);
    if (widget.state != 'success' && !profileVariant && !settingsVariant) {
      return _stateScaffold();
    }
    return switch (widget.screenId) {
      'G-02' => _languageScreen(),
      'G-03' => _onboardingScreen(),
      'G-04' => _welcomeScreen(),
      'G-05' => _phoneScreen(),
      'G-06' => _otpScreen(),
      'G-07' => _roleChoiceScreen(),
      'G-08' => _consentScreen(),
      'G-09' => _notificationPrimerScreen(),
      'G-10' => _locationPrimerScreen(),
      'G-11' => _inboxScreen(),
      'G-12' => _profileHubScreen(),
      'G-13' => _editProfileScreen(),
      'G-14' => _settingsScreen(),
      'G-15' => _languageThemeScreen(),
      'G-16' => _privacyDataScreen(),
      'G-17' => _helpCentreScreen(),
      'G-18' => _guideDetailScreen(),
      'G-19' => _reportProblemScreen(),
      'G-20' => _myReportsScreen(),
      'G-21' => _updateRequiredScreen(),
      'G-22' => _systemStatesScreen(),
      _ => _unavailableScreen(),
    };
  }

  Widget _stateScaffold() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          switch (widget.state) {
            'sessionExpired' => _accessState(
              Icons.lock_clock_outlined,
              _copy('Your session ended', 'آپ کا سیشن ختم ہو گیا'),
              _copy(
                'Sign in again to continue. No unsaved sample changes were '
                    'sent.',
                'جاری رکھنے کے لیے دوبارہ سائن اِن کریں۔ کوئی غیر محفوظ نمونہ '
                    'تبدیلی نہیں بھیجی گئی۔',
              ),
              _copy('Sign in again', 'دوبارہ سائن اِن کریں'),
              'G-05',
            ),
            'accountSuspended' => _accessState(
              Icons.pause_circle_outline,
              _copy(
                'Account access is paused',
                'اکاؤنٹ تک رسائی عارضی طور پر رکی ہے',
              ),
              _copy(
                'This is a sample account state in Demo. Open Help if you '
                    'need guidance.',
                'یہ ڈیمو میں اکاؤنٹ کی نمونہ حالت ہے۔ رہنمائی کے لیے مدد '
                    'کھولیں۔',
              ),
              _copy('Open Help', 'مدد کھولیں'),
              'G-17',
            ),
            'accountUnderReview' => _accessState(
              Icons.hourglass_top,
              _copy('Account review is pending', 'اکاؤنٹ کا جائزہ باقی ہے'),
              _copy(
                'This sample account cannot continue until the review step is '
                    'complete. Demo does not create a real case.',
                'جائزہ مکمل ہونے تک یہ نمونہ اکاؤنٹ آگے نہیں بڑھ سکتا۔ ڈیمو '
                    'حقیقی کیس نہیں بناتا۔',
              ),
              _copy('Open Help', 'مدد کھولیں'),
              'G-17',
            ),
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
        ],
      ),
    ),
  );

  Widget _accessState(
    IconData icon,
    String title,
    String message,
    String actionLabel,
    String destination,
  ) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _heroMark(icon, title, size: 132),
      const SizedBox(height: LLSpacing.cardGap),
      Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall,
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: LLSpacing.unit),
      Text(message, textAlign: TextAlign.center),
      const SizedBox(height: LLSpacing.cardGap),
      _continueButton(
        label: actionLabel,
        onPressed: () => context.go(LLRoutePaths.mobileScreen(destination)),
      ),
    ],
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
    'G-08' => _copy('Terms and privacy', 'شرائط اور رازداری'),
    'G-09' => _copy('Stay informed', 'باخبر رہیں'),
    'G-10' => _copy('Choose location access', 'مقام تک رسائی منتخب کریں'),
    'G-11' => _copy('Inbox', 'ان باکس'),
    'G-12' => _copy('Profile', 'پروفائل'),
    'G-13' => _copy('Edit profile', 'پروفائل میں ترمیم'),
    'G-14' => _copy('Settings', 'ترتیبات'),
    'G-15' => _copy('Language and theme', 'زبان اور تھیم'),
    'G-16' => _copy('Privacy and data', 'رازداری اور ڈیٹا'),
    'G-17' => _copy('Help centre', 'مدد مرکز'),
    'G-18' => _copy('Guide', 'رہنما'),
    'G-19' => _copy('Report a problem', 'مسئلے کی اطلاع دیں'),
    'G-20' => _copy('My reports', 'میری رپورٹس'),
    'G-21' => _copy('Update required', 'اپ ڈیٹ ضروری ہے'),
    'G-22' => _copy('System status', 'سسٹم کی حالت'),
    _ => _copy('LifeLink', 'لائف لنک'),
  };

  Widget _languageScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _languageHero(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                18,
                LLSpacing.screen,
                16,
              ),
              children: [
                Text(
                  _copy('Choose a language', 'زبان منتخب کریں'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _languageCard(
                  'en',
                  'English',
                  'LifeLink · Connecting Humanity. Saving Lives.',
                ),
                const SizedBox(height: 12),
                _languageCard(
                  'ur',
                  'اردو',
                  'لائف لنک · انسانیت کو جوڑیں، زندگیاں بچائیں',
                ),
                const SizedBox(height: 16),
                Directionality(
                  textDirection: _isUrdu
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  child: LLGlassCard(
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
                              'Preview: the layout mirrors when Urdu is '
                                  'selected.',
                              'پیش نظارہ: اردو منتخب کرنے پر ترتیب دائیں سے '
                                  'بائیں ہو جاتی ہے۔',
                            ),
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_rounded,
                          textDirection: _isUrdu
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          color: LLColors.lifeRed,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  _copy(
                    'You can change this later in Language and theme.',
                    'آپ اسے بعد میں زبان اور تھیم میں تبدیل کر سکتے ہیں۔',
                  ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              LLSpacing.screen,
              8,
              LLSpacing.screen,
              12,
            ),
            child: _continueButton(
              onPressed: () => context.go(LLRoutePaths.mobileScreen('G-03')),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _languageHero() {
    final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.5;
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.deepShadow],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(LLRadii.sheetTop),
        ),
        boxShadow: [
          BoxShadow(
            color: LLColors.redGlowShadow,
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          LLSpacing.screen,
          16,
          LLSpacing.screen,
          24,
        ),
        child: largeText
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 72,
                    height: 96,
                    child: _continuityDrop(progress: _isUrdu ? .58 : .32),
                  ),
                  const SizedBox(height: 12),
                  _authHeaderCopy(
                    _copy('Choose your language', 'اپنی زبان منتخب کریں'),
                    _copy(
                      'English or Urdu. Change it any time.',
                      'انگریزی یا اردو۔ اسے کسی بھی وقت تبدیل کریں۔',
                    ),
                  ),
                ],
              )
            : Row(
                children: [
                  SizedBox(
                    width: 86,
                    height: 116,
                    child: _continuityDrop(progress: _isUrdu ? .58 : .32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _authHeaderCopy(
                      _copy('Choose your language', 'اپنی زبان منتخب کریں'),
                      _copy(
                        'English or Urdu. Change it any time.',
                        'انگریزی یا اردو۔ اسے کسی بھی وقت تبدیل کریں۔',
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _languageCard(String code, String label, String preview) {
    final selected = _language == code;
    return Semantics(
      button: true,
      selected: selected,
      label: '$label${selected ? ', selected' : ''}',
      child: LLGlassCard(
        child: InkWell(
          borderRadius: BorderRadius.circular(LLRadii.card),
          onTap: () {
            setState(() => _language = code);
            widget.onLocaleChanged(code);
          },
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
      ('One drop.\nTwo lives.', 'ایک قطرہ۔\nدو زندگیاں۔'),
      ('Help is closer\nthan you think.', 'مدد آپ کے\nقریب ہے۔'),
      ('Your blood.\nTheir tomorrow.', 'آپ کا خون۔\nان کا کل۔'),
    ];
    const descriptions = [
      (
        'Every donation connects a donor with someone who needs blood.',
        'ہر عطیہ دینے والے کو خون کے ضرورت مند سے جوڑتا ہے۔',
      ),
      (
        'See nearby blood banks and eligible donors on a map.',
        'قریبی بلڈ بینک اور اہل عطیہ دہندگان نقشے پر دیکھیں۔',
      ),
      (
        'Requests are checked. The centre makes the final screening.',
        'درخواستوں کی جانچ ہوتی ہے۔ حتمی اسکریننگ مرکز پر ہوتی ہے۔',
      ),
    ];
    final darkScene = _slide != 1;
    final largeText = MediaQuery.textScalerOf(context).scale(1) >= 1.5;
    final foreground = darkScene ? LLColors.pureWhite : LLColors.deepShadow;
    final reducedMotion = LLMotionPreferences.shouldDisableAnimations(context);
    // The design header sits 52 px from the frame top on every device.
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTop = (52 - topInset).clamp(8.0, 52.0);
    return Scaffold(
      backgroundColor: darkScene ? LLColors.deepShadow : LLColors.pearlMist,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: darkScene
              ? const RadialGradient(
                  center: Alignment(0, -.55),
                  radius: 1.25,
                  colors: [LLColors.deepCrimson, LLColors.deepShadow],
                )
              : const RadialGradient(
                  center: Alignment(0, -.55),
                  radius: 1.2,
                  colors: [LLColors.pureWhite, LLColors.pearlMist],
                ),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(
                  LLSpacing.screen,
                  headerTop,
                  LLSpacing.screen,
                  4,
                ),
                child: largeText
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _onboardingWordmark(foreground),
                          Row(
                            children: [
                              _onboardingCounter(foreground),
                              const Spacer(),
                              _onboardingSkip(foreground),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          _onboardingWordmark(foreground),
                          const Spacer(),
                          _onboardingCounter(foreground),
                          _onboardingSkip(foreground),
                        ],
                      ),
              ),
              Expanded(
                child: PageView.builder(
                  itemCount: titles.length,
                  controller: _onboardingController,
                  onPageChanged: (value) => setState(() => _slide = value),
                  itemBuilder: (context, index) {
                    final isDark = index != 1;
                    final color = isDark
                        ? LLColors.pureWhite
                        : LLColors.deepShadow;
                    return LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: constraints.maxHeight,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _onboardingIllustration(
                                index,
                                height: largeText
                                    ? 190
                                    : switch (index) {
                                        0 => 360.0,
                                        1 => 350.0,
                                        _ => 262.0,
                                      },
                              ),
                              const SizedBox(height: 24),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                ),
                                child: Text(
                                  _isUrdu ? titles[index].$2 : titles[index].$1,
                                  textAlign: TextAlign.center,
                                  textScaler: TextScaler.linear(
                                    MediaQuery.textScalerOf(context)
                                        .scale(1)
                                        .clamp(.85, _isUrdu ? 1.3 : 1.2),
                                  ),
                                  style: TextStyle(
                                    color: color,
                                    fontSize: _isUrdu ? 28 : 36,
                                    fontWeight: FontWeight.w800,
                                    height: _isUrdu ? 2 : 38 / 36,
                                    letterSpacing: _isUrdu ? 0 : -1.26,
                                  ),
                                ),
                              ),
                              SizedBox(height: index == 2 ? 10 : 12),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 30,
                                ),
                                child: Text(
                                  _isUrdu
                                      ? descriptions[index].$2
                                      : descriptions[index].$1,
                                  textAlign: TextAlign.center,
                                  textScaler: TextScaler.linear(
                                    MediaQuery.textScalerOf(context)
                                        .scale(1)
                                        .clamp(1, 1.35),
                                  ),
                                  style: TextStyle(
                                    color: color.withValues(
                                      alpha: isDark ? .85 : .78,
                                    ),
                                    fontSize: index == 2 ? 15 : 16,
                                    fontWeight: FontWeight.w500,
                                    height: index == 2
                                        ? 22 / 15
                                        : (_isUrdu ? 1.9 : 1.5),
                                  ),
                                ),
                              ),
                              if (index == 2) ...[
                                const SizedBox(height: 18),
                                _onboardingSteps(color),
                                const SizedBox(height: 14),
                                _onboardingChips(),
                                const SizedBox(height: 12),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 30,
                                  ),
                                  child: Text(
                                    _copy(
                                      'Free and voluntary. '
                                          'Staff verify every request.',
                                      'مفت اور رضاکارانہ۔ عملہ ہر '
                                          'درخواست کی تصدیق کرتا ہے۔',
                                    ),
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: color.withValues(alpha: .85),
                                      fontSize: 13,
                                      height: 18 / 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                TextButton.icon(
                                  onPressed: _showSafetyNote,
                                  icon: const Icon(
                                    Icons.shield_outlined,
                                    size: 18,
                                  ),
                                  label: Text(
                                    _copy(
                                      'Medical safety information',
                                      'طبی حفاظت کی معلومات',
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  style: TextButton.styleFrom(
                                    foregroundColor: color,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  LLSpacing.screen,
                  6,
                  LLSpacing.screen,
                  24,
                ),
                child: Column(
                  children: [
                    Semantics(
                      label: _copy(
                        'Step ${_slide + 1} of 3',
                        'تین میں سے مرحلہ ${_slide + 1}',
                      ),
                      child: EcgProgress(
                        fraction: (_slide + 1) / 3,
                        fillColor: darkScene
                            ? LLColors.pureWhite
                            : LLColors.lifeRed,
                        trackColor: foreground.withValues(
                          alpha: darkScene ? .22 : .15,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 56),
                        child: _continueButton(
                          label: _slide == 2
                              ? _copy('Get started', 'شروع کریں')
                              : _copy('Next', 'اگلا'),
                          borderRadius: 28,
                          expanded: true,
                          onPressed: () {
                            if (_slide < 2) {
                              if (reducedMotion) {
                                _onboardingController.jumpToPage(_slide + 1);
                              } else {
                                _onboardingController.animateToPage(
                                  _slide + 1,
                                  duration: LLMotion.base,
                                  curve: LLMotion.standard,
                                );
                              }
                            } else {
                              context.go(LLRoutePaths.mobileScreen('G-04'));
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 24,
                      child: _slide == 1
                          ? Text(
                              _copy(
                                'Stylized scene · sample data',
                                'تصوری منظر · نمونہ ڈیٹا',
                              ),
                              style: TextStyle(
                                color: foreground.withValues(alpha: .7),
                                fontSize: 13,
                                height: 18 / 13,
                              ),
                            )
                          : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _onboardingCounter(Color foreground) => Directionality(
    textDirection: TextDirection.ltr,
    child: Text(
      '${_slide + 1} / 3',
      style: TextStyle(
        color: foreground.withValues(alpha: .75),
        fontSize: 13,
        fontWeight: FontWeight.w700,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
    ),
  );

  Widget _onboardingSkip(Color foreground) => TextButton(
    onPressed: () => context.go(LLRoutePaths.mobileScreen('G-04')),
    style: TextButton.styleFrom(
      foregroundColor: foreground,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 8),
    ),
    child: Text(
      _copy('Skip', 'چھوڑیں'),
      style: TextStyle(
        color: foreground.withValues(alpha: .85),
        fontSize: 14,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Widget _onboardingWordmark(Color foreground) {
    final onDark = foreground == LLColors.pureWhite;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        LifeLinkLogoMark(
          fill: onDark ? LLColors.pureWhite : LLColors.lifeRed,
          pulse: onDark ? LLColors.lifeRed : LLColors.pureWhite,
        ),
        const SizedBox(width: 10),
        Text(
          'LifeLink',
          style: TextStyle(
            color: foreground,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -.36,
          ),
        ),
      ],
    );
  }

  /// Slide 3 journey rail from the design: Get alerted, Give, Get thanked.
  Widget _onboardingSteps(Color color) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    Widget step(String icon, String label, bool filled) => Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: filled ? LLColors.lifeRed : Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: filled ? LLColors.lifeRed : color.withValues(alpha: .53),
              width: 1.5,
            ),
          ),
          child: Center(
            child: LLVectorIcon(
              icon,
              color: filled ? LLColors.pureWhite : color,
              size: 18,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: color.withValues(alpha: .95),
            fontSize: 13,
            height: 16 / 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
    Widget arrow() => Padding(
      padding: const EdgeInsets.only(bottom: 22),
      child: Transform.scale(
        scaleX: rtl ? -1 : 1,
        child: LLVectorIcon(
          'chev',
          color: color.withValues(alpha: .6),
          size: 18,
        ),
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: step('bell', _copy('Get alerted', 'الرٹ حاصل کریں'), false),
        ),
        arrow(),
        Expanded(child: step('drop', _copy('Give', 'عطیہ کریں'), true)),
        arrow(),
        Expanded(
          child: step('heart', _copy('Get thanked', 'شکریہ حاصل کریں'), false),
        ),
      ],
    );
  }

  /// Slide 3 glass chips from the design: Eligibility, Nearby, Thank-you.
  Widget _onboardingChips() {
    Widget chip(String icon, String label, double maxWidth) => Container(
      constraints: BoxConstraints(minHeight: 30, maxWidth: maxWidth),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: LLColors.pureWhite.withValues(alpha: .12),
        border: Border.all(color: LLColors.pureWhite.withValues(alpha: .33)),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          LLVectorIcon(
            icon,
            color: LLColors.pureWhite,
            size: 14,
            strokeWidth: 2.2,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LLColors.pureWhite,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => Wrap(
        alignment: WrapAlignment.center,
        spacing: 6,
        runSpacing: 6,
        children: [
          chip('shd', _copy('Eligibility', 'اہلیت'), constraints.maxWidth),
          chip(
            'pin',
            _copy('Nearby requests', 'قریبی درخواستیں'),
            constraints.maxWidth,
          ),
          chip('heart', _copy('Thank-you', 'شکریہ'), constraints.maxWidth),
        ],
      ),
    );
  }

  Widget _onboardingIllustration(int index, {required double height}) =>
      SizedBox(
        height: height,
        child: switch (index) {
          0 => const RouteOnboardingArt(),
          1 => const MapOnboardingArt(),
          _ => const DropOnboardingArt(),
        },
      );

  Widget _welcomeScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _welcomeHero(),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                18,
                LLSpacing.screen,
                24,
              ),
              children: [
                _demoNotice(),
                const SizedBox(height: 16),
                _continueButton(
                  label: _copy(
                    'Continue with phone number',
                    'فون نمبر کے ساتھ جاری رکھیں',
                  ),
                  icon: Icons.phone_android,
                  onPressed: () =>
                      context.go(LLRoutePaths.mobileScreen('G-05')),
                ),
                const SizedBox(height: 10),
                LLButton(
                  label: _copy('Explore as guest', 'مہمان کے طور پر دیکھیں'),
                  variant: LLButtonVariant.outline,
                  icon: Icons.explore_outlined,
                  onPressed: () =>
                      context.go(LLRoutePaths.mobileScreen('G-17')),
                ),
                const SizedBox(height: 18),
                Text(
                  _copy(
                    'Try a labelled Demo journey',
                    'لیبل شدہ ڈیمو سفر آزمائیں',
                  ),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 10),
                LLButton(
                  label: _copy(
                    'Donor · Demo · sample data',
                    'عطیہ دہندہ · ڈیمو · نمونہ ڈیٹا',
                  ),
                  variant: LLButtonVariant.outline,
                  icon: Icons.bloodtype_outlined,
                  onPressed: () => _enterDemoRole('donor'),
                ),
                const SizedBox(height: 8),
                LLButton(
                  label: _copy(
                    'Requester · Demo · sample data',
                    'درخواست گزار · ڈیمو · نمونہ ڈیٹا',
                  ),
                  variant: LLButtonVariant.outline,
                  icon: Icons.volunteer_activism_outlined,
                  onPressed: () => _enterDemoRole('requester'),
                ),
                const SizedBox(height: 14),
                LLGlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _copy(
                          'Explore without signing in',
                          'سائن اِن کے بغیر دیکھیں',
                        ),
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          TextButton.icon(
                            onPressed: () =>
                                context.go(LLRoutePaths.mobileScreen('G-17')),
                            icon: const Icon(Icons.help_outline),
                            label: Text(_copy('Read help', 'مدد پڑھیں')),
                          ),
                          TextButton.icon(
                            onPressed: _showEligibilityOverview,
                            icon: const Icon(Icons.fact_check_outlined),
                            label: Text(
                              _copy(
                                'Eligibility information',
                                'اہلیت کی معلومات',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                LLBanner(
                  message: _copy(
                    'Demo · Sample data. No aggregate counts are shown here; '
                        'Live mode reads real public aggregate counts.',
                    'ڈیمو · نمونہ ڈیٹا۔ یہاں مجموعی تعداد نہیں دکھائی جاتی؛ '
                        'لائیو موڈ حقیقی عوامی مجموعی اعداد پڑھے گا۔',
                  ),
                  kind: LLBannerKind.info,
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _welcomeHero() {
    final reducedMotion = LLMotionPreferences.shouldDisableAnimations(context);
    final drop = reducedMotion
        ? _continuityDrop(progress: .72)
        : TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: .72),
            duration: LLMotion.hero,
            curve: LLMotion.decelerate,
            builder: (context, value, child) =>
                _continuityDrop(progress: value),
          );
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.deepShadow],
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(LLRadii.sheetTop),
        ),
        boxShadow: [
          BoxShadow(
            color: LLColors.redGlowShadow,
            blurRadius: 22,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          LLSpacing.screen,
          18,
          LLSpacing.screen,
          22,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'LifeLink',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: LLColors.redTint50,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                SizedBox(width: 86, height: 116, child: drop),
                const SizedBox(width: 16),
                Expanded(
                  child: _authHeaderCopy(
                    _copy(
                      'Connect people who need blood with donors and '
                          'participating centres.',
                      'خون کے ضرورت مند افراد کو عطیہ دہندگان اور '
                          'شریک مراکز سے جوڑیں۔',
                    ),
                    null,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showEligibilityOverview() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_copy('Eligibility information', 'اہلیت کی معلومات')),
      content: Text(
        _copy(
          'LifeLink does not determine medical fitness. Final '
              'screening takes place at the centre. Eligibility '
              'thresholds are not configured in this Demo.',
          'LifeLink طبی اہلیت کا فیصلہ نہیں کرتا۔ حتمی جانچ مرکز پر '
              'ہوتی ہے۔ اس ڈیمو میں اہلیت کی حدیں ترتیب نہیں دی گئیں۔',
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

  void _enterDemoRole(String role) {
    _saveRole(role);
    context.go(
      role == 'donor'
          ? LLRoutePaths.donorJourney('D-06')
          : LLRoutePaths.mobileScreen('R-01'),
    );
  }

  Widget _roleChoiceScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _authHeader(
            step: _copy('Step 3 of 4', 'مرحلہ 3 از 4'),
            title: _copy(
              'How do you want to help?',
              'آپ کس طرح مدد کرنا چاہیں گے؟',
            ),
            progress: .75,
            backTo: 'G-06',
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final largeText =
                    MediaQuery.textScalerOf(context).scale(1) > 1.5;
                final horizontal = constraints.maxWidth >= 520 && !largeText;
                final roles = Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _roleChoiceTile('donor')),
                    const SizedBox(width: 12),
                    Expanded(child: _roleChoiceTile('requester')),
                  ],
                );
                return ListView(
                  padding: const EdgeInsets.fromLTRB(
                    LLSpacing.screen,
                    22,
                    LLSpacing.screen,
                    14,
                  ),
                  children: [
                    _demoNotice(),
                    const SizedBox(height: 16),
                    if (largeText) ...[
                      SizedBox(height: 500, child: _roleChoiceTile('donor')),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 500,
                        child: _roleChoiceTile('requester'),
                      ),
                    ] else if (horizontal)
                      SizedBox(height: 390, child: roles)
                    else
                      SizedBox(height: 390, child: roles),
                    const SizedBox(height: 12),
                    Semantics(
                      inMutuallyExclusiveGroup: true,
                      button: true,
                      selected: _selectedRole == 'both',
                      label: _copy(
                        'Both donor and requester',
                        'عطیہ دہندہ اور درخواست گزار دونوں',
                      ),
                      child: OutlinedButton.icon(
                        onPressed: () => setState(() {
                          _selectedRole = 'both';
                          _saveRole('both');
                        }),
                        icon: const Icon(Icons.people_alt_outlined),
                        label: Text(_copy('Both', 'دونوں')),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(54),
                          backgroundColor: _selectedRole == 'both'
                              ? LLColors.redTint25
                              : Theme.of(context).colorScheme.surface,
                          side: BorderSide(
                            color: _selectedRole == 'both'
                                ? LLColors.lifeRed
                                : Theme.of(context).colorScheme.outline,
                            width: _selectedRole == 'both' ? 2 : 1,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _copy(
                        'You can change this later in your profile',
                        'آپ اسے بعد میں اپنے پروفائل میں تبدیل کر سکتے ہیں',
                      ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              LLSpacing.screen,
              8,
              LLSpacing.screen,
              12,
            ),
            child: LLButton(
              label: _copy('Continue', 'جاری رکھیں'),
              onPressed: _selectedRole == null
                  ? null
                  : () {
                      _saveRole(_selectedRole!);
                      context.go(LLRoutePaths.mobileScreen('G-08'));
                    },
            ),
          ),
        ],
      ),
    ),
  );

  Widget _roleChoiceTile(String role) {
    final donor = role == 'donor';
    final selected = _selectedRole == role;
    final title = donor
        ? _copy('I want to donate', 'میں عطیہ دینا چاہتا ہوں')
        : _copy('I need blood', 'مجھے خون درکار ہے');
    final detail = donor
        ? _copy(
            'Get alerts when someone nearby needs your group.',
            'جب قریب کسی کو آپ کے گروپ کی ضرورت ہو تو اطلاع پائیں۔',
          )
        : _copy(
            'Ask nearby donors and participating centres for help.',
            'قریبی عطیہ دہندگان اور شریک مراکز سے مدد مانگیں۔',
          );
    return Semantics(
      inMutuallyExclusiveGroup: true,
      button: true,
      selected: selected,
      label: '$title. $detail',
      child: Material(
        color: selected
            ? LLColors.deepCrimson
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(LLRadii.card),
        child: InkWell(
          borderRadius: BorderRadius.circular(LLRadii.card),
          onTap: () => setState(() {
            _selectedRole = role;
            _saveRole(role);
          }),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(LLRadii.card),
              border: Border.all(
                color: selected
                    ? LLColors.lifeRed
                    : Theme.of(context).colorScheme.outline,
                width: selected ? 2 : 1,
              ),
              gradient: selected
                  ? const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [LLColors.lifeRed, LLColors.deepCrimson],
                    )
                  : null,
              boxShadow: selected
                  ? const [
                      BoxShadow(
                        color: LLColors.redGlowShadow,
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Icon(
                    selected ? Icons.check_circle : Icons.circle_outlined,
                    color: selected ? LLColors.pureWhite : LLColors.lifeRed,
                  ),
                ),
                const Spacer(),
                _personMedallion(donor: donor, selected: selected),
                const SizedBox(height: 14),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: selected ? LLColors.pureWhite : null,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  detail,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: selected
                        ? LLColors.pureWhite.withValues(alpha: .92)
                        : null,
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _personMedallion({required bool donor, required bool selected}) =>
      SizedBox(
        width: 112,
        height: 128,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              bottom: 8,
              child: Container(
                width: 92,
                height: 16,
                decoration: BoxDecoration(
                  color: (selected ? LLColors.pureWhite : LLColors.deepCrimson)
                      .withValues(alpha: .18),
                  borderRadius: BorderRadius.circular(LLRadii.pill),
                ),
              ),
            ),
            Positioned(
              top: 2,
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      LLColors.pureWhite,
                      if (selected) LLColors.redTint50 else LLColors.redTint25,
                    ],
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: LLColors.redGlowShadow,
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 18,
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(42),
                    bottom: Radius.circular(20),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: selected
                        ? [LLColors.redTint50, LLColors.deepCrimson]
                        : [LLColors.lifeRed, LLColors.deepCrimson],
                  ),
                ),
                child: Icon(
                  donor ? Icons.water_drop_outlined : Icons.favorite,
                  color: LLColors.pureWhite,
                  size: 24,
                ),
              ),
            ),
          ],
        ),
      );

  void _saveRole(String role) {
    final store = DemoStoreScope.of(context);
    final profile = store.mapValue('profile')
      ..['donorRole'] = role != 'requester';
    store
      ..setValue('role', role)
      ..setMapValue('profile', profile);
  }

  Widget _consentScreen() => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          Batch3BHero(
            kind: Batch3BHeroKind.shield,
            height: 392,
            artTop: 206,
            onBack: () => context.go(LLRoutePaths.mobileScreen('G-07')),
            title: _copy('Before you start', 'شروع کرنے سے پہلے'),
            subtitle: _copy(
              'Read each card to unlock the button',
              'بٹن کھولنے کے لیے ہر کارڈ پڑھیں',
            ),
            readProgress: _consentProgress,
          ),
          Expanded(
            child: NotificationListener<ScrollNotification>(
              onNotification: (notification) {
                if (notification.metrics.axis == Axis.vertical &&
                    !_consentUpdateScheduled) {
                  _consentUpdateScheduled = true;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    _consentUpdateScheduled = false;
                    if (!mounted || !_consentController.hasClients) return;
                    final position = _consentController.position;
                    final extent = position.maxScrollExtent;
                    final progress = extent <= 0
                        ? 1.0
                        : (position.pixels / extent).clamp(0.0, 1.0);
                    final reachedEnd = position.pixels >= extent - 8;
                    if (reachedEnd != _consentAtEnd ||
                        (progress - _consentProgress).abs() > .01) {
                      setState(() {
                        _consentAtEnd = reachedEnd;
                        _consentProgress = progress;
                      });
                    }
                  });
                }
                return false;
              },
              child: ListView(
                controller: _consentController,
                padding: const EdgeInsets.all(LLSpacing.screen),
                children: [
                  _consentSummaryCard(
                    Icons.phone_android,
                    _copy(
                      'How LifeLink uses your data',
                      'LifeLink آپ کا ڈیٹا کیسے استعمال کرتا ہے',
                    ),
                    _copy(
                      'We use your number to verify you and your area to '
                          'find nearby requests. Your details are shared only '
                          'after you accept a request.',
                      'ہم آپ کا نمبر تصدیق اور آپ کا علاقہ قریبی درخواستیں '
                          'تلاش کرنے کے لیے استعمال کرتے ہیں۔ تفصیلات صرف '
                          'درخواست قبول کرنے کے بعد شیئر ہوتی ہیں۔',
                    ),
                  ),
                  const SizedBox(height: 10),
                  _consentSummaryCard(
                    Icons.tune,
                    _copy('Your choices', 'آپ کے اختیارات'),
                    _copy(
                      'You can pause alerts, turn off location, and export '
                          'or delete your data in Settings at any time.',
                      'آپ کسی بھی وقت ترتیبات میں الرٹس روک سکتے ہیں، مقام '
                          'بند کر سکتے ہیں، اور اپنا ڈیٹا برآمد یا '
                          'حذف کر سکتے ہیں۔',
                    ),
                  ),
                  const SizedBox(height: 10),
                  _consentSummaryCard(
                    Icons.health_and_safety_outlined,
                    _copy('Medical disclaimer', 'طبی دستبرداری'),
                    _copy(
                      'LifeLink helps coordinate donors. It does not give '
                          'medical advice. Final screening is done at '
                          'the centre.',
                      'LifeLink عطیہ دہندگان کو مربوط کرتا ہے۔ یہ طبی مشورہ '
                          'نہیں دیتا۔ حتمی اسکریننگ مرکز پر ہوتی ہے۔',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    children: [
                      TextButton.icon(
                        onPressed: _showPolicyConfiguration,
                        icon: const Icon(Icons.open_in_new),
                        label: Text(
                          _copy('Read the full Terms', 'مکمل شرائط پڑھیں'),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: _showPolicyConfiguration,
                        icon: const Icon(Icons.open_in_new),
                        label: Text(
                          _copy(
                            'Read the Privacy Policy',
                            'پرائیویسی پالیسی پڑھیں',
                          ),
                        ),
                      ),
                    ],
                  ),
                  Text(
                    _copy(
                      'Sample policy summary · legal '
                          'review pending',
                      'نمونہ پالیسی خلاصہ · قانونی '
                          'جائزہ باقی ہے',
                    ),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  LLSpacing.screen,
                  4,
                  LLSpacing.screen,
                  LLSpacing.screen,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      _consentAtEnd
                          ? _copy(
                              'All read. You can continue.',
                              'سب پڑھ لیا۔ آپ جاری رکھ سکتے ہیں۔',
                            )
                          : _copy(
                              'Keep reading to unlock · '
                                  '${(_consentProgress * 100).round()}%',
                              'کھولنے کے لیے پڑھتے رہیں · '
                                  '${(_consentProgress * 100).round()}%',
                            ),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                    const SizedBox(height: 8),
                    LLCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: LLColors.lifeRed,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _copy(
                                'Important: LifeLink helps coordinate donors. '
                                    'It does not '
                                    'give medical advice. Final screening is '
                                    'done at the centre.',
                                'اہم: LifeLink عطیہ دہندگان کو مربوط کرتا ہے۔ '
                                    'یہ طبی مشورہ نہیں دیتا۔ حتمی اسکریننگ '
                                    'مرکز پر ہوتی ہے۔',
                              ),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    LLButton(
                      label: _copy(
                        'I agree and continue',
                        'میں متفق ہوں اور جاری رکھیں',
                      ),
                      onPressed: _consentAtEnd
                          ? () {
                              DemoStoreScope.of(
                                context,
                              ).setValue('termsAccepted', true);
                              context.go(LLRoutePaths.mobileScreen('G-09'));
                            }
                          : null,
                    ),
                    TextButton(
                      onPressed: () =>
                          context.go(LLRoutePaths.mobileScreen('G-07')),
                      child: Text(
                        _copy(
                          'Decline and go back',
                          'مسترد کریں اور واپس جائیں',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _consentSummaryCard(IconData icon, String title, String body) =>
      LLCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: LLColors.lifeRed),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(body),
                ],
              ),
            ),
          ],
        ),
      );

  Future<void> _showPolicyConfiguration() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_copy('Full policy text', 'مکمل پالیسی کا متن')),
      content: Text(
        _copy(
          'Full approved Terms and '
              'Privacy Policy are '
              'not configured in this Demo '
              'build. This '
              'sample summary is not a legal '
              'agreement.',
          'منظور شدہ مکمل شرائط اور '
              'رازداری پالیسی اس '
              'ڈیمو میں ترتیب نہیں دی گئی۔ یہ '
              'نمونہ خلاصہ '
              'قانونی معاہدہ نہیں ہے۔',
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

  Future<void> _checkPermissionState() async {
    final permissions = PermissionServiceScope.of(context);
    if (widget.screenId == 'G-09') {
      final state = await permissions.checkNotifications();
      if (!mounted) return;
      final allowed =
          state == PermissionOutcome.granted ||
          state == PermissionOutcome.provisional;
      setState(() {
        _notificationOutcome = state;
        _notificationsEnabled = allowed;
      });
      DemoStoreScope.of(context).setValue('notificationsEnabled', allowed);
      return;
    }
    final state = await permissions.checkForegroundLocation();
    if (!mounted) return;
    final locationBlocked =
        state == LocationOutcome.denied ||
        state == LocationOutcome.permanentlyDenied ||
        state == LocationOutcome.restricted;
    setState(() {
      _locationOutcome = state;
      if (locationBlocked) {
        _areaLocationEnabled = false;
        _liveLocationEnabled = false;
      }
    });
    if (locationBlocked) {
      DemoStoreScope.of(context)
        ..setValue('approximateLocation', false)
        ..setValue('liveLocationConsent', false);
    }
  }

  Future<void> _requestNotifications() async {
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    final result = await PermissionServiceScope.of(
      context,
    ).requestNotifications();
    if (!mounted) return;
    setState(() {
      _permissionBusy = false;
      _notificationOutcome = result;
      _notificationsEnabled =
          result == PermissionOutcome.granted ||
          result == PermissionOutcome.provisional;
    });
    DemoStoreScope.of(
      context,
    ).setValue('notificationsEnabled', _notificationsEnabled);
  }

  Future<void> _openAppSettings() async {
    await PermissionServiceScope.of(context).openSettings();
    if (mounted) await _checkPermissionState();
  }

  void _continueNotificationSetup() =>
      context.go(LLRoutePaths.mobileScreen('G-10'));

  Widget _notificationPrimerScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Batch3BHero(
            kind: Batch3BHeroKind.bell,
            height: 392,
            artTop: 196,
            showContinuityDrop: false,
            onBack: () => context.go(LLRoutePaths.mobileScreen('G-08')),
            title: _copy(
              'Stay ready for the moments that matter',
              'اہم لمحوں کے لیے تیار رہیں',
            ),
            subtitle: '',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              children: [
                _consentSummaryCard(
                  Icons.emergency_outlined,
                  _copy('Emergency alerts', 'ہنگامی الرٹس'),
                  _copy(
                    'Requests that need blood within hours',
                    'چند گھنٹوں میں خون درکار درخواستیں',
                  ),
                ),
                _consentSummaryCard(
                  Icons.schedule_outlined,
                  _copy('Urgent requests', 'فوری درخواستیں'),
                  _copy(
                    'Requests that need blood within 24 hours',
                    '24 گھنٹوں میں خون درکار درخواستیں',
                  ),
                ),
                _consentSummaryCard(
                  Icons.event_outlined,
                  _copy('Reminders', 'یاد دہانیاں'),
                  _copy(
                    'Eligibility, bookings and thank-yous',
                    'اہلیت، بکنگ اور شکریے',
                  ),
                ),
                _consentSummaryCard(
                  Icons.shield_outlined,
                  _copy('System messages', 'سسٹم پیغامات'),
                  _copy(
                    'Account and security notices',
                    'اکاؤنٹ اور سیکیورٹی نوٹس',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    switch (_notificationOutcome) {
                      PermissionOutcome.granted ||
                      PermissionOutcome.provisional => _copy(
                        'Alerts are allowed by Android.',
                        'اینڈرائیڈ نے الرٹس کی اجازت دی ہے۔',
                      ),
                      PermissionOutcome.denied => _copy(
                        'Notifications are off. You can continue without them.',
                        'نوٹیفکیشن بند ہیں۔ آپ ان کے بغیر جاری رکھ سکتے ہیں۔',
                      ),
                      PermissionOutcome.permanentlyDenied => _copy(
                        'Notifications are blocked. Open settings to '
                            'change this.',
                        'نوٹیفکیشن بند ہیں۔ تبدیلی کے لیے ترتیبات کھولیں۔',
                      ),
                      PermissionOutcome.restricted => _copy(
                        'Notifications are restricted on this device.',
                        'اس ڈیوائس پر نوٹیفکیشن محدود ہیں۔',
                      ),
                      null => _copy(
                        'Checking notification access…',
                        'نوٹیفکیشن کی اجازت دیکھی جا رہی ہے…',
                      ),
                    },
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                if (_notificationsEnabled)
                  _consentSummaryCard(
                    Icons.notifications_active_outlined,
                    _copy('Sample alert · Demo', 'نمونہ الرٹ · ڈیمو'),
                    _copy(
                      'O− needed at a nearby hospital',
                      'قریبی ہسپتال میں ${ltrIsolate('O−')} درکار ہے',
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              children: [
                if (_notificationOutcome == PermissionOutcome.permanentlyDenied)
                  LLButton(
                    label: _copy('Open settings', 'ترتیبات کھولیں'),
                    icon: Icons.settings_outlined,
                    onPressed: _permissionBusy ? null : _openAppSettings,
                  )
                else
                  LLButton(
                    label: _permissionBusy
                        ? _copy('Requesting…', 'درخواست جاری ہے…')
                        : _notificationsEnabled
                        ? _copy('Alerts allowed', 'الرٹس کی اجازت ہے')
                        : _copy('Allow alerts', 'الرٹس کی اجازت دیں'),
                    icon: Icons.notifications_active_outlined,
                    onPressed: _permissionBusy || _notificationsEnabled
                        ? null
                        : _requestNotifications,
                  ),
                TextButton(
                  onPressed: _continueNotificationSetup,
                  child: Text(_copy('Not now', 'ابھی نہیں')),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Future<void> _setAreaLocation(bool enabled) async {
    if (!enabled) {
      setState(() => _areaLocationEnabled = false);
      DemoStoreScope.of(context).setValue('approximateLocation', false);
      return;
    }
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    final result = await PermissionServiceScope.of(
      context,
    ).requestAreaLocation();
    if (!mounted) return;
    final granted =
        result == LocationOutcome.approximate ||
        result == LocationOutcome.precise;
    setState(() {
      _permissionBusy = false;
      _locationOutcome = result;
      _areaLocationEnabled = granted;
    });
    DemoStoreScope.of(context).setValue('approximateLocation', granted);
  }

  Future<void> _setLiveLocation(bool enabled) async {
    if (!enabled) {
      setState(() => _liveLocationEnabled = false);
      DemoStoreScope.of(context).setValue('liveLocationConsent', false);
      return;
    }
    if (_permissionBusy) return;
    setState(() => _permissionBusy = true);
    final result = await PermissionServiceScope.of(
      context,
    ).requestPreciseLocation();
    if (!mounted) return;
    final granted = result == LocationOutcome.precise;
    setState(() {
      _permissionBusy = false;
      _locationOutcome = result;
      _liveLocationEnabled = granted;
    });
    DemoStoreScope.of(context).setValue('liveLocationConsent', granted);
  }

  void _finishLocationSetup() {
    final store = DemoStoreScope.of(context)
      ..setValue('approximateLocation', _areaLocationEnabled)
      ..setValue('liveLocationConsent', _liveLocationEnabled);
    final role = store.stringValue('role');
    final destination = switch (role) {
      'requester' => LLRoutePaths.mobileScreen('R-01'),
      'donor' || 'both' => LLRoutePaths.donorJourney('D-01'),
      _ => LLRoutePaths.mobileScreen('G-07'),
    };
    context.go(destination);
  }

  Widget _locationPrimerScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          Batch3BHero(
            kind: Batch3BHeroKind.map,
            height: 380,
            artTop: 178,
            showContinuityDrop: false,
            onBack: () => context.go(LLRoutePaths.mobileScreen('G-09')),
            title: _copy(
              'Help that starts close to you',
              'مدد جو آپ کے قریب سے شروع ہو',
            ),
            subtitle: _copy(
              'Two separate choices, both off until you decide',
              'دو الگ اختیارات، آپ کے فیصلے تک بند',
            ),
            areaEnabled: _areaLocationEnabled,
            liveEnabled: _liveLocationEnabled,
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              children: [
                LLConsentTile(
                  title: _copy(
                    'Approximate area for matching',
                    'میچنگ کے لیے تقریبی علاقہ',
                  ),
                  description: _copy(
                    'We use your area, not your exact position.',
                    'ہم آپ کا علاقہ استعمال کرتے ہیں، درست مقام نہیں۔',
                  ),
                  value: _areaLocationEnabled,
                  onChanged: (value) => _setAreaLocation(value ?? false),
                ),
                const SizedBox(height: 8),
                LLConsentTile(
                  title: _copy(
                    'Live location during an active request',
                    'فعال درخواست کے دوران لائیو لوکیشن',
                  ),
                  description: _copy(
                    'Precise location is used only while you are on your '
                        'way to donate.',
                    'درست لوکیشن صرف عطیہ دینے کے لیے راستے میں ہونے پر '
                        'استعمال ہوتی ہے۔',
                  ),
                  value: _liveLocationEnabled,
                  onChanged: (value) => _setLiveLocation(value ?? false),
                ),
                const SizedBox(height: 8),
                Text(
                  switch (_locationOutcome) {
                    LocationOutcome.approximate => _copy(
                      'Approximate access is available. Live sharing needs '
                          'precise access and a separate opt-in.',
                      'اندازاً اجازت دستیاب ہے۔ لائیو شیئرنگ کے لیے درست '
                          'اجازت اور الگ رضامندی درکار ہے۔',
                    ),
                    LocationOutcome.precise => _copy(
                      'Precise foreground access is available. Sharing stays '
                          'off until you opt in above.',
                      'درست پیش منظر اجازت دستیاب ہے۔ آپ کی رضامندی تک '
                          'شیئرنگ بند رہے گی۔',
                    ),
                    LocationOutcome.permanentlyDenied => _copy(
                      'Location is blocked in system settings. You can '
                          'continue without it.',
                      'سسٹم ترتیبات میں مقام بند ہے۔ آپ اس کے بغیر '
                          'جاری رکھ سکتے ہیں۔',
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
                  },
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_locationOutcome == LocationOutcome.permanentlyDenied)
                  TextButton.icon(
                    onPressed: _openAppSettings,
                    icon: const Icon(Icons.settings_outlined),
                    label: Text(_copy('Open settings', 'ترتیبات کھولیں')),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
            child: Column(
              children: [
                LLButton(
                  label: _copy('Continue', 'جاری رکھیں'),
                  onPressed: _finishLocationSetup,
                ),
                TextButton(
                  onPressed: _finishLocationSetup,
                  child: Text(_copy('Not now', 'ابھی نہیں')),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _inboxFilterButton(
    MapEntry<String, String> entry, {
    required bool compact,
  }) {
    final selected = _inboxFilter == entry.key;
    final reduceMotion = LLMotionPreferences.shouldDisableAnimations(context);
    return Semantics(
      button: true,
      selected: selected,
      label: entry.value,
      child: InkWell(
        borderRadius: BorderRadius.circular(LLRadii.pill),
        onTap: () => setState(() => _inboxFilter = entry.key),
        child: AnimatedContainer(
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 220),
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 6,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: selected
                ? LLColors.pureWhite
                : compact
                ? LLColors.pureWhite.withValues(alpha: .12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(LLRadii.pill),
            border: compact
                ? Border.all(color: LLColors.pureWhite.withValues(alpha: .3))
                : null,
          ),
          child: Text(
            entry.value,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? LLColors.deepShadow : LLColors.pureWhite,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  void _markInboxRead({String? id}) {
    final store = DemoStoreScope.of(context);
    final inbox = store.listValue('inbox').map((item) {
      if (id == null || item['id'] == id) return {...item, 'read': true};
      return item;
    }).toList();
    store.setValue('inbox', inbox);
  }

  Widget _inboxScreen() {
    final store = DemoStoreScope.of(context);
    final inbox = store.listValue('inbox');
    final unread = inbox.where((item) => item['read'] != true).length;
    final matching = inbox.where((item) {
      if (_inboxFilter == 'all') return true;
      return item['type'] == _inboxFilter;
    }).toList();
    final urgentOnly = _inboxFilter == 'urgent';
    final fresh = matching.where((item) => item['read'] != true).toList();
    final earlier = matching.where((item) => item['read'] == true).toList();
    final filterLabels = <String, String>{
      'all': _copy('All', 'سب'),
      'urgent': _copy('Urgent', 'فوری'),
      'updates': _copy('Updates', 'اپ ڈیٹس'),
    };
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final wide = textScale > 1.3;
    const double minTopPad = 18;
    final top = math.max(minTopPad, MediaQuery.paddingOf(context).top + 8);
    // The wave edge is painted at a fixed depth, so the hero grows with the
    // text scale or large-type users see labels sitting on the curve.
    final cappedScale = textScale > 2 ? 2.0 : textScale;
    final heroBottom = 52 + (cappedScale - 1) * 20;
    final countLabel = isolateValueRuns(
      _copy('$unread unread', '$unread نہ پڑھے'),
    );

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          LLHeroPanel(
            kind: LLHeroKind.inbox,
            padding: EdgeInsets.fromLTRB(20, top, 20, heroBottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _copy('Inbox', 'ان باکس'),
                        style: Theme.of(context).textTheme.headlineLarge
                            ?.copyWith(
                              fontSize: 30,
                              height: 1.15,
                              color: LLColors.pureWhite,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ),
                    IconButton(
                      tooltip: _copy('Profile', 'پروفائل'),
                      onPressed: () =>
                          context.go(LLRoutePaths.mobileScreen('G-12')),
                      icon: const Icon(
                        Icons.account_circle_outlined,
                        color: LLColors.pureWhite,
                        size: 28,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                if (wide)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          countLabel,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: LLColors.pureWhite),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _markAllReadButton(unread),
                    ],
                  )
                else
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          liveRegion: true,
                          child: Text(
                            countLabel,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(color: LLColors.pureWhite),
                          ),
                        ),
                      ),
                      _markAllReadButton(unread),
                    ],
                  ),
                const SizedBox(height: 20),
                if (wide)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in filterLabels.entries)
                        _inboxFilterButton(entry, compact: true),
                    ],
                  )
                else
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
                        for (final entry in filterLabels.entries)
                          Expanded(
                            child: _inboxFilterButton(entry, compact: false),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (matching.isEmpty)
                  ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 240),
                    child: LLEmptyState(
                      title: urgentOnly
                          ? _copy('No urgent messages', 'کوئی فوری پیغام نہیں')
                          : _copy('No messages yet', 'ابھی کوئی پیغام نہیں'),
                      message: _copy(
                        'Sample alerts will appear here when available.',
                        'نمونہ الرٹس دستیاب ہونے پر یہاں دکھائی دیں گے۔',
                      ),
                    ),
                  )
                else ...[
                  if (fresh.isNotEmpty) ...[
                    _inboxGroupLabel(
                      urgentOnly
                          ? _copy('Urgent', 'فوری')
                          : _copy('Today', 'آج'),
                    ),
                    for (final item in fresh) _inboxTile(item),
                  ],
                  if (earlier.isNotEmpty) ...[
                    if (fresh.isNotEmpty) const SizedBox(height: 12),
                    _inboxGroupLabel(_copy('Earlier', 'پہلے')),
                    for (final item in earlier) _inboxTile(item),
                  ],
                  const SizedBox(height: 14),
                  Text(
                    _copy('Demo mode · sample data', 'ڈیمو موڈ · نمونہ ڈیٹا'),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: .6),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _markAllReadButton(int unread) => TextButton(
    onPressed: unread == 0 ? null : _markInboxRead,
    child: Text(
      _copy('Mark all read', 'سب پڑھے ہوئے کریں'),
      style: const TextStyle(
        color: LLColors.pureWhite,
        decoration: TextDecoration.underline,
      ),
    ),
  );

  Widget _inboxGroupLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: .68),
      ),
    ),
  );

  /// Notification row matching the prototype's `.nt`: 24 radius card, 40 px
  /// medallion drawn from the design's own vector paths, 14/700 title,
  /// 13 px body, trailing time column with the unread dot, and the 3 px start
  /// accent plus red glow for unread rows.
  Widget _inboxTile(Map<String, Object?> item) {
    final theme = Theme.of(context);
    final unread = item['read'] != true;
    final rawTime = item['time'] as String? ?? '';
    final time = rawTime.isEmpty
        ? ''
        : ltrIsolate(localizedSample(rawTime, urdu: _isUrdu));
    final icon = item['icon'] as String? ?? (unread ? 'drop' : 'shd');
    final title = localisedOrNull(item['title'] as String?);
    final body = localisedOrNull(item['message'] as String?);
    final radius = BorderRadius.circular(LLRadii.card);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 87),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: radius,
            border: Border.all(
              color: theme.colorScheme.onSurface.withValues(alpha: .09),
            ),
            boxShadow: [
              if (unread)
                BoxShadow(
                  color: LLColors.lifeRed.withValues(alpha: .19),
                  blurRadius: 20,
                ),
              BoxShadow(
                color: LLColors.deepShadow.withValues(alpha: .1),
                blurRadius: 26,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => _markInboxRead(id: item['id'] as String?),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (unread)
                        const SizedBox(
                          width: 3,
                          child: ColoredBox(color: LLColors.lifeRed),
                        ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              LLIconMedallion(
                                icon: icon,
                                urgent: unread && item['type'] == 'urgent',
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      title,
                                      style: theme.textTheme.titleSmall
                                          ?.copyWith(
                                            fontSize: 14,
                                            height: 1.4,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      body,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(
                                            fontSize: 13,
                                            height: 1.35,
                                            color: theme.colorScheme.onSurface
                                                .withValues(alpha: .77),
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              if (time.isNotEmpty || unread) ...[
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (time.isNotEmpty)
                                      Text(
                                        time,
                                        textAlign: TextAlign.end,
                                        style: theme.textTheme.labelSmall
                                            ?.copyWith(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: theme.colorScheme.onSurface
                                                  .withValues(alpha: .77),
                                            ),
                                      ),
                                    if (unread)
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: LLColors.lifeRed,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ],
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
      ),
    );
  }

  /// Sample copy is translated by the shared helper; anything that comes back
  /// unchanged is still isolated so digits keep their order in Urdu.
  String localisedOrNull(String? raw) {
    final value = raw ?? _copy('Sample message', 'نمونہ پیغام');
    return isolateValueRuns(localizedSample(value, urdu: _isUrdu));
  }

  Widget _profileHubScreen() {
    final store = DemoStoreScope.of(context);
    final profile = store.mapValue('profile');
    final name = localizedSample(
      profile['name'] as String? ?? _copy('Sample profile', 'نمونہ پروفائل'),
      urdu: _isUrdu,
    );
    final bloodGroup =
        profile['bloodGroup'] as String? ?? _copy('Not set', 'درج نہیں');
    final verified = profile['bloodGroupVerified'] == true;
    final since = profile['donorSince'] as String?;
    final donorRole =
        store.stringValue(
          'role',
          fallback: profile['donorRole'] == false ? 'requester' : 'donor',
        ) !=
        'requester';
    final count = store.listValue('donorHistory').length;
    final summary = since == null
        ? _copy(
            'Demo profile · $count saved sample donations',
            'ڈیمو پروفائل · $count محفوظ نمونہ عطیات',
          )
        : _copy(
            'Donor since $since · $count donations',
            '$since سے عطیہ دہندہ · $count عطیات',
          );
    final top = MediaQuery.paddingOf(context).top;
    final unread = store
        .listValue('inbox')
        .where((item) => item['read'] != true)
        .length;

    return LLNavScaffold(
      body: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          LLHeroPanel(
            kind: LLHeroKind.profile,
            padding: EdgeInsets.fromLTRB(20, math.max(20, top + 8), 20, 50),
            child: Column(
              children: [
                Semantics(
                  image: true,
                  label: _copy(
                    'Blood group ${ltrIsolate(bloodGroup)} medallion',
                    'بلڈ گروپ ${ltrIsolate(bloodGroup)} تمغہ',
                  ),
                  child: LLMedallion(bloodGroup: bloodGroup),
                ),
                // Urdu script needs more air above the name.
                SizedBox(
                  height: Localizations.localeOf(context).languageCode == 'ur'
                      ? 14
                      : 6,
                ),
                Text(
                  name,
                  textAlign: TextAlign.center,
                  style: llHeroText(context, 24, FontWeight.w800),
                ),
                const SizedBox(height: 6),
                Text(
                  summary,
                  textAlign: TextAlign.center,
                  style: llHeroText(
                    context,
                    14,
                    FontWeight.w500,
                    LLColors.pureWhite.withValues(alpha: .9),
                  ),
                ),
                const SizedBox(height: 10),
                if (verified) ...[
                  LLGlassChip(
                    icon: Icons.verified_user_outlined,
                    label: _copy(
                      'Blood group ${ltrIsolate(bloodGroup)} verified',
                      'بلڈ گروپ ${ltrIsolate(bloodGroup)} تصدیق شدہ',
                    ),
                  ),
                  const SizedBox(height: 8),
                  LLGlassChip(
                    icon: Icons.check,
                    label: _copy(
                      'Verified by the blood bank',
                      'بلڈ بینک سے تصدیق شدہ',
                    ),
                  ),
                ] else ...[
                  LLGlassChip(
                    icon: Icons.info_outline,
                    label: _copy(
                      'Blood group ${bidiSegment(bloodGroup)} self-declared',
                      'بلڈ گروپ ${bidiSegment(bloodGroup)} خود درج کردہ',
                    ),
                  ),
                  const SizedBox(height: 8),
                  LLGlassChip(
                    icon: Icons.science_outlined,
                    label: _copy(
                      'Demo mode · sample data',
                      'ڈیمو موڈ · نمونہ ڈیٹا',
                    ),
                  ),
                ],
                SizedBox(
                  height: Localizations.localeOf(context).languageCode == 'ur'
                      ? 22
                      : 16,
                ),
                LLSegmented(
                  onHero: true,
                  values: const ['Donor', 'Requester'],
                  labelFor: (role) => role == 'Donor'
                      ? _copy('Donor', 'عطیہ دہندہ')
                      : _copy('Requester', 'درخواست گزار'),
                  selected: donorRole ? 'Donor' : 'Requester',
                  onChanged: (role) {
                    final isDonor = role == 'Donor';
                    store
                      ..setValue('role', role.toLowerCase())
                      ..setMapValue('profile', {
                        ...profile,
                        'donorRole': isDonor,
                      });
                  },
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: LLSpacing.screen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                _profileSectionHeading(_copy('Account', 'اکاؤنٹ')),
                _profileMenuGroup([
                  _profileMenuTile(
                    Icons.edit_outlined,
                    _copy('Edit profile', 'پروفائل میں ترمیم'),
                    null,
                    'G-13',
                  ),
                  _profileMenuTile(
                    Icons.tune,
                    _copy(
                      'Availability and quiet hours',
                      'دستیابی اور خاموش اوقات',
                    ),
                    profile['availabilitySummary'] as String? ??
                        _copy(
                          'Demo availability and alert preferences',
                          'ڈیمو دستیابی اور الرٹس کی ترجیحات',
                        ),
                    'D-19',
                  ),
                  _profileMenuTile(
                    Icons.description_outlined,
                    _copy('Health questionnaire', 'صحت کا سوالنامہ'),
                    profile['healthAnswers'] is Map
                        ? _copy(
                            'Saved · re-confirmed before each request',
                            'محفوظ ہے · ہر درخواست سے پہلے دوبارہ تصدیق',
                          )
                        : _copy(
                            'Review your sample answers',
                            'اپنے نمونہ جوابات دیکھیں',
                          ),
                    'D-03',
                  ),
                ]),
                const SizedBox(height: 18),
                _profileSectionHeading(
                  _copy('Privacy and language', 'رازداری اور زبان'),
                ),
                _profileMenuGroup([
                  _profileMenuTile(
                    Icons.shield_outlined,
                    _copy('Privacy and data', 'رازداری اور ڈیٹا'),
                    null,
                    'G-16',
                  ),
                  _profileMenuTile(
                    Icons.language,
                    _copy('Language and theme', 'زبان اور تھیم'),
                    null,
                    'G-15',
                  ),
                ]),
                const SizedBox(height: 18),
                _profileSectionHeading(_copy('Support', 'معاونت')),
                _profileMenuGroup([
                  _profileMenuTile(
                    Icons.help_outline,
                    _copy('Help centre', 'مدد مرکز'),
                    null,
                    'G-17',
                  ),
                  _profileMenuTile(
                    Icons.flag_outlined,
                    _copy('Report a problem', 'مسئلہ رپورٹ کریں'),
                    null,
                    'G-19',
                  ),
                  _profileMenuTile(
                    Icons.settings_outlined,
                    _copy('Settings', 'ترتیبات'),
                    null,
                    'G-14',
                  ),
                  LLListTile(
                    title: _copy('Sign out · Demo', 'سائن آؤٹ · ڈیمو'),
                    leading: const Icon(Icons.logout),
                    onTap: () => context.go(LLRoutePaths.splash),
                  ),
                ]),
                const SizedBox(height: 16),
                Text(
                  _copy(
                    'Sample data: names, hospitals and numbers on these '
                        'screens are examples.',
                    'نمونہ ڈیٹا: ان اسکرینز کے نام، ہسپتال اور نمبر مثالیں '
                        'ہیں۔',
                  ),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
      navigation: LLBottomNav(
        selectedIndex: 4,
        inboxBadge: unread,
        labels: [
          _copy('Home', 'گھر'),
          _copy('Activity', 'سرگرمی'),
          _copy('Need blood', 'خون چاہیے'),
          _copy('Inbox', 'ان باکس'),
          _copy('Profile', 'پروفائل'),
        ],
        onDestinationSelected: (index) => context.go(switch (index) {
          0 => LLRoutePaths.donorJourney('D-06'),
          1 => LLRoutePaths.donorJourney('D-15'),
          2 => LLRoutePaths.mobileScreen('R-01'),
          3 => LLRoutePaths.mobileScreen('G-11'),
          _ => LLRoutePaths.mobileScreen('G-12'),
        }),
      ),
    );
  }

  Widget _profileSectionHeading(String label, {Key? key}) => Padding(
    key: key,
    padding: const EdgeInsetsDirectional.only(start: 4, bottom: 8),
    child: Text(
      label.toUpperCase(),
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: 1.1,
      ),
    ),
  );

  Widget _profileMenuGroup(List<Widget> children) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: llPanelDecoration(context, dark),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            for (var i = 0; i < children.length; i++) ...[
              children[i],
              if (i < children.length - 1)
                Divider(
                  height: 1,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: .1),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _profileMenuTile(
    IconData icon,
    String title,
    String? subtitle,
    String screenId,
  ) {
    final ink = Theme.of(context).colorScheme.onSurface;
    return LLListTile(
      title: title,
      subtitle: subtitle,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: ink.withValues(alpha: .07),
          borderRadius: BorderRadius.circular(LLRadii.input),
        ),
        child: Icon(icon, size: 22, color: ink),
      ),
      onTap: () => context.go(LLRoutePaths.mobileScreen(screenId)),
    );
  }

  Map<String, Object?> _currentProfileDraft() => {
    ..._savedProfile,
    'name': _profileNameController.text.trim(),
    'birthMonth': _birthMonth,
    'birthYear': _birthYear,
    'gender': _profileGender,
    'weightKg': _profileWeightController.text.trim(),
    'cityArea': _profileAreaController.text.trim(),
    'email': _profileEmailController.text.trim(),
  };

  bool get _profileHasChanges {
    final current = _currentProfileDraft();
    return current.entries.any(
      (entry) => _savedProfile[entry.key] != entry.value,
    );
  }

  bool get _isRequesterOnly =>
      widget.state == 'requester' ||
      DemoStoreScope.of(context).stringValue('role') == 'requester';

  Widget _editProfileScreen() {
    final pendingBloodGroup = DemoStoreScope.of(
      context,
    ).boolValue('bloodGroupChangeRequestedDemo');
    final pendingPhone = DemoStoreScope.of(
      context,
    ).boolValue('phoneChangeRequestedDemo');
    final profile = _savedProfile;
    final bloodGroup = profile['bloodGroup']?.toString() ?? '—';
    final bloodGroupVerified = profile['bloodGroupVerified'] == true;
    final bloodGroupStatus = bloodGroupVerified
        ? _copy('Verified by a blood bank', 'بلڈ بینک سے تصدیق شدہ')
        : _copy(
            'Self-declared · not verified in Demo',
            'خود بتایا گیا · ڈیمو میں تصدیق شدہ نہیں',
          );
    final initials = _profileNameController.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();
    final requesterOnly = _isRequesterOnly;

    return Scaffold(
      appBar: LLAppBar(
        title: _title,
        leading: IconButton(
          tooltip: _copy('Back', 'واپس'),
          onPressed: _handleProfileBack,
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            LLSpacing.screen,
            LLSpacing.cardGap,
            LLSpacing.screen,
            LLSpacing.screen,
          ),
          children: [
            _demoNotice(),
            const SizedBox(height: LLSpacing.cardGap),
            if (widget.state == 'conflict') ...[
              LLGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LLBanner(
                      kind: LLBannerKind.error,
                      message: _copy(
                        'Profile conflict in this Demo preview. No remote '
                            'copy exists; review your local draft.',
                        'اس ڈیمو پیش نظارہ میں پروفائل تضاد ملا۔ کوئی ریموٹ '
                            'کاپی نہیں؛ مقامی مسودہ دیکھیں۔',
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _scrollToProfileForm,
                      icon: const Icon(Icons.edit_outlined),
                      label: Text(
                        _copy('Review local draft', 'مقامی مسودہ دیکھیں'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: LLSpacing.cardGap),
            ],
            if (widget.state == 'bloodGroupPending' || pendingBloodGroup)
              _pendingProfileChip(
                _copy(
                  'Blood-group change request · Demo only',
                  'بلڈ گروپ تبدیلی کی درخواست · صرف ڈیمو',
                ),
              ),
            if (widget.state == 'phonePending' || pendingPhone)
              _pendingProfileChip(
                _copy(
                  'Phone change pending OTP · Demo only',
                  'فون تبدیلی OTP زیر التوا · صرف ڈیمو',
                ),
              ),
            if (requesterOnly)
              LLBanner(
                kind: LLBannerKind.info,
                message: _copy(
                  'Requester profile view. Donor-only details are hidden.',
                  'درخواست گزار پروفائل۔ عطیہ دہندہ کی تفصیلات پوشیدہ ہیں۔',
                ),
              ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileIdCard(
              initials: initials,
              area: _profileAreaController.text,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(
              _copy('Personal', 'ذاتی'),
              key: _profileFormKey,
            ),
            LLGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _profileNameController,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    onChanged: (_) =>
                        setState(() => _profileNameInvalid = false),
                    decoration: InputDecoration(
                      labelText: _copy('Full name', 'پورا نام'),
                      errorText: _profileNameInvalid
                          ? _copy('Enter your name.', 'اپنا نام درج کریں۔')
                          : null,
                      prefixIcon: const Icon(Icons.person_outline),
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  Text(
                    _copy(
                      'Date of birth · month and year',
                      'تاریخ پیدائش · مہینہ اور سال',
                    ),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      DropdownButtonFormField<String>(
                        isExpanded: true,
                        initialValue: _birthMonth,
                        decoration: InputDecoration(
                          labelText: _copy('Month', 'مہینہ'),
                        ),
                        items: [
                          for (var month = 1; month <= 12; month++)
                            DropdownMenuItem(
                              value: month.toString().padLeft(2, '0'),
                              child: Text(_monthLabel(month)),
                            ),
                        ],
                        onChanged: (value) => setState(() {
                          if (value != null) _birthMonth = value;
                        }),
                      ),
                      const SizedBox(height: LLSpacing.cardGap),
                      TextField(
                        key: const ValueKey('profileBirthYear'),
                        keyboardType: TextInputType.number,
                        textDirection: TextDirection.ltr,
                        decoration: InputDecoration(
                          labelText: _copy('Year', 'سال'),
                          helperText: _copy('Private to you', 'صرف آپ کے لیے'),
                          errorText: _profileYearInvalid
                              ? _copy(
                                  'Enter a valid year.',
                                  'درست سال درج کریں۔',
                                )
                              : null,
                        ),
                        controller: _profileBirthYearController,
                        onChanged: (value) => setState(() {
                          _birthYear = value;
                          _profileYearInvalid = false;
                        }),
                      ),
                    ],
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  Text(
                    _copy(
                      'Your birth month and year are private in this Demo. '
                          'This screen does not assess eligibility.',
                      'اس ڈیمو میں تاریخ پیدائش کا مہینہ اور سال نجی ہیں۔ '
                          'یہ اسکرین اہلیت کا فیصلہ نہیں کرتی۔',
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (!requesterOnly) ...[
              const SizedBox(height: LLSpacing.cardGap),
              _profileSectionHeading(
                _copy('Health basics', 'صحت کی بنیادی معلومات'),
              ),
              LLGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_copy('Gender', 'جنس')),
                    Wrap(
                      spacing: LLSpacing.unit,
                      children: [
                        for (final value in ['Woman', 'Man', 'Not set'])
                          ChoiceChip(
                            label: Text(_genderLabel(value)),
                            selected: _profileGender == value,
                            onSelected: (_) =>
                                setState(() => _profileGender = value),
                          ),
                      ],
                    ),
                    _profileActionRow(
                      icon: Icons.lock_outline,
                      title: _copy('Blood group', 'بلڈ گروپ'),
                      subtitle: '${bidiSegment(bloodGroup)} $bloodGroupStatus',
                      actionLabel: _copy('Request change', 'تبدیلی کی درخواست'),
                      onPressed: _showBloodGroupRequest,
                    ),
                    TextField(
                      controller: _profileWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textDirection: TextDirection.ltr,
                      decoration: InputDecoration(
                        labelText: _copy('Weight · kg', 'وزن · کلوگرام'),
                        errorText: _profileWeightInvalid
                            ? _copy(
                                'Enter a positive number.',
                                'مثبت عدد درج کریں۔',
                              )
                            : null,
                        prefixIcon: const Icon(Icons.monitor_weight_outlined),
                      ),
                      onChanged: (_) =>
                          setState(() => _profileWeightInvalid = false),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(_copy('Location', 'مقام')),
            LLGlassCard(
              child: TextField(
                controller: _profileAreaController,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: _copy('City and area', 'شہر اور علاقہ'),
                  errorText: _profileAreaInvalid
                      ? _copy('Enter your area.', 'اپنا علاقہ درج کریں۔')
                      : null,
                  prefixIcon: const Icon(Icons.location_city_outlined),
                ),
                onChanged: (_) => setState(() => _profileAreaInvalid = false),
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(_copy('Contact', 'رابطہ')),
            LLGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _profileActionRow(
                    icon: Icons.phone_iphone_outlined,
                    title: _copy('Phone number', 'فون نمبر'),
                    subtitle: _copy(
                      'Hidden in this Demo preview',
                      'اس ڈیمو میں پوشیدہ',
                    ),
                    actionLabel: _copy('Change', 'تبدیل کریں'),
                    onPressed: _showPhoneChangeNotice,
                  ),
                  TextField(
                    controller: _profileEmailController,
                    keyboardType: TextInputType.emailAddress,
                    textDirection: TextDirection.ltr,
                    decoration: InputDecoration(
                      labelText: _copy('Email · optional', 'ای میل · اختیاری'),
                      errorText: _profileEmailInvalid
                          ? _copy(
                              'Enter a valid email address.',
                              'درست ای میل درج کریں۔',
                            )
                          : null,
                      prefixIcon: const Icon(Icons.email_outlined),
                    ),
                    onChanged: (_) =>
                        setState(() => _profileEmailInvalid = false),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              LLButton(
                label: _copy(
                  'Save changes · this device only',
                  'تبدیلیاں محفوظ کریں · صرف یہ آلہ',
                ),
                onPressed: _profileHasChanges ? _saveEditedProfile : null,
              ),
              TextButton(
                onPressed: _profileHasChanges ? _handleProfileBack : null,
                child: Text(_copy('Cancel', 'منسوخ')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pendingProfileChip(String label) => Padding(
    padding: const EdgeInsets.only(bottom: LLSpacing.unit),
    child: Chip(
      avatar: const Icon(Icons.hourglass_top, size: 18),
      label: Text(label),
    ),
  );

  Widget _profileIdCard({required String initials, required String area}) =>
      LLGlassCard(
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  child: Text(initials.isEmpty ? '•' : initials),
                ),
                const SizedBox(width: LLSpacing.cardGap),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _profileNameController.text.trim().isEmpty
                            ? _copy('Your name', 'آپ کا نام')
                            : _profileNameController.text.trim(),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        area.trim().isEmpty
                            ? _copy('Area not set', 'علاقہ درج نہیں')
                            : area,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: LLSpacing.cardGap),
            CustomPaint(
              painter: ProfileMapPainter(
                darkMode: Theme.of(context).brightness == Brightness.dark,
              ),
              child: SizedBox(
                height: 78,
                width: double.infinity,
                child: Align(
                  child: Semantics(
                    label: _copy(
                      'Sample profile area illustration, not a location map.',
                      'نمونہ پروفائل علاقے کی تصویر، مقام کا نقشہ نہیں۔',
                    ),
                    child: const Icon(
                      Icons.location_on,
                      color: LLColors.lifeRed,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      );

  String _monthLabel(int month) {
    const english = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const urdu = [
      'جنوری',
      'فروری',
      'مارچ',
      'اپریل',
      'مئی',
      'جون',
      'جولائی',
      'اگست',
      'ستمبر',
      'اکتوبر',
      'نومبر',
      'دسمبر',
    ];
    return _isUrdu ? urdu[month - 1] : english[month - 1];
  }

  String _genderLabel(String value) => switch (value) {
    'Woman' => _copy('Woman', 'عورت'),
    'Man' => _copy('Man', 'مرد'),
    _ => _copy('Not set', 'درج نہیں'),
  };

  void _scrollToProfileForm() {
    final target = _profileFormKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(target);
  }

  Future<void> _showBloodGroupRequest() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _copy('Request a blood-group change?', 'بلڈ گروپ تبدیلی کی درخواست؟'),
        ),
        content: Text(
          _copy(
            'Blood group is not editable here. Demo can record a local '
                'request only; a blood bank has not reviewed it.',
            'بلڈ گروپ یہاں تبدیل نہیں ہو سکتا۔ ڈیمو صرف مقامی درخواست محفوظ '
                'کر سکتا ہے؛ بلڈ بینک نے جائزہ نہیں لیا۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_copy('Not now', 'ابھی نہیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              _copy('Save local request', 'مقامی درخواست محفوظ کریں'),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    DemoStoreScope.of(context).setValue('bloodGroupChangeRequestedDemo', true);
    setState(() {});
  }

  Future<void> _showPhoneChangeNotice() => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _copy('Phone number change', 'فون نمبر کی تبدیلی'),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Text(
              _copy(
                'A real change requires OTP on the new number and '
                    'confirmation to the current number. '
                    'Demo does not change it.',
                'حقیقی تبدیلی کے لیے نئے نمبر پر OTP اور موجودہ نمبر کی '
                    'تصدیق درکار ہے۔ ڈیمو نمبر تبدیل نہیں کرتا۔',
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLButton(
              label: _copy('Close', 'بند کریں'),
              onPressed: () => Navigator.of(sheetContext).pop(),
            ),
          ],
        ),
      ),
    ),
  );

  void _saveEditedProfile() {
    final name = _profileNameController.text.trim();
    final weight = _profileWeightController.text.trim();
    final area = _profileAreaController.text.trim();
    final email = _profileEmailController.text.trim();
    final year = int.tryParse(_birthYear);
    final birthDate = year == null
        ? null
        : DateTime.tryParse('$_birthYear-$_birthMonth-01');
    final validYear =
        _birthYear.length == 4 &&
        birthDate != null &&
        !birthDate.isAfter(DateTime.now());
    final validEmail =
        email.isEmpty || RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    final parsedWeight = double.tryParse(weight);
    final validWeight =
        _isRequesterOnly || (parsedWeight != null && parsedWeight > 0);
    if (name.isEmpty ||
        !validEmail ||
        !validWeight ||
        area.isEmpty ||
        !validYear) {
      setState(() {
        _profileNameInvalid = name.isEmpty;
        _profileEmailInvalid = !validEmail;
        _profileWeightInvalid = !validWeight;
        _profileAreaInvalid = area.isEmpty;
        _profileYearInvalid = !validYear;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _copy(
              'Check required fields and try again.',
              'ضروری خانے دیکھ کر دوبارہ کوشش کریں۔',
            ),
          ),
        ),
      );
      return;
    }
    final updated = _currentProfileDraft();
    DemoStoreScope.of(context).setMapValue('profile', updated);
    setState(() => _savedProfile = updated);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _copy('Saved on this device only.', 'صرف اس آلے پر محفوظ ہوا۔'),
        ),
      ),
    );
  }

  Future<void> _handleProfileBack() async {
    if (_profileHasChanges) {
      final discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(
            _copy('Discard profile changes?', 'پروفائل تبدیلیاں ضائع کریں؟'),
          ),
          content: Text(
            _copy(
              'Your unsaved edits will be lost.',
              'آپ کی غیر محفوظ تبدیلیاں ضائع ہو جائیں گی۔',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: Text(_copy('Keep editing', 'ترمیم جاری رکھیں')),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(_copy('Discard', 'ضائع کریں')),
            ),
          ],
        ),
      );
      if (!mounted || discard != true) return;
    }
    context.go(LLRoutePaths.mobileScreen('G-12'));
  }

  Widget _settingsScreen() {
    final store = DemoStoreScope.of(context);
    final exportPending =
        widget.state == 'exportPending' ||
        store.boolValue('exportRequestedDemo');
    final deletionPending =
        widget.state == 'deletionPending' ||
        store.boolValue('deletionRequestedDemo');
    final permissionDenied = widget.state == 'permissionDenied';
    final availabilityOff =
        widget.state == 'availabilityOff' || !store.boolValue('availability');

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 290,
              leading: IconButton(
                tooltip: _copy('Back', 'واپس'),
                onPressed: () => context.go(LLRoutePaths.mobileScreen('G-12')),
                icon: const Icon(Icons.arrow_back),
              ),
              flexibleSpace: FlexibleSpaceBar(
                title: Text(_title),
                background: _settingsHero(),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                LLSpacing.cardGap,
                LLSpacing.screen,
                LLSpacing.screen,
              ),
              sliver: SliverList.list(
                children: [
                  _demoNotice(),
                  if (permissionDenied) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    LLBanner(
                      kind: LLBannerKind.info,
                      message: _copy(
                        'Notifications are off in phone settings. Changing an '
                            'in-app switch cannot enable them.',
                        'فون سیٹنگز میں نوٹیفکیشن بند ہیں۔ ایپ کا سوئچ انہیں '
                            'فعال نہیں کر سکتا۔',
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: TextButton.icon(
                        onPressed: _openAppSettings,
                        icon: const Icon(Icons.settings_outlined),
                        label: Text(
                          _copy('Open phone settings', 'فون سیٹنگز کھولیں'),
                        ),
                      ),
                    ),
                  ],
                  if (availabilityOff) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    LLBanner(
                      kind: LLBannerKind.info,
                      message: _copy(
                        'Availability is off. Demo sends no donor alerts.',
                        'دستیابی بند ہے۔ ڈیمو عطیہ دہندہ الرٹس نہیں بھیجتا۔',
                      ),
                    ),
                  ],
                  if (exportPending) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    _settingsPendingBanner(
                      _copy(
                        'Export request saved on this device. No file or link '
                            'was generated.',
                        'ایکسپورٹ درخواست اس آلے پر محفوظ ہے۔ کوئی فائل یا لنک '
                            'نہیں بنا۔',
                      ),
                    ),
                  ],
                  if (deletionPending) ...[
                    const SizedBox(height: LLSpacing.cardGap),
                    _settingsPendingBanner(
                      _copy(
                        'Local Demo request only. No account or personal data '
                            'was deleted.',
                        'صرف مقامی ڈیمو درخواست۔ اکاؤنٹ یا '
                            'ذاتی ڈیٹا حذف نہیں ہوا۔',
                      ),
                      action: TextButton(
                        onPressed: () =>
                            store.setValue('deletionRequestedDemo', false),
                        child: Text(_copy('Undo', 'واپس لیں')),
                      ),
                    ),
                  ],
                  const SizedBox(height: LLSpacing.cardGap),
                  _profileSectionHeading(_copy('Preferences', 'ترجیحات')),
                  LLGlassCard(
                    child: Column(
                      children: [
                        _settingsRouteRow(
                          Icons.language,
                          _copy('Language and theme', 'زبان اور تھیم'),
                          'G-15',
                        ),
                        _settingsRouteRow(
                          Icons.notifications_outlined,
                          _copy('Notifications', 'نوٹیفکیشن'),
                          'G-09',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  _profileSectionHeading(
                    _copy('Alerts', 'الرٹس'),
                    key: _settingsAlertsKey,
                  ),
                  LLGlassCard(
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.emergency_outlined),
                          title: Text(
                            _copy('Emergency alerts', 'ہنگامی الرٹس'),
                          ),
                          subtitle: Text(
                            _copy(
                              'Always on · locked in this Demo',
                              'ہمیشہ آن · اس ڈیمو میں مقفل',
                            ),
                          ),
                          trailing: const Icon(Icons.lock_outline),
                          onTap: _explainEmergencyAlerts,
                        ),
                        _settingsSwitch(
                          title: _copy('Urgent requests', 'فوری درخواستیں'),
                          subtitle: _copy(
                            'Sample preference · no alerts are sent.',
                            'نمونہ ترجیح · کوئی الرٹ نہیں بھیجا جاتا۔',
                          ),
                          keyName: 'urgentAlertsEnabled',
                          fallback: true,
                        ),
                        _settingsSwitch(
                          title: _copy('Reminders', 'یاد دہانیاں'),
                          keyName: 'remindersEnabled',
                          fallback: true,
                        ),
                        _settingsSwitch(
                          title: _copy('System messages', 'سسٹم پیغامات'),
                          keyName: 'systemMessagesEnabled',
                          fallback: true,
                        ),
                        _settingsRouteRow(
                          Icons.nightlight_round,
                          _copy(
                            'Quiet hours and availability',
                            'خاموش اوقات اور دستیابی',
                          ),
                          'D-19',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  _profileSectionHeading(
                    _copy('Accessibility', 'رسائی'),
                    key: _settingsAccessibilityKey,
                  ),
                  LLGlassCard(
                    child: LLSwitchTile(
                      title: _copy(
                        'Large and simple display',
                        'بڑا اور سادہ ڈسپلے',
                      ),
                      subtitle: _copy(
                        'Use larger text and touch targets in this Demo '
                            'session.',
                        'اس ڈیمو سیشن میں بڑا متن اور ٹچ کے بڑے اہداف '
                            'استعمال کریں۔',
                      ),
                      value: widget.largeSimpleMode,
                      onChanged: widget.onLargeSimpleChanged,
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  _profileSectionHeading(
                    _copy('Privacy and consents', 'رازداری اور رضامندی'),
                    key: _settingsPrivacyKey,
                  ),
                  LLGlassCard(
                    child: Column(
                      children: [
                        _settingsRouteRow(
                          Icons.privacy_tip_outlined,
                          _copy('Privacy and consents', 'رازداری اور رضامندی'),
                          'G-16',
                        ),
                        _settingsRouteRow(
                          Icons.location_on_outlined,
                          _copy('Location consent', 'مقام کی رضامندی'),
                          'D-04',
                        ),
                        _settingsRouteRow(
                          Icons.block_outlined,
                          _copy('Do not contact', 'رابطہ نہ کریں'),
                          'D-19',
                        ),
                        _guideRouteRow(
                          Icons.description_outlined,
                          _copy('Terms', 'شرائط'),
                          'terms',
                        ),
                        _guideRouteRow(
                          Icons.policy_outlined,
                          _copy('Privacy policy', 'پرائیویسی پالیسی'),
                          'privacy',
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  _profileSectionHeading(
                    _copy('Your data', 'آپ کا ڈیٹا'),
                    key: _settingsDataKey,
                  ),
                  LLGlassCard(
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.download_outlined),
                          title: Text(
                            _copy(
                              'Request a data export',
                              'ڈیٹا ایکسپورٹ کی درخواست',
                            ),
                          ),
                          subtitle: Text(
                            _copy(
                              'Demo stores a local request flag only.',
                              'ڈیمو صرف مقامی درخواست کا نشان محفوظ کرتا ہے۔',
                            ),
                          ),
                          onTap: _requestDemoExport,
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.delete_outline),
                          title: Text(
                            _copy('Delete account', 'اکاؤنٹ حذف کریں'),
                          ),
                          subtitle: Text(
                            _copy(
                              'Review the Demo-only confirmation before '
                                  'proceeding.',
                              'آگے بڑھنے سے پہلے صرف ڈیمو تصدیق دیکھیں۔',
                            ),
                          ),
                          onTap: _confirmDemoDeletion,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  _profileSectionHeading(
                    _copy('About and legal', 'تعارف اور قانونی'),
                  ),
                  LLGlassCard(
                    child: Column(
                      children: [
                        _settingsRouteRow(
                          Icons.help_outline,
                          _copy('Help centre', 'مدد کا مرکز'),
                          'G-17',
                        ),
                        _guideRouteRow(
                          Icons.description_outlined,
                          _copy('Terms', 'شرائط'),
                          'terms',
                        ),
                        _guideRouteRow(
                          Icons.policy_outlined,
                          _copy('Privacy policy', 'پرائیویسی پالیسی'),
                          'privacy',
                        ),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.info_outline),
                          title: Text(_copy('LifeLink', 'LifeLink')),
                          trailing: Text(_copy('Demo', 'ڈیمو')),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: LLSpacing.cardGap),
                  LLGlassCard(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.logout),
                      title: Text(_copy('Sign out', 'سائن آؤٹ')),
                      onTap: _confirmDemoSignOut,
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

  Widget _settingsHero() => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [LLColors.deepCrimson, LLColors.lifeRed, LLColors.deepCrimson],
      ),
    ),
    child: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          LLSpacing.screen,
          56,
          LLSpacing.screen,
          56,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.settings_suggest_outlined,
              size: 54,
              color: LLColors.pureWhite,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: LLSpacing.unit,
              runSpacing: LLSpacing.unit,
              children: [
                _settingsSatellite(
                  Icons.notifications_outlined,
                  _copy('Alerts', 'الرٹس'),
                  _settingsAlertsKey,
                ),
                _settingsSatellite(
                  Icons.privacy_tip_outlined,
                  _copy('Privacy', 'رازداری'),
                  _settingsPrivacyKey,
                ),
                _settingsSatellite(
                  Icons.accessibility_new,
                  _copy('Access', 'رسائی'),
                  _settingsAccessibilityKey,
                ),
                _settingsSatellite(
                  Icons.folder_outlined,
                  _copy('Data', 'ڈیٹا'),
                  _settingsDataKey,
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );

  Widget _settingsSatellite(IconData icon, String label, GlobalKey target) =>
      ActionChip(
        avatar: Icon(icon, size: 18),
        label: Text(label),
        onPressed: () => _scrollToSettings(target),
      );

  void _scrollToSettings(GlobalKey target) {
    final targetContext = target.currentContext;
    if (targetContext == null) return;
    Scrollable.ensureVisible(
      targetContext,
      duration: LLMotionPreferences.shouldDisableAnimations(context)
          ? Duration.zero
          : LLMotion.fast,
      curve: Curves.easeOut,
    );
  }

  Widget _settingsSwitch({
    required String title,
    required String keyName,
    required bool fallback,
    String? subtitle,
  }) {
    final store = DemoStoreScope.of(context);
    return SwitchListTile.adaptive(
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      value: store.boolValue(keyName, fallback: fallback),
      onChanged: (value) => store.setValue(keyName, value),
    );
  }

  Widget _profileActionRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onPressed,
  }) => Padding(
    padding: const EdgeInsets.symmetric(vertical: LLSpacing.unit),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(icon),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [Text(title), Text(subtitle)],
              ),
            ),
          ],
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.edit_outlined),
            label: Text(actionLabel),
          ),
        ),
      ],
    ),
  );

  Widget _guideRouteRow(IconData icon, String label, String topic) => Material(
    color: Colors.transparent,
    child: ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon),
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => _openGuide(topic),
    ),
  );

  Widget _settingsRouteRow(IconData icon, String label, String screenId) =>
      Material(
        color: Colors.transparent,
        child: ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.go(LLRoutePaths.mobileScreen(screenId)),
        ),
      );

  Widget _settingsPendingBanner(String message, {Widget? action}) =>
      LLGlassCard(
        child: Row(
          children: [
            const Icon(Icons.hourglass_top),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(child: Text(message)),
            ?action,
          ],
        ),
      );

  Future<void> _explainEmergencyAlerts() => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(
        _copy('Emergency alerts stay on', 'ہنگامی الرٹس آن رہتے ہیں'),
      ),
      content: Text(
        _copy(
          'This control is locked in this Demo. Turn donor availability off '
              'in Availability and quiet hours if you do not want requests. '
              'Demo sends no alerts.',
          'یہ کنٹرول ڈیمو میں مقفل ہے۔ درخواستیں نہیں چاہئیں تو دستیابی اور '
              'خاموش اوقات میں دستیابی بند کریں۔ ڈیمو الرٹس نہیں بھیجتا۔',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: Text(_copy('Close', 'بند کریں')),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(dialogContext).pop();
            context.go(LLRoutePaths.mobileScreen('D-19'));
          },
          child: Text(_copy('Availability', 'دستیابی')),
        ),
      ],
    ),
  );

  Future<void> _requestDemoExport() async {
    final store = DemoStoreScope.of(context)
      ..setValue('exportRequestedDemo', true);
    await store.flush();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _copy(
            'Demo request saved locally. No export file or link was '
                'generated.',
            'ڈیمو درخواست مقامی طور پر محفوظ ہوئی۔ کوئی ایکسپورٹ فائل یا '
                'لنک نہیں بنا۔',
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDemoSignOut() async {
    final signOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          _copy('Sign out of LifeLink?', 'LifeLink سے سائن آؤٹ کریں؟'),
        ),
        content: Text(
          _copy(
            'This Demo will return to the start screen. No server session '
                'is changed.',
            'یہ ڈیمو آغاز کی اسکرین پر واپس جائے گا۔ سرور سیشن تبدیل نہیں '
                'ہوگا۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_copy('Stay', 'یہیں رہیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(_copy('Sign out', 'سائن آؤٹ')),
          ),
        ],
      ),
    );
    if (signOut == true && mounted) context.go(LLRoutePaths.splash);
  }

  Future<void> _confirmDemoDeletion() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_copy('Delete account?', 'اکاؤنٹ حذف کریں؟')),
        content: Text(
          _copy(
            'This Demo can save a local request flag only. It will not '
                'delete your account or personal data, and nothing is sent to '
                'a server.',
            'یہ ڈیمو صرف مقامی درخواست کا نشان محفوظ کر سکتا ہے۔ یہ اکاؤنٹ یا '
                'ذاتی ڈیٹا حذف نہیں کرے گا اور سرور کو کچھ نہیں بھیجے گا۔',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(_copy('Keep account', 'اکاؤنٹ برقرار رکھیں')),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(
              _copy('Save local request', 'مقامی درخواست محفوظ کریں'),
            ),
          ),
        ],
      ),
    );
    if (!mounted || confirm != true) return;
    final store = DemoStoreScope.of(context)
      ..setValue('deletionRequestedDemo', true);
    await store.flush();
  }

  void _openGuide(String topic) {
    final path = LLRoutePaths.mobileScreen('G-18');
    context.go('$path?topic=${Uri.encodeQueryComponent(topic)}');
  }

  Widget _languageThemeScreen() {
    final profile = DemoStoreScope.of(context).mapValue('profile');
    final sampleName =
        profile['name']?.toString() ??
        _copy('Sample donor', 'نمونہ عطیہ دہندہ');
    final sampleGroup = profile['bloodGroup']?.toString() ?? '—';
    final selectedTheme = switch (widget.themeMode) {
      ThemeMode.light => 'Light',
      ThemeMode.dark => 'Dark',
      ThemeMode.system => 'System',
    };
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final noMotion = LLMotionPreferences.shouldDisableAnimations(context);

    return Scaffold(
      appBar: LLAppBar(
        title: _title,
        leading: IconButton(
          tooltip: _copy('Back', 'واپس'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('G-14')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            _demoNotice(),
            const SizedBox(height: LLSpacing.cardGap),
            _languageThemeHero(isDark: isDark, noMotion: noMotion),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(_copy('Language', 'زبان')),
            LLSegmented(
              values: const ['English', 'اردو'],
              selected: _language == 'ur' ? 'اردو' : 'English',
              onChanged: (value) {
                final code = value == 'اردو' ? 'ur' : 'en';
                setState(() => _language = code);
                widget.onLocaleChanged(code);
              },
            ),
            const SizedBox(height: LLSpacing.unit),
            Text(
              _copy(
                'Language changes immediately and is saved on this device.',
                'زبان فوراً تبدیل ہو جاتی ہے اور اس آلے پر محفوظ ہوتی ہے۔',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(_copy('Theme', 'تھیم')),
            LLSegmented(
              values: const ['System', 'Light', 'Dark'],
              selected: selectedTheme,
              onChanged: (value) => widget.onThemeChanged(switch (value) {
                'Light' => ThemeMode.light,
                'Dark' => ThemeMode.dark,
                _ => ThemeMode.system,
              }),
            ),
            const SizedBox(height: LLSpacing.unit),
            Text(
              _copy(
                'System follows your device appearance. Light and dark can be '
                    'selected directly.',
                'سسٹم آلے کی تھیم کی پیروی کرتا ہے۔ لائٹ اور ڈارک براہ راست '
                    'منتخب کریں۔',
              ),
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Semantics(
              label: _copy(
                'Theme and language preview; sample data only.',
                'تھیم اور زبان کا پیش نظارہ؛ صرف نمونہ ڈیٹا۔',
              ),
              child: LLGlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.science_outlined),
                        const SizedBox(width: LLSpacing.unit),
                        Expanded(
                          child: Text(
                            _copy(
                              'Demo preview · sample profile',
                              'ڈیمو پیش نظارہ · نمونہ پروفائل',
                            ),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        Chip(
                          label: Text(
                            isDark
                                ? _copy('Dark', 'ڈارک')
                                : _copy('Light', 'لائٹ'),
                          ),
                        ),
                      ],
                    ),
                    const Divider(),
                    Text(
                      sampleName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text(
                      '${_copy('Blood group', 'بلڈ گروپ')}: '
                      '${bidiSegment(sampleGroup)} '
                      '${_copy('sample', 'نمونہ')}',
                    ),
                    const SizedBox(height: LLSpacing.unit),
                    Text(
                      _copy(
                        'Preview only. Donor status, matching and alerts are '
                            'unchanged.',
                        'صرف پیش نظارہ۔ عطیہ دہندہ کی حالت، میچنگ اور الرٹس '
                            'تبدیل نہیں ہوتے۔',
                      ),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _languageThemeHero({required bool isDark, required bool noMotion}) =>
      Semantics(
        image: true,
        label: _copy(
          'Theme appearance illustration.',
          'تھیم کی ظاہری شکل کی تصویر۔',
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(LLRadii.card),
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  LLColors.deepCrimson,
                  LLColors.lifeRed,
                  LLColors.deepShadow,
                ],
              ),
            ),
            child: SizedBox(
              height: 176,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: noMotion ? Duration.zero : LLMotion.base,
                      child: Icon(
                        isDark
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode_outlined,
                        key: ValueKey(isDark),
                        size: 58,
                        color: LLColors.pureWhite,
                      ),
                    ),
                    const SizedBox(height: LLSpacing.unit),
                    Text(
                      _copy('Language · Theme', 'زبان · تھیم'),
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
      );

  Widget _privacyDataScreen() {
    final store = DemoStoreScope.of(context);
    final exportPending = store.boolValue('exportRequestedDemo');
    final deletionPending = store.boolValue('deletionRequestedDemo');
    final termsAccepted = store.boolValue('termsAccepted');

    return Scaffold(
      appBar: LLAppBar(
        title: _title,
        leading: IconButton(
          tooltip: _copy('Back', 'واپس'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('G-14')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            _demoNotice(),
            const SizedBox(height: LLSpacing.cardGap),
            LLGlassCard(
              child: Row(
                children: [
                  const Icon(Icons.privacy_tip_outlined, size: 36),
                  const SizedBox(width: LLSpacing.cardGap),
                  Expanded(
                    child: Text(
                      _copy(
                        'Your choices stay under your control.',
                        'آپ کی ترجیحات آپ کے اختیار میں رہتی ہیں۔',
                      ),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(
              _copy('Location consent', 'مقام کی رضامندی'),
            ),
            LLBanner(
              kind: LLBannerKind.info,
              message: _copy(
                'Both location choices are off by default. Demo does not '
                    'read GPS or send location.',
                'مقام کے دونوں اختیارات ابتدا میں بند ہیں۔ ڈیمو GPS نہیں پڑھتا '
                    'اور مقام نہیں بھیجتا۔',
              ),
            ),
            LLGlassCard(
              child: Column(
                children: [
                  LLSwitchTile(
                    title: _copy(
                      'Approximate area for matching',
                      'میچنگ کے لیے اندازاً علاقہ',
                    ),
                    subtitle: _copy(
                      'Optional coarse area choice. Demo does not access '
                          'location.',
                      'اختیاری عمومی علاقہ۔ ڈیمو مقام تک رسائی نہیں کرتا۔',
                    ),
                    value: store.boolValue('approximateLocation'),
                    onChanged: (value) {
                      store.setValue('approximateLocation', value);
                      setState(() => _areaLocationEnabled = value);
                    },
                  ),
                  const Divider(),
                  LLSwitchTile(
                    title: _copy(
                      'Precise live location during an accepted request',
                      'قبول شدہ درخواست کے دوران درست لائیو مقام',
                    ),
                    subtitle: _copy(
                      'Separate optional choice. Demo does not access GPS or '
                          'share coordinates.',
                      'الگ اختیاری انتخاب۔ ڈیمو GPS تک رسائی یا نقاط کا '
                          'اشتراک نہیں کرتا۔',
                    ),
                    value: store.boolValue('liveLocationConsent'),
                    onChanged: (value) {
                      store.setValue('liveLocationConsent', value);
                      setState(() => _liveLocationEnabled = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(
              _copy('Messages and contact', 'پیغامات اور رابطہ'),
            ),
            LLGlassCard(
              child: Column(
                children: [
                  LLSwitchTile(
                    title: _copy('SMS updates', 'SMS اپ ڈیٹس'),
                    subtitle: _copy(
                      'Optional preference only. Demo sends no SMS.',
                      'صرف اختیاری ترجیح۔ ڈیمو SMS نہیں بھیجتا۔',
                    ),
                    value: store.boolValue('smsConsent'),
                    onChanged: (value) => store.setValue('smsConsent', value),
                  ),
                  const Divider(),
                  LLSwitchTile(
                    title: _copy('Optional analytics', 'اختیاری تجزیات'),
                    subtitle: _copy(
                      'Off by default. Demo does not collect analytics.',
                      'ابتدا میں بند۔ ڈیمو تجزیاتی ڈیٹا جمع نہیں کرتا۔',
                    ),
                    value: store.boolValue('analyticsConsent'),
                    onChanged: (value) =>
                        store.setValue('analyticsConsent', value),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.block_outlined),
                    title: Text(_copy('Do not contact', 'رابطہ نہ کریں')),
                    subtitle: Text(
                      _copy(
                        'Manage donor contact preference.',
                        'عطیہ دہندہ رابطے کی ترجیح دیکھیں۔',
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(LLRoutePaths.donorJourney('D-19')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(
              _copy('Terms and privacy', 'شرائط اور رازداری'),
            ),
            LLGlassCard(
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.description_outlined),
                    title: Text(_copy('Terms', 'شرائط')),
                    subtitle: Text(
                      termsAccepted
                          ? _copy(
                              'Sample terms accepted · review pending',
                              'نمونہ شرائط قبول · جائزہ زیر التوا',
                            )
                          : _copy(
                              'Sample terms · legal review pending',
                              'نمونہ شرائط · قانونی جائزہ زیر التوا',
                            ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(LLRoutePaths.mobileScreen('G-18')),
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.policy_outlined),
                    title: Text(_copy('Privacy policy', 'پرائیویسی پالیسی')),
                    subtitle: Text(
                      _copy(
                        'Sample policy · review pending',
                        'نمونہ پالیسی · جائزہ زیر التوا',
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go(LLRoutePaths.mobileScreen('G-18')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(_copy('Your data', 'آپ کا ڈیٹا')),
            if (exportPending)
              _settingsPendingBanner(
                _copy(
                  'Export request saved locally. No export file or link '
                      'exists.',
                  'ایکسپورٹ درخواست مقامی طور پر محفوظ۔ کوئی فائل یا لنک '
                      'نہیں بنا۔',
                ),
              ),
            if (deletionPending)
              _settingsPendingBanner(
                _copy(
                  'Deletion remains a local Demo flag; no account data was '
                      'deleted.',
                  'حذف صرف مقامی ڈیمو نشان ہے؛ اکاؤنٹ ڈیٹا حذف نہیں ہوا۔',
                ),
              ),
            LLButton(
              label: _copy(
                'Request data export · Demo',
                'ڈیٹا ایکسپورٹ کی درخواست · ڈیمو',
              ),
              icon: Icons.download_outlined,
              variant: LLButtonVariant.outline,
              onPressed: _requestDemoExport,
            ),
            const SizedBox(height: LLSpacing.unit),
            OutlinedButton.icon(
              onPressed: () => context.go(LLRoutePaths.mobileScreen('G-14')),
              icon: const Icon(Icons.delete_outline),
              label: Text(
                _copy('Review account deletion', 'اکاؤنٹ حذف کرنے کی تفصیل'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _helpCentreScreen() {
    final faqs = <(String, String, String, String)>[
      (
        'Where are my Demo preferences saved?',
        'ڈیمو ترجیحات کہاں محفوظ ہوتی ہیں؟',
        'Preferences stay on this device in the Demo. They are not sent to a '
            'service.',
        'ڈیمو ترجیحات اسی آلے پر رہتی ہیں۔ وہ کسی سروس کو نہیں بھیجی جاتیں۔',
      ),
      (
        'Does LifeLink decide if I can donate?',
        'کیا LifeLink فیصلہ کرتا ہے کہ میں عطیہ دے سکتا ہوں؟',
        'No. The blood bank performs final screening. This app does not '
            'decide medical fitness.',
        'نہیں۔ بلڈ بینک حتمی جانچ کرتا ہے۔ ایپ طبی اہلیت کا فیصلہ نہیں کرتی۔',
      ),
      (
        'Does Demo use my location?',
        'کیا ڈیمو میرا مقام استعمال کرتا ہے؟',
        'No GPS is read in Demo. Location choices are separate and default '
            'off.',
        'ڈیمو میں GPS نہیں پڑھا جاتا۔ مقام کے الگ اختیارات ابتدا میں بند ہیں۔',
      ),
      (
        'How can I pause donor requests?',
        'میں عطیہ درخواستیں کیسے روک سکتا ہوں؟',
        'Open Availability and quiet hours and switch availability off. Demo '
            'sends no alerts.',
        'دستیابی اور خاموش اوقات کھول کر دستیابی بند کریں۔ ڈیمو الرٹس نہیں '
            'بھیجتا۔',
      ),
      (
        'Can phone settings delay alerts?',
        'کیا فون کی ترتیبات الرٹس میں تاخیر کر سکتی ہیں؟',
        'If Live alerts are delayed, check that LifeLink notifications are '
            'allowed and review your phone’s battery or background-activity '
            'settings. Menu names vary by device. Demo sends no alerts.',
        'اگر لائیو الرٹس دیر سے آئیں تو دیکھیں کہ LifeLink کی اطلاعات کی '
            'اجازت ہے، اور فون کی بیٹری یا پس منظر سرگرمی کی ترتیبات دیکھیں۔ '
            'مینو کے نام ہر فون میں مختلف ہو سکتے ہیں۔ ڈیمو الرٹس نہیں بھیجتا۔',
      ),
    ];
    final query = _helpQuery.trim().toLowerCase();
    final filteredFaqs = faqs.where((faq) {
      if (query.isEmpty) return true;
      return [
        faq.$1,
        faq.$2,
        faq.$3,
        faq.$4,
      ].any((text) => text.toLowerCase().contains(query));
    }).toList();
    final showGuides =
        query.isEmpty ||
        'donation guide eligibility guide terms privacy'.contains(query);

    return Scaffold(
      appBar: LLAppBar(
        title: _title,
        leading: IconButton(
          tooltip: _copy('Back', 'واپس'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('G-14')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            _demoNotice(),
            const SizedBox(height: LLSpacing.cardGap),
            _heroMark(
              Icons.lightbulb_outline,
              _copy('Help, clearly explained', 'مدد، آسان وضاحت کے ساتھ'),
              size: 144,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            TextField(
              controller: _helpSearchController,
              onChanged: (value) => setState(() => _helpQuery = value),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                labelText: _copy('Search help', 'مدد تلاش کریں'),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _helpQuery.isEmpty
                    ? null
                    : IconButton(
                        tooltip: _copy('Clear search', 'تلاش صاف کریں'),
                        onPressed: () {
                          _helpSearchController.clear();
                          setState(() => _helpQuery = '');
                        },
                        icon: const Icon(Icons.close),
                      ),
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLBanner(
              message: _copy(
                'Saved sample help is available offline. It is not medical or '
                    'emergency advice.',
                'محفوظ نمونہ مدد آف لائن دستیاب ہے۔ یہ طبی یا ہنگامی مشورہ '
                    'نہیں۔',
              ),
              kind: LLBannerKind.info,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _profileSectionHeading(
              _copy('Frequently asked questions', 'اکثر پوچھے گئے سوالات'),
            ),
            if (filteredFaqs.isEmpty)
              LLEmptyState(
                title: _copy(
                  'No matching help topics',
                  'مدد کا کوئی متعلقہ موضوع نہیں',
                ),
                message: _copy(
                  'Try another search or report a problem.',
                  'کوئی اور لفظ تلاش کریں یا مسئلے کی اطلاع دیں۔',
                ),
              )
            else
              for (final faq in filteredFaqs)
                Card(
                  child: ExpansionTile(
                    leading: const Icon(Icons.help_outline),
                    title: Text(_copy(faq.$1, faq.$2)),
                    childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                      LLSpacing.screen,
                      0,
                      LLSpacing.screen,
                      LLSpacing.cardGap,
                    ),
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(_copy(faq.$3, faq.$4)),
                      ),
                    ],
                  ),
                ),
            if (showGuides) ...[
              const SizedBox(height: LLSpacing.cardGap),
              _profileSectionHeading(_copy('Guides', 'رہنمائیاں')),
              LLGlassCard(
                child: Column(
                  children: [
                    _guideRouteRow(
                      Icons.volunteer_activism_outlined,
                      _copy('Donation guide', 'عطیہ دینے کی رہنمائی'),
                      'don',
                    ),
                    _guideRouteRow(
                      Icons.fact_check_outlined,
                      _copy(
                        'Eligibility and centre screening',
                        'اہلیت اور مرکز کی جانچ',
                      ),
                      'elig',
                    ),
                    _guideRouteRow(
                      Icons.policy_outlined,
                      _copy('Terms and privacy', 'شرائط اور رازداری'),
                      'privacy',
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            LLGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _copy('Emergency numbers', 'ہنگامی نمبرز'),
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Text(
                    _copy(
                      'No verified emergency number is configured. Number '
                          'review remains open (OQ-09).',
                      'تصدیق شدہ ہنگامی نمبر ترتیب نہیں دیا گیا۔ نمبر کا '
                          'جائزہ باقی ہے (OQ-09)۔',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.unit),
            _settingsRouteRow(
              Icons.flag_outlined,
              _copy('Report a problem', 'مسئلے کی اطلاع دیں'),
              'G-19',
            ),
          ],
        ),
      ),
    );
  }

  Widget _guideDetailScreen() {
    final guides = <String, _Guide>{
      'don': (
        _copy('Donation guide', 'عطیہ گائیڈ'),
        _copy(
          'A general orientation; follow your blood bank’s instructions.',
          'عمومی رہنمائی؛ اپنے بلڈ بینک کی ہدایات پر عمل کریں۔',
        ),
        [
          (
            _copy('Before you go', 'جانے سے پہلے'),
            _copy(
              'Confirm the request and participating centre details with the '
                  'blood bank.',
              'درخواست اور شریک مرکز کی تفصیلات بلڈ بینک سے تصدیق کریں۔',
            ),
            _copy(
              'Bring any identification the centre requests and ask about its '
                  'process.',
              'مرکز کی مطلوبہ شناخت ساتھ لائیں اور طریقۂ کار پوچھیں۔',
            ),
            _copy('مواد طبی جائزے کا منتظر ہے۔', 'مواد طبی جائزے کا منتظر ہے۔'),
          ),
          (
            _copy('At the centre', 'مرکز پر'),
            _copy(
              'Centre staff will explain the process and complete screening.',
              'مرکز کا عملہ طریقہ سمجھائے گا اور اسکریننگ کرے گا۔',
            ),
            _copy(
              'Answer screening questions honestly; staff decide whether '
                  'donation can proceed.',
              'اسکریننگ سوالات کے سچے جواب دیں؛ عطیہ آگے بڑھانے کا فیصلہ عملہ '
                  'کرے گا۔',
            ),
            _copy('حتمی فیصلہ مرکز کرتا ہے۔', 'حتمی فیصلہ مرکز کرتا ہے۔'),
          ),
          (
            _copy('After donation', 'عطیے کے بعد'),
            _copy(
              'Follow the after-care instructions provided by qualified staff.',
              'اہل عملے کی دی گئی بعد از عطیہ ہدایات پر عمل کریں۔',
            ),
            _copy(
              'Contact your blood bank or clinician if you have concerns.',
              'فکر ہو تو بلڈ بینک یا معالج سے رابطہ کریں۔',
            ),
            _copy(
              'اپنے مرکز کی ہدایات پر عمل کریں۔',
              'اپنے مرکز کی ہدایات پر عمل کریں۔',
            ),
          ),
        ],
      ),
      'elig': (
        _copy('Eligibility guide', 'اہلیت گائیڈ'),
        _copy(
          'App information is not a medical decision or a promise of '
              'eligibility.',
          'ایپ کی معلومات طبی فیصلہ یا اہلیت کی ضمانت نہیں۔',
        ),
        [
          (
            _copy('Before you check', 'چیک سے پہلے'),
            _copy(
              'Requirements can differ by blood bank and may change.',
              'ضروریات بلڈ بینک کے مطابق مختلف اور تبدیل ہو سکتی ہیں۔',
            ),
            _copy(
              'Ask the participating centre for current requirements.',
              'موجودہ تقاضے شریک مرکز سے پوچھیں۔',
            ),
            _copy('حتمی رہنمائی مرکز دے گا۔', 'حتمی رہنمائی مرکز دے گا۔'),
          ),
          (
            _copy('What the app checks', 'ایپ کیا دیکھتی ہے'),
            _copy(
              'Demo may show sample information only; it does not verify your '
                  'health.',
              'ڈیمو صرف نمونہ معلومات دکھا سکتا ہے؛ صحت کی تصدیق نہیں کرتا۔',
            ),
            _copy(
              'Do not rely on a sample result to decide whether to donate.',
              'عطیہ کرنے کا فیصلہ نمونہ نتیجے پر نہ کریں۔',
            ),
            _copy('نمونہ نتیجہ طبی مشورہ نہیں۔', 'نمونہ نتیجہ طبی مشورہ نہیں۔'),
          ),
          (
            _copy('What the centre confirms', 'مرکز کیا تصدیق کرتا ہے'),
            _copy(
              'Qualified centre staff conduct final screening.',
              'مرکز کا اہل عملہ حتمی اسکریننگ کرتا ہے۔',
            ),
            _copy(
              'Follow their advice and ask them about any concerns.',
              'ان کے مشورے پر عمل کریں اور خدشات پوچھیں۔',
            ),
            _copy('مرکز کا فیصلہ حتمی ہے۔', 'مرکز کا فیصلہ حتمی ہے۔'),
          ),
        ],
      ),
      'disc': (
        _copy('Medical disclaimer', 'طبی دستبرداری'),
        _copy(
          'LifeLink coordinates donors and blood banks. It does not give '
              'medical advice.',
          'LifeLink عطیہ دہندگان اور بلڈ بینکوں کو جوڑتا ہے۔ یہ طبی مشورہ '
              'نہیں دیتا۔',
        ),
        [
          (
            _copy('What LifeLink does', 'LifeLink کیا کرتا ہے'),
            _copy(
              'It can share requests and help coordinate with participating '
                  'centres.',
              'یہ درخواستیں بانٹتا اور شریک مراکز سے رابطہ میں مدد کرتا ہے۔',
            ),
            _copy(
              'Demo content is illustrative and may not be current.',
              'ڈیمو مواد صرف مثال ہے اور تازہ نہ بھی ہو۔',
            ),
            _copy('معلومات نمونہ ہیں۔', 'معلومات نمونہ ہیں۔'),
          ),
          (
            _copy('What it does not do', 'LifeLink کیا نہیں کرتا'),
            _copy(
              'It does not diagnose, assess fitness, or replace a clinician '
                  'or blood bank.',
              'یہ تشخیص یا اہلیت کا فیصلہ نہیں کرتا اور معالج یا بلڈ بینک کا '
                  'متبادل نہیں۔',
            ),
            _copy(
              'Seek qualified medical help for health questions or urgent '
                  'care.',
              'صحت یا فوری نگہداشت کے لیے اہل طبی مدد لیں۔',
            ),
            _copy('طبی فیصلہ اہل عملہ کرتا ہے۔', 'طبی فیصلہ اہل عملہ کرتا ہے۔'),
          ),
        ],
      ),
      'terms': (
        _copy('Terms', 'شرائط'),
        _copy(
          'Sample terms summary — legal review is pending.',
          'شرائط کا نمونہ خلاصہ — قانونی جائزہ باقی ہے۔',
        ),
        [
          (
            _copy('Demo use', 'ڈیمو کا استعمال'),
            _copy(
              'This demonstration uses sample content and does not submit '
                  'real requests.',
              'یہ ڈیمو نمونہ مواد استعمال کرتا ہے اور حقیقی درخواست نہیں '
                  'بھیجتا۔',
            ),
            _copy(
              'Do not use it for urgent medical needs.',
              'فوری طبی ضرورت کے لیے استعمال نہ کریں۔',
            ),
            _copy('قانونی جائزہ باقی ہے۔', 'قانونی جائزہ باقی ہے۔'),
          ),
        ],
      ),
      'privacy': (
        _copy('Privacy policy', 'رازداری پالیسی'),
        _copy(
          'Sample privacy summary — review and partner configuration are '
              'pending.',
          'رازداری کا نمونہ خلاصہ — جائزہ اور پارٹنر ترتیب باقی ہے۔',
        ),
        [
          (
            _copy('Demo data', 'ڈیمو ڈیٹا'),
            _copy(
              'Demo preferences are stored on this phone. Demo does not read '
                  'GPS or send SMS or analytics.',
              'ڈیمو ترجیحات اسی فون پر محفوظ ہیں۔ ڈیمو GPS نہیں پڑھتا اور SMS '
                  'یا تجزیاتی ڈیٹا نہیں بھیجتا۔',
            ),
            _copy(
              'Do not enter sensitive real-world information into the '
                  'demonstration.',
              'ڈیمو میں حساس حقیقی معلومات درج نہ کریں۔',
            ),
            _copy('تفصیلات جائزے کے منتظر ہیں۔', 'تفصیلات جائزے کے منتظر ہیں۔'),
          ),
        ],
      ),
    };
    final guide = guides[widget.topic] ?? guides['don']!;
    final chapters = guide.$3;
    return Scaffold(
      appBar: LLAppBar(
        title: guide.$1,
        leading: IconButton(
          tooltip: _copy('Back', 'واپس'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('G-17')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            _demoNotice(),
            const SizedBox(height: 12),
            LLBanner(message: guide.$2, kind: LLBannerKind.info),
            const SizedBox(height: 12),
            for (var i = 0; i < chapters.length; i++)
              Card(
                child: ExpansionTile(
                  leading: CircleAvatar(child: Text('${i + 1}')),
                  title: Text(chapters[i].$1),
                  childrenPadding: const EdgeInsetsDirectional.fromSTEB(
                    16,
                    0,
                    16,
                    16,
                  ),
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(chapters[i].$2),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(chapters[i].$3),
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                        chapters[i].$4,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            _continueButton(
              label: _copy('Back to help', 'مدد پر واپس'),
              onPressed: () => context.go(LLRoutePaths.mobileScreen('G-17')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _reportProblemScreen() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _demoNotice(),
          const SizedBox(height: 14),
          Text(
            _copy('What happened?', 'کیا مسئلہ پیش آیا؟'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final category in const [
                'fake request',
                'misconduct',
                'no-show',
                'privacy issue',
                'bug',
              ])
                ChoiceChip(
                  label: Text(
                    _copy(category, switch (category) {
                      'fake request' => 'جعلی درخواست',
                      'misconduct' => 'نامناسب رویہ',
                      'no-show' => 'عدم حاضری',
                      'privacy issue' => 'رازداری کا مسئلہ',
                      _ => 'بگ',
                    }),
                  ),
                  selected: _reportCategory == category,
                  onSelected: (_) {
                    setState(() => _reportCategory = category);
                    _saveReportDraft();
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _reportDescriptionController,
            onChanged: (_) {
              setState(() {});
              _saveReportDraft();
            },
            minLines: 4,
            maxLines: 8,
            maxLength: 2000,
            decoration: InputDecoration(
              labelText: _copy('Describe the problem', 'مسئلے کی وضاحت کریں'),
              alignLabelWithHint: true,
            ),
          ),
          Text(
            _copy(
              'Image is optional. Demo uploads are not sent.',
              'تصویر اختیاری ہے۔ ڈیمو کی اپ لوڈز نہیں بھیجی جاتیں۔',
            ),
          ),
          const SizedBox(height: 12),
          if (_reportSubmitted)
            LLBanner(
              message: _copy(
                'Sample report saved in this Demo session.',
                'نمونہ رپورٹ اس ڈیمو سیشن میں محفوظ ہے۔',
              ),
              kind: LLBannerKind.success,
            ),
          LLButton(
            label: _reportSubmitted
                ? _copy('Report submitted · Demo', 'رپورٹ جمع · ڈیمو')
                : _copy('Submit report · Demo', 'رپورٹ جمع کریں · ڈیمو'),
            onPressed:
                _reportDescriptionController.text.trim().isEmpty ||
                    _reportSubmitted
                ? null
                : _submitDemoReport,
          ),
          if (_reportSubmitted) ...[
            const SizedBox(height: 8),
            _continueButton(
              label: _copy('View my reports', 'میری رپورٹس دیکھیں'),
              onPressed: () => context.go(LLRoutePaths.mobileScreen('G-20')),
            ),
          ],
        ],
      ),
    ),
  );

  void _saveReportDraft() {
    DemoStoreScope.of(context).setMapValue('reportDraft', {
      'category': _reportCategory,
      'description': _reportDescriptionController.text,
      'submitted': _reportSubmitted,
    });
  }

  void _submitDemoReport() {
    if (_reportSubmitted) return;
    final store = DemoStoreScope.of(context);
    final report = <String, Object?>{
      'id': 'demo-report-${DateTime.now().microsecondsSinceEpoch}',
      'category': _reportCategory,
      'description': _reportDescriptionController.text.trim(),
      'status': 'OPEN',
      'sample': true,
      'submittedAt': DateTime.now().toUtc().toIso8601String(),
      'localOnly': true,
    };
    store.appendMap('reports', report);
    setState(() => _reportSubmitted = true);
    _saveReportDraft();
  }

  Widget _myReportsScreen() => Scaffold(
    appBar: LLAppBar(title: _title),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          _demoNotice(),
          const SizedBox(height: 14),
          LLGlassCard(
            child: Row(
              children: [
                const Icon(Icons.flag_outlined, color: LLColors.lifeRed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    _copy(
                      'Sample reports · no reporter details shown',
                      'نمونہ رپورٹس · اطلاع دینے والے کی '
                          'تفصیل نہیں دکھائی جاتی',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          ..._savedReports(),
          const SizedBox(height: 16),
          _continueButton(
            label: _copy('Report a problem', 'مسئلے کی اطلاع دیں'),
            onPressed: () => context.go(LLRoutePaths.mobileScreen('G-19')),
          ),
        ],
      ),
    ),
  );

  List<Widget> _savedReports() {
    final reports = DemoStoreScope.of(context).listValue('reports');
    if (reports.isEmpty) {
      return [
        LLEmptyState(
          title: _copy('No reports yet', 'ابھی کوئی رپورٹ نہیں'),
          message: _copy(
            'Reports you submit in Demo are saved on this device only.',
            'ڈیمو میں جمع کرائی گئی رپورٹس صرف اس ڈیوائس پر محفوظ ہوتی ہیں۔',
          ),
          icon: Icons.flag_outlined,
        ),
      ];
    }
    return [
      for (final report in reports.reversed)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _reportStatusCard(
            report['status'] as String? ?? 'OPEN',
            _copy(
              'Sample report · ${report['category'] ?? 'other'}',
              'نمونہ رپورٹ · ${report['category'] ?? 'دیگر'}',
            ),
            _copy(
              'Saved locally in Demo; it was not sent for review.',
              'ڈیمو میں مقامی طور پر محفوظ؛ جائزے کے لیے نہیں بھیجی گئی۔',
            ),
          ),
        ),
    ];
  }

  Widget _reportStatusCard(String status, String title, String outcome) =>
      LLCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.timeline, color: LLColors.deepCrimson),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: LLColors.pearlMist,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status == 'OPEN'
                        ? _copy('Saved locally · OPEN', 'مقامی محفوظ · کھلی')
                        : _copy('Status unavailable', 'حالت دستیاب نہیں'),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(outcome),
          ],
        ),
      );

  Widget _updateRequiredScreen() => PopScope(
    canPop: false,
    child: Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(LLSpacing.screen),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _heroMark(
                  Icons.system_update_alt,
                  _copy('Update required', 'اپ ڈیٹ ضروری ہے'),
                  size: 200,
                ),
                const SizedBox(height: 22),
                Text(
                  _copy(
                    'Update LifeLink to continue',
                    'جاری رکھنے کے لیے LifeLink اپ ڈیٹ کریں',
                  ),
                  style: Theme.of(context).textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _copy(
                    'Version information is a sample '
                        'configuration in this Demo build.',
                    'اس ڈیمو میں ورژن کی معلومات نمونہ ترتیب ہے۔',
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                LLButton(
                  label: _copy('Open app store', 'ایپ اسٹور کھولیں'),
                  icon: Icons.open_in_new,
                  onPressed: _showStoreNotConfigured,
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _showStoreNotConfigured() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        _copy('Store link not configured', 'اسٹور لنک ترتیب نہیں دیا گیا'),
      ),
      content: Text(
        _copy(
          'The store listing is a release configuration.',
          'اسٹور لسٹنگ ریلیز کی ترتیب ہے۔',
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

  Future<void> _refreshConnectivity() async {
    setState(() => _checkingConnectivity = true);
    await DemoStoreScope.of(context).refreshConnectivity();
    if (mounted) setState(() => _checkingConnectivity = false);
  }

  Widget _systemStatesScreen() {
    final store = DemoStoreScope.of(context);
    final connectivity = store.value('networkOnline') as bool?;
    final state = widget.state != 'success'
        ? widget.state
        : _checkingConnectivity || connectivity == null
        ? 'checking'
        : connectivity
        ? 'online'
        : 'offline';
    final queued = store
        .listValue('outbox')
        .where((item) => item['state'] == 'queued')
        .toList();
    final details = switch (state) {
      'offline' => (
        Icons.wifi_off,
        _copy('You are offline', 'آپ آف لائن ہیں'),
        _copy(
          'Cached essentials and queued actions remain available.',
          'محفوظ ضروری معلومات اور قطار میں لگی کارروائیاں دستیاب رہتی ہیں۔',
        ),
      ),
      'checking' => (
        Icons.wifi_find,
        _copy('Checking connection', 'کنکشن چیک ہو رہا ہے'),
        _copy(
          'Testing network reachability on this device.',
          'اس ڈیوائس پر نیٹ ورک رسائی کی جانچ ہو رہی ہے۔',
        ),
      ),
      'online' => (
        Icons.wifi,
        _copy('Connection detected', 'کنکشن موجود ہے'),
        _copy(
          'Demo mode is local-only. Queued actions are not sent to a '
              'live service.',
          'ڈیمو صرف مقامی ہے۔ قطار میں لگی کارروائیاں لائیو سروس کو نہیں '
              'بھیجی جاتیں۔',
        ),
      ),
      'maintenance' => (
        Icons.build_circle_outlined,
        _copy('Service maintenance', 'سروس کی دیکھ بھال جاری ہے'),
        _copy(
          'Some services are temporarily unavailable. Try again later.',
          'کچھ سروسز عارضی طور پر دستیاب نہیں۔ بعد میں دوبارہ کوشش کریں۔',
        ),
      ),
      'no-access' => (
        Icons.lock_outline,
        _copy('No access', 'رسائی نہیں'),
        _copy(
          'This account cannot open this screen.',
          'یہ اکاؤنٹ اس اسکرین تک رسائی نہیں رکھتا۔',
        ),
      ),
      'not-found' => (
        Icons.search_off,
        _copy('Page not found', 'صفحہ نہیں ملا'),
        _copy(
          'This page is not available. Return to the welcome screen.',
          'یہ صفحہ دستیاب نہیں۔ خوش آمدید اسکرین پر واپس جائیں۔',
        ),
      ),
      'error' => (
        Icons.error_outline,
        _copy('Something went wrong', 'کچھ غلط ہو گیا'),
        _copy(
          'No changes were saved. Try again when connected.',
          'کوئی تبدیلی محفوظ نہیں ہوئی۔ منسلک ہونے پر دوبارہ کوشش کریں۔',
        ),
      ),
      _ => (
        Icons.info_outline,
        _copy('System status is not connected', 'سسٹم کی حالت منسلک نہیں'),
        _copy(
          'This Demo build does not check live service status.',
          'یہ ڈیمو لائیو سروس کی حالت نہیں دیکھتا۔',
        ),
      ),
    };
    return Scaffold(
      appBar: LLAppBar(title: _title),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            _heroMark(details.$1, details.$2, size: 172),
            const SizedBox(height: 20),
            Text(
              details.$2,
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(details.$3, textAlign: TextAlign.center),
            if (state == 'offline' || queued.isNotEmpty) ...[
              const SizedBox(height: 18),
              LLCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_copy('Queued actions', 'قطار میں کارروائیاں')} · '
                      '${queued.length}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    if (queued.isEmpty)
                      Text(
                        _copy(
                          'No actions are waiting to sync.',
                          'سنک کے لیے کوئی کارروائی زیرِ انتظار نہیں۔',
                        ),
                      )
                    else
                      for (final action in queued)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.sync_problem_outlined),
                          title: Text(
                            action['action'] as String? ?? 'Sample action',
                          ),
                          subtitle: Text(
                            _copy(
                              'Saved locally · awaiting a live backend',
                              'مقامی طور پر محفوظ · لائیو بیک اینڈ کا انتظار',
                            ),
                          ),
                        ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            if (state == 'no-access' || state == 'not-found')
              _continueButton(
                label: _copy('Return to welcome', 'خوش آمدید پر واپس'),
                onPressed: () => context.go(LLRoutePaths.mobileScreen('G-04')),
              )
            else
              LLButton(
                label: _copy(
                  _checkingConnectivity
                      ? 'Checking…'
                      : 'Check connection again',
                  _checkingConnectivity
                      ? 'جانچ جاری ہے…'
                      : 'کنکشن دوبارہ چیک کریں',
                ),
                variant: LLButtonVariant.outline,
                onPressed: _checkingConnectivity
                    ? null
                    : widget.state == 'success'
                    ? () => unawaited(_refreshConnectivity())
                    : _showDemoRetryNotice,
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDemoRetryNotice() => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(_copy('Demo mode', 'ڈیمو موڈ')),
      content: Text(
        _copy(
          'No live service is connected. Nothing was sent; '
              'try again when connected.',
          'لائیو سروس منسلک نہیں۔ کچھ بھی نہیں بھیجا گیا؛ '
              'منسلک ہونے پر دوبارہ کوشش کریں۔',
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

  Widget _phoneScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _authHeader(
            step: _copy('Step 1 of 4', 'مرحلہ 1 از 4'),
            title: _copy(
              'Enter your mobile number',
              'اپنا موبائل نمبر درج کریں',
            ),
            subtitle: _copy(
              'We will send a 6-digit code',
              'ہم 6 ہندسوں کا کوڈ بھیجیں گے',
            ),
            progress:
                _phone.replaceAll(RegExp(r'\D'), '').length.clamp(0, 10) / 40,
            backTo: 'G-04',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                26,
                LLSpacing.screen,
                24,
              ),
              children: [
                _demoNotice(),
                const SizedBox(height: 20),
                _phoneNumberField(),
                const SizedBox(height: 14),
                Text(
                  _copy(
                    'We use your number only to verify you. '
                        'It is shared with a requester only after you '
                        'accept their request.',
                    'آپ کا نمبر صرف تصدیق کے لیے استعمال ہوتا ہے۔ '
                        'درخواست گزار سے یہ صرف آپ کی منظوری کے بعد '
                        'شیئر ہوتا ہے۔',
                  ),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: _showDemoRetryNotice,
                  icon: const Icon(Icons.help_outline),
                  label: Text(_copy('Need help?', 'مدد چاہیے؟')),
                  style: TextButton.styleFrom(
                    alignment: AlignmentDirectional.centerStart,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              LLSpacing.screen,
              8,
              LLSpacing.screen,
              14,
            ),
            child: _continueButton(
              label: _copy(
                MediaQuery.textScalerOf(context).scale(1) > 1.5
                    ? 'Demo'
                    : 'Continue · Demo',
                'ڈیمو پر جاری رکھیں',
              ),
              onPressed: _submitPhone,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _phoneNumberField() {
    final prefix = Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(LLRadii.input),
        border: Border.all(color: Theme.of(context).colorScheme.outline),
      ),
      child: const Center(
        child: Text('+92', style: TextStyle(fontWeight: FontWeight.w800)),
      ),
    );
    final input = TextField(
      key: const ValueKey('phone-input'),
      keyboardType: TextInputType.phone,
      autofillHints: const [AutofillHints.telephoneNumber],
      textDirection: TextDirection.ltr,
      onChanged: (value) => setState(() {
        _phone = value;
        _phoneError = null;
      }),
      decoration: InputDecoration(
        labelText: _copy('Mobile number', 'موبائل نمبر'),
        hintText: '3XX XXX XXXX',
        errorText: _phoneError,
      ),
    );
    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(alignment: AlignmentDirectional.centerStart, child: prefix),
          const SizedBox(height: 8),
          input,
        ],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        prefix,
        const SizedBox(width: 8),
        Expanded(child: input),
      ],
    );
  }

  void _submitPhone() {
    final digits = _phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 10) {
      setState(
        () => _phoneError = _copy(
          'Enter a 10-digit mobile '
              'number after +92.',
          '${ltrIsolate('+92')} کے بعد 10 ہندسوں کا '
              'موبائل نمبر درج '
              'کریں۔',
        ),
      );
      return;
    }
    context.go(LLRoutePaths.mobileScreen('G-06'));
  }

  Widget _otpScreen() => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Column(
        children: [
          _authHeader(
            step: _copy('Step 2 of 4', 'مرحلہ 2 از 4'),
            title: _copy('Enter the 6-digit code', '6 ہندسوں کا کوڈ درج کریں'),
            progress: .25 + _otp.length.clamp(0, 6) / 24,
            backTo: 'G-05',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(
                LLSpacing.screen,
                24,
                LLSpacing.screen,
                20,
              ),
              children: [
                Builder(
                  builder: (context) {
                    final destination = _phone.isEmpty
                        ? _copy('Demo verification', 'ڈیمو تصدیق')
                        : _copy('Sent to $_sentTo', '$_sentTo پر بھیجا گیا');
                    final change = TextButton(
                      onPressed: () =>
                          context.go(LLRoutePaths.mobileScreen('G-05')),
                      child: Text(_copy('Change number', 'نمبر تبدیل کریں')),
                    );
                    if (MediaQuery.textScalerOf(context).scale(1) > 1.5) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(destination), change],
                      );
                    }
                    return Row(
                      children: [
                        Expanded(child: Text(destination)),
                        change,
                      ],
                    );
                  },
                ),
                const SizedBox(height: 14),
                Semantics(
                  label: _copy(
                    'Six-digit verification code',
                    'چھ ہندسوں کا تصدیقی کوڈ',
                  ),
                  textField: true,
                  child: SizedBox(
                    height: 62,
                    child: Stack(
                      children: [
                        ExcludeSemantics(
                          child: Row(
                            children: List.generate(6, (index) {
                              final digit = index < _otp.length
                                  ? _otp[index]
                                  : '';
                              final active = index == _otp.length;
                              return Expanded(
                                child: Padding(
                                  padding: EdgeInsetsDirectional.only(
                                    end: index == 5 ? 0 : 6,
                                  ),
                                  child: AnimatedContainer(
                                    duration: LLMotion.fast,
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.surface,
                                      borderRadius: BorderRadius.circular(
                                        LLRadii.input,
                                      ),
                                      border: Border.all(
                                        color: active
                                            ? LLColors.lifeRed
                                            : Theme.of(
                                                context,
                                              ).colorScheme.outline,
                                        width: active ? 2 : 1,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        digit,
                                        style: Theme.of(
                                          context,
                                        ).textTheme.titleLarge,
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
                            textDirection: TextDirection.ltr,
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
                if (_otpError != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    _otpError!,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: LLColors.lifeRed),
                    semanticsLabel: _otpError,
                  ),
                ],
                const SizedBox(height: 18),
                LLBanner(
                  message: _copy(
                    'Demo OTP: 246810 · sample code only; no SMS is sent.',
                    'ڈیمو OTP: 246810 · صرف نمونہ کوڈ؛ '
                        'کوئی SMS نہیں بھیجا جاتا۔',
                  ),
                  kind: LLBannerKind.info,
                ),
                const SizedBox(height: 14),
                Text(
                  _copy(
                    'SMS delivery is not configured in this Demo build. '
                        'No code was sent.',
                    'اس ڈیمو میں SMS سروس ترتیب نہیں دی گئی۔ '
                        'کوئی کوڈ نہیں بھیجا گیا۔',
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              LLSpacing.screen,
              8,
              LLSpacing.screen,
              14,
            ),
            child: LLButton(
              label: _copy('Verify', 'تصدیق کریں'),
              onPressed: _verifyOtp,
            ),
          ),
        ],
      ),
    ),
  );

  void _verifyOtp() {
    if (_otp != '246810') {
      setState(
        () => _otpError = _otp.length != 6
            ? _copy('Enter all 6 digits.', 'تمام 6 ہندسے درج کریں۔')
            : _copy(
                'That is not the Demo code. Enter 246810.',
                'یہ ڈیمو کوڈ نہیں۔ 246810 درج کریں۔',
              ),
      );
      return;
    }
    context.go(LLRoutePaths.mobileScreen('G-07'));
  }

  Widget _authHeader({
    required String step,
    required String title,
    required double progress,
    required String backTo,
    String? subtitle,
  }) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [LLColors.deepCrimson, LLColors.deepShadow],
      ),
      borderRadius: BorderRadius.vertical(
        bottom: Radius.circular(LLRadii.sheetTop),
      ),
      boxShadow: [
        BoxShadow(
          color: LLColors.redGlowShadow,
          blurRadius: 22,
          offset: Offset(0, 8),
        ),
      ],
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          LLSpacing.screen,
          12,
          LLSpacing.screen,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton.filledTonal(
                  tooltip: _copy('Back', 'واپس'),
                  onPressed: () =>
                      context.go(LLRoutePaths.mobileScreen(backTo)),
                  icon: const Icon(Icons.arrow_back),
                  style: IconButton.styleFrom(
                    foregroundColor: LLColors.pureWhite,
                    backgroundColor: LLColors.pureWhite.withValues(alpha: .12),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    step,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: LLColors.pureWhite,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Builder(
              builder: (context) {
                final largeText =
                    MediaQuery.textScalerOf(context).scale(1) > 1.5;
                final copy = _authHeaderCopy(title, subtitle);
                if (largeText) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 76,
                        height: 104,
                        child: _continuityDrop(progress: progress),
                      ),
                      const SizedBox(height: 12),
                      copy,
                    ],
                  );
                }
                return Row(
                  children: [
                    SizedBox(
                      width: 104,
                      height: 140,
                      child: _continuityDrop(progress: progress),
                    ),
                    const SizedBox(width: 16),
                    Expanded(child: copy),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    ),
  );

  Widget _authHeaderCopy(String title, String? subtitle) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          color: LLColors.pureWhite,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
      if (subtitle != null) ...[
        const SizedBox(height: 8),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: LLColors.pureWhite.withValues(alpha: .9),
          ),
        ),
      ],
    ],
  );

  Widget _continuityDrop({required double progress}) => CustomPaint(
    painter: _ContinuityDropPainter(progress),
    child: const Center(
      child: Icon(Icons.favorite, color: LLColors.pureWhite, size: 27),
    ),
  );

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
              _copy('Demo mode · sample data', 'ڈیمو موڈ · نمونہ ڈیٹا'),
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    ),
  );

  Widget _continueButton({
    String? label,
    VoidCallback? onPressed,
    IconData? icon,
    double? borderRadius,
    bool expanded = false,
  }) => LLButton(
    label: label ?? _copy('Continue', 'جاری رکھیں'),
    icon: icon,
    borderRadius: borderRadius,
    expanded: expanded,
    onPressed:
        onPressed ??
        () => context.go(LLRoutePaths.mobileScreen(widget.screenId)),
  );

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

class _ContinuityDropPainter extends CustomPainter {
  const _ContinuityDropPainter(this.progress);
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * .5, 5)
      ..cubicTo(
        size.width * .36,
        size.height * .25,
        size.width * .08,
        size.height * .48,
        size.width * .08,
        size.height * .65,
      )
      ..cubicTo(
        size.width * .08,
        size.height * .9,
        size.width * .28,
        size.height - 4,
        size.width * .5,
        size.height - 4,
      )
      ..cubicTo(
        size.width * .72,
        size.height - 4,
        size.width * .92,
        size.height * .9,
        size.width * .92,
        size.height * .65,
      )
      ..cubicTo(
        size.width * .92,
        size.height * .48,
        size.width * .64,
        size.height * .25,
        size.width * .5,
        5,
      )
      ..close();
    canvas
      ..drawShadow(path, LLColors.lifeRed.withValues(alpha: .55), 14, true)
      ..save()
      ..clipPath(path)
      ..drawPath(
        path,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              LLColors.redTint50,
              LLColors.lifeRed,
              LLColors.deepCrimson,
            ],
          ).createShader(Offset.zero & size),
      );
    final level = size.height * (1 - progress.clamp(0, 1));
    final liquid = Path()
      ..moveTo(0, level)
      ..quadraticBezierTo(size.width * .5, level - 6, size.width, level)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas
      ..drawPath(
        liquid,
        Paint()
          ..shader = const LinearGradient(
            colors: [LLColors.lifeRed, LLColors.deepCrimson],
          ).createShader(Offset.zero & size),
      )
      ..restore()
      ..drawPath(
        path,
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .9)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    for (var tick = 1; tick <= 4; tick++) {
      final y = size.height * (.2 + tick * .15);
      canvas.drawLine(
        Offset(size.width * .91, y),
        Offset(size.width, y),
        Paint()
          ..color = LLColors.pureWhite.withValues(alpha: .8)
          ..strokeWidth = 1.5,
      );
    }
    final shine = Path()
      ..moveTo(size.width * .32, size.height * .35)
      ..quadraticBezierTo(
        size.width * .2,
        size.height * .5,
        size.width * .28,
        size.height * .63,
      );
    canvas.drawPath(
      shine,
      Paint()
        ..color = LLColors.pureWhite.withValues(alpha: .8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _ContinuityDropPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
