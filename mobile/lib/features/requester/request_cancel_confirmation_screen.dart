import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-012 and UX-011: confirm or keep a local Demo request.
class RequestCancelConfirmationScreen extends StatefulWidget {
  const RequestCancelConfirmationScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequestCancelConfirmationScreen> createState() =>
      _RequestCancelConfirmationScreenState();
}

class _RequestCancelConfirmationScreenState
    extends State<RequestCancelConfirmationScreen> {
  Map<String, Object?> _request = <String, Object?>{};
  bool _hydrated = false;
  bool _loading = false;
  String? _error;
  late String _viewState = widget.state;

  static const _notCancelable = {
    'fulfilled',
    'cancelled',
    'rejected',
    'expired',
    'closed',
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _request = store.mapValue('activeRequest');
    _hydrated = true;
  }

  @override
  void didUpdateWidget(covariant RequestCancelConfirmationScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state != widget.state) _viewState = widget.state;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded || _viewState == 'loading') {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('cancelRequestTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 300, radius: LLRadii.card),
        ),
      );
    }
    final request = _request.isEmpty
        ? store.mapValue('activeRequest')
        : _request;
    if (_viewState == 'error') return _errorView(l10n);
    if (request.isEmpty || _viewState == 'empty') return _emptyView(l10n);
    final status = request['state'] as String? ?? widget.state;
    final canceled = status == 'cancelled';
    final canCancel = !_notCancelable.contains(status);
    final group = request['bloodGroup'] as String? ?? 'A+';
    final units = request['units'] as int? ?? 1;
    final hospital =
        request['hospital'] as String? ?? l10n.text('requesterSampleHospital1');

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('cancelRequestTitle'),
        leading: IconButton(
          tooltip: l10n.text('statusTimelineTitle'),
          onPressed: () =>
              context.go(LLRoutePaths.mobileScreen('R-07?state=$status')),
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
            if (_viewState == 'offline') ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: l10n.text('cancelRequestOffline'),
                kind: LLBannerKind.offline,
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            _requestSummary(
              l10n,
              group: group,
              units: units,
              hospital: hospital,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            if (canceled)
              _cancelledCard(l10n)
            else if (!canCancel)
              LLBanner(
                message: l10n.text('cancelRequestUnavailable'),
                kind: LLBannerKind.info,
              )
            else ...[
              LLCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.info_outline, color: LLColors.deepCrimson),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(child: Text(l10n.text('cancelRequestIntro'))),
                  ],
                ),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              LLButton(
                label: l10n.text('cancelRequestOpenConfirm'),
                icon: Icons.cancel_outlined,
                variant: LLButtonVariant.destructive,
                onPressed: _loading ? null : _showConfirmation,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: LLSpacing.cardGap),
              _validation(_error!),
            ],
          ],
        ),
      ),
    );
  }

  Widget _errorView(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('cancelRequestTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            LLBanner(
              message: l10n.text('cancelRequestError'),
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

  Widget _emptyView(AppLocalizations l10n) => Scaffold(
    appBar: LLAppBar(title: l10n.text('cancelRequestTitle')),
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LLSpacing.screen),
        child: LLEmptyState(
          title: l10n.text('cancelRequestNoRequest'),
          message: l10n.text('cancelRequestUnavailable'),
        ),
      ),
    ),
  );

  Widget _requestSummary(
    AppLocalizations l10n, {
    required String group,
    required int units,
    required String hospital,
  }) => LLCard(
    child: Row(
      children: [
        const Icon(Icons.confirmation_number_outlined, color: LLColors.lifeRed),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${ltrIsolate(group)} · $units ${l10n.text('unitsLabel')}',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              Text(hospital, maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _cancelledCard(AppLocalizations l10n) => LLCard(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.check_circle_outline, color: LLColors.lifeRed),
        const SizedBox(width: LLSpacing.cardGap),
        Expanded(child: Text(l10n.text('cancelRequestSaved'))),
      ],
    ),
  );

  Widget _validation(String message) => Semantics(
    liveRegion: true,
    child: Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.error,
        fontWeight: FontWeight.w700,
      ),
    ),
  );

  Future<void> _showConfirmation() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.screen),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.text('cancelRequestConfirmTitle'),
                style: Theme.of(
                  sheetContext,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              Text(l10n.text('cancelRequestConsequence')),
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: l10n.text('cancelRequestDemoNoNotify'),
                kind: LLBannerKind.info,
              ),
              const SizedBox(height: LLSpacing.cardGap),
              LLButton(
                label: l10n.text('cancelRequestKeep'),
                icon: Icons.arrow_back,
                variant: LLButtonVariant.outline,
                onPressed: () => Navigator.of(sheetContext).pop(false),
              ),
              const SizedBox(height: LLSpacing.unit),
              LLButton(
                label: l10n.text('cancelRequestConfirmButton'),
                icon: Icons.cancel_outlined,
                variant: LLButtonVariant.destructive,
                onPressed: () => Navigator.of(sheetContext).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (confirmed == true) await _cancelLocally();
  }

  Future<void> _cancelLocally() async {
    final store = DemoStoreScope.of(context);
    final status = _request['state'] as String? ?? 'submitted';
    if (_notCancelable.contains(status)) {
      setState(
        () => _error = AppLocalizations.of(
          context,
        ).text('cancelRequestUnavailable'),
      );
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    await Future<void>.delayed(const Duration(milliseconds: 120));
    if (!mounted) return;
    final updated = {
      ..._request,
      'state': 'cancelled',
      'cancelledAt': DateTime.now().toUtc().toIso8601String(),
      'sample': true,
    };
    final key = updated['idempotencyKey'];
    final requests = store.listValue('requests');
    store
      ..setValue('activeRequest', updated)
      ..setValue('requests', [
        for (final request in requests)
          if (request['idempotencyKey'] == key && key != null)
            updated
          else
            request,
      ]);
    setState(() {
      _request = updated;
      _loading = false;
      _viewState = 'success';
    });
  }
}
