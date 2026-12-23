import 'package:material_ui/material_ui.dart';

import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-INV-012: sample-only stock status cards; no live inventory is claimed.
class RequestBloodBankStockScreen extends StatefulWidget {
  const RequestBloodBankStockScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequestBloodBankStockScreen> createState() =>
      _RequestBloodBankStockScreenState();
}

class _RequestBloodBankStockScreenState
    extends State<RequestBloodBankStockScreen> {
  late String _viewState = widget.state;
  late final DateTime _sampleUpdatedAt = DateTime.now();

  @override
  void didUpdateWidget(covariant RequestBloodBankStockScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _viewState = widget.state;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_viewState == 'loading') {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('bloodBankStockTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 360, radius: LLRadii.card),
        ),
      );
    }
    if (_viewState == 'empty') return _emptyState(l10n);
    if (_viewState == 'error') return _errorState(l10n);

    final updatedMinutes = DateTime.now()
        .difference(_sampleUpdatedAt)
        .inMinutes
        .clamp(0, 999999);
    final updateLabel =
        '${l10n.text('stockUpdatedPrefix')} $updatedMinutes '
        '${l10n.text('stockMinutesAgo')} · '
        '${l10n.text('requesterSampleLabel')}';
    return Scaffold(
      appBar: LLAppBar(title: l10n.text('bloodBankStockTitle')),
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
              message: l10n.text('stockSampleDisclaimer'),
              kind: LLBannerKind.info,
            ),
            if (_viewState == 'offline') ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: l10n.text('stockOfflineNotice'),
                kind: LLBannerKind.offline,
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            Text(
              l10n.text('bloodBankStockTitle'),
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: LLSpacing.unit),
            Text(updateLabel),
            const SizedBox(height: LLSpacing.cardGap),
            _bankCard(
              l10n,
              name: l10n.text('samplePartnerBankA'),
              age: _StockAge.fresh,
              statuses: const {'A+': 'OK', 'B+': 'LOW', 'O-': 'OUT'},
            ),
            const SizedBox(height: LLSpacing.cardGap),
            _bankCard(
              l10n,
              name: l10n.text('samplePartnerBankB'),
              age: _StockAge.stale,
              statuses: const {'A+': 'LOW', 'B+': 'OK', 'O-': 'OUT'},
            ),
          ],
        ),
      ),
    );
  }

  Widget _bankCard(
    AppLocalizations l10n, {
    required String name,
    required _StockAge age,
    required Map<String, String> statuses,
  }) => LLCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.account_balance_outlined, color: LLColors.lifeRed),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(
              child: Text(
                name,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (age == _StockAge.stale)
              _ageBadge(l10n.text('stockUnverifiedLabel')),
          ],
        ),
        const SizedBox(height: LLSpacing.unit),
        Text(
          age == _StockAge.fresh
              ? l10n.text('stockUpdatedNow')
              : l10n.text('stockOlderThanDay'),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const Divider(height: LLSpacing.screen),
        for (final entry in statuses.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: LLSpacing.unit),
            child: Row(
              children: [
                SizedBox(
                  width: 52,
                  child: Text(
                    '\u2066${entry.key}\u2069',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Expanded(
                  child: _StockStatusPill(
                    label: _statusLabel(l10n, entry.value),
                    status: entry.value,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: LLSpacing.unit),
        LLButton(
          label: l10n.text('callSampleBank'),
          icon: Icons.phone_outlined,
          variant: LLButtonVariant.outline,
          onPressed: () => _showCallNotice(l10n, name),
        ),
      ],
    ),
  );

  Widget _ageBadge(String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: LLColors.pearlMist,
      borderRadius: BorderRadius.circular(LLRadii.pill),
      border: Border.all(color: LLColors.deepCrimson.withValues(alpha: .3)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.help_outline, size: 15, color: LLColors.deepCrimson),
        const SizedBox(width: LLSpacing.unit),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: LLColors.deepCrimson,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );

  String _statusLabel(AppLocalizations l10n, String status) => switch (status) {
    'LOW' => l10n.text('stockLow'),
    'OUT' => l10n.text('stockOut'),
    _ => l10n.text('stockOk'),
  };

  Widget _emptyState(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('bloodBankStockTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: LLEmptyState(
          title: l10n.text('stockEmptyTitle'),
          message: l10n.text('stockEmptyBody'),
        ),
      ),
    ),
  );

  Widget _errorState(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('bloodBankStockTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LLBanner(
              message: l10n.text('stockError'),
              kind: LLBannerKind.error,
            ),
            TextButton.icon(
              onPressed: () => setState(() => _viewState = 'success'),
              icon: const Icon(Icons.refresh),
              label: Text(l10n.text('activityTryAgain')),
            ),
          ],
        ),
      ),
    ),
  );

  Future<void> _showCallNotice(AppLocalizations l10n, String bank) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(bank),
        content: Text(l10n.text('stockCallDemoOnly')),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.text('stockClose')),
          ),
        ],
      ),
    );
  }
}

enum _StockAge { fresh, stale }

class _StockStatusPill extends StatelessWidget {
  const _StockStatusPill({required this.label, required this.status});

  final String label;
  final String status;

  @override
  Widget build(BuildContext context) {
    final icon = switch (status) {
      'LOW' => Icons.warning_amber_outlined,
      'OUT' => Icons.remove_circle_outline,
      _ => Icons.check_circle_outline,
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(minHeight: 32),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(LLRadii.pill),
          border: Border.all(color: LLColors.redTint25.withValues(alpha: .45)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: LLColors.deepCrimson),
            const SizedBox(width: LLSpacing.unit),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }
}
