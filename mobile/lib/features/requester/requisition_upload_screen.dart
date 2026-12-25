import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-006: Demo-safe requisition attachment and privacy guidance.
/// This screen never opens a real camera or uploads a real file.
class RequisitionUploadScreen extends StatefulWidget {
  const RequisitionUploadScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<RequisitionUploadScreen> createState() =>
      _RequisitionUploadScreenState();
}

class _RequisitionUploadScreenState extends State<RequisitionUploadScreen> {
  bool _attached = false;
  bool _hydrated = false;
  String _status = '';
  Map<String, Object?> _draft = <String, Object?>{};

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    final draft = store.mapValue('requestDraft');
    _draft = draft;
    _attached = draft['documentAttached'] as bool? ?? false;
    _status = widget.state == 'success' ? '' : widget.state;
    _hydrated = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final requestDetails = [
      ltrIsolate(_draft['bloodGroup'] as String? ?? '—'),
      _componentName(l10n, _draft['component'] as String?),
      '${_draft['units'] as int? ?? 1} ${l10n.text('unitsLabel')}',
    ].join(' · ');
    final hospital = _draft['hospital'] as String? ?? '';
    final errorText = switch (_status) {
      'too large' => l10n.text('documentSizeError'),
      'unsupported' => l10n.text('documentTypeError'),
      'failed' => l10n.text('error'),
      'camera denied' => l10n.text('documentDemoNote'),
      'uploading' => l10n.text('loading'),
      'uploaded' || 'captured' => l10n.text('documentAttached'),
      'skipped' || 'document pending' => l10n.text('documentPending'),
      _ => '',
    };
    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('requisitionTitle'),
        leading: IconButton(
          tooltip: l10n.text('needBloodTitle'),
          onPressed: () => context.go(LLRoutePaths.mobileScreen('R-02')),
          icon: const Icon(Icons.arrow_back),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(LLSpacing.screen),
          children: [
            LLBanner(
              message: l10n.text('requesterSampleLabel'),
              kind: LLBannerKind.info,
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.text('requestSummary'),
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  Text(requestDetails),
                  if (hospital.isNotEmpty) Text(hospital),
                ],
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            Container(
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(LLRadii.card),
                gradient: const RadialGradient(
                  colors: [LLColors.redTint25, LLColors.deepCrimson],
                ),
              ),
              child: Center(
                child: Container(
                  width: 224,
                  padding: const EdgeInsets.all(LLSpacing.cardGap),
                  decoration: BoxDecoration(
                    color: LLColors.pureWhite,
                    borderRadius: BorderRadius.circular(LLRadii.card),
                    boxShadow: const [
                      BoxShadow(
                        color: LLColors.shadowSoft,
                        blurRadius: 20,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        size: 40,
                        color: LLColors.lifeRed,
                      ),
                      const SizedBox(height: LLSpacing.unit),
                      Text(
                        l10n.text('requesterSampleLabel'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: LLColors.deepShadow,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const Divider(height: LLSpacing.heroIcon / 2),
                      const Icon(
                        Icons.horizontal_rule,
                        color: LLColors.redTint25,
                      ),
                      const SizedBox(height: LLSpacing.unit),
                      Text(
                        _attached
                            ? l10n.text('documentAttached')
                            : l10n.text('documentPending'),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: LLColors.deepShadow,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            LLCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.text('requisitionPrivate')),
                  const SizedBox(height: LLSpacing.unit),
                  Text(
                    l10n.text('documentDemoNote'),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            if (errorText.isNotEmpty) ...[
              const SizedBox(height: LLSpacing.cardGap),
              LLBanner(
                message: errorText,
                kind:
                    _status == 'failed' ||
                        _status == 'too large' ||
                        _status == 'unsupported'
                    ? LLBannerKind.error
                    : LLBannerKind.info,
              ),
            ],
            const SizedBox(height: LLSpacing.cardGap),
            LLButton(
              label: _attached
                  ? l10n.text('documentAttached')
                  : l10n.text('useSampleDocument'),
              icon: _attached ? Icons.check_circle_outline : Icons.attach_file,
              state: _attached ? LLButtonState.success : LLButtonState.normal,
              onPressed: _attached ? null : _attachSample,
            ),
            if (_attached)
              TextButton.icon(
                onPressed: _removeSample,
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.text('retakeDocument')),
              ),
            const SizedBox(height: LLSpacing.unit),
            OutlinedButton.icon(
              onPressed: () => setState(() => _status = 'too large'),
              icon: const Icon(Icons.warning_amber_outlined),
              label: Text(l10n.text('documentSizeError')),
            ),
            const SizedBox(height: LLSpacing.unit),
            OutlinedButton.icon(
              onPressed: () => setState(() => _status = 'unsupported'),
              icon: const Icon(Icons.insert_drive_file_outlined),
              label: Text(l10n.text('documentTypeError')),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.cardGap),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_attached)
                TextButton(
                  onPressed: _skipForNow,
                  child: Text(l10n.text('skipForNow')),
                ),
              LLButton(
                label: l10n.text('continueReview'),
                icon: Icons.arrow_forward,
                variant: LLButtonVariant.emergency,
                onPressed: _goReview,
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _componentName(AppLocalizations l10n, String? value) =>
      switch (value) {
        'whole_blood' => l10n.text('componentWholeBlood'),
        'red_cells' => l10n.text('componentRedCells'),
        'platelets' => l10n.text('componentPlatelets'),
        'plasma' => l10n.text('componentPlasma'),
        _ => l10n.text('componentLabel'),
      };

  void _attachSample() {
    setState(() {
      _attached = true;
      _status = 'uploaded';
    });
    _save();
  }

  void _removeSample() {
    setState(() {
      _attached = false;
      _status = 'captured';
    });
    _save();
  }

  void _skipForNow() {
    setState(() => _status = 'skipped');
    final draft = DemoStoreScope.of(context).mapValue('requestDraft')
      ..['documentAttached'] = false;
    DemoStoreScope.of(context).setMapValue('requestDraft', draft);
    context.go(LLRoutePaths.mobileScreen('R-05'));
  }

  void _goReview() {
    _save();
    context.go(LLRoutePaths.mobileScreen('R-05'));
  }

  void _save() {
    final draft = DemoStoreScope.of(context).mapValue('requestDraft')
      ..['documentAttached'] = _attached;
    DemoStoreScope.of(context).setMapValue('requestDraft', draft);
  }
}
