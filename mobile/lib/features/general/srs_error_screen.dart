import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// AREENA_BRIEF 7.8: calm, specific SRS-coded failure guidance.
class SrsErrorScreen extends StatelessWidget {
  const SrsErrorScreen({super.key, required this.code});

  final String code;

  static const _bodyKeys = <String, String>{
    'UNITS_EXCEEDED': 'srsErrorUnitsExceeded',
    'AUTH_LOCKED': 'srsErrorAuthLocked',
    'QR_INVALID': 'srsErrorQrInvalid',
    'QR_EXPIRED': 'srsErrorQrExpired',
    'RATE_LIMITED': 'srsErrorRateLimited',
    'INVALID_STATE_TRANSITION': 'srsErrorInvalidTransition',
  };

  String get _normalizedCode => code.toUpperCase();
  String get _bodyKey => _bodyKeys[_normalizedCode] ?? 'srsErrorGenericBody';
  String get _displayCode =>
      _bodyKeys.containsKey(_normalizedCode) ? _normalizedCode : 'UNKNOWN';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: const LLAppBar(title: 'LifeLink'),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            const SizedBox(height: LLSpacing.screen),
            const Icon(
              Icons.info_outline_rounded,
              size: LLSpacing.heroIcon,
              color: LLColors.lifeRed,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Text(
              l10n.text('srsErrorTitle'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLGlassCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _displayCode,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: .5,
                    ),
                  ),
                  const SizedBox(height: LLSpacing.unit),
                  Text(l10n.text(_bodyKey)),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLButton(
              label: l10n.text('srsErrorBack'),
              icon: Icons.arrow_back,
              variant: LLButtonVariant.outline,
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go(LLRoutePaths.mobileScreen('G-17'));
                }
              },
            ),
            const SizedBox(height: LLSpacing.unit),
            TextButton.icon(
              onPressed: () => context.go(LLRoutePaths.mobileScreen('G-17')),
              icon: const Icon(Icons.help_outline),
              label: Text(l10n.text('srsErrorHelp')),
            ),
          ],
        ),
      ),
    );
  }
}
