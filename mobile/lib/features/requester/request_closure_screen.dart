import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/text/bidi.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-017, FR-CMP-007: local one-time outcome and private feedback.
class RequestClosureScreen extends StatefulWidget {
  const RequestClosureScreen({super.key, this.state = 'fulfilled'});

  final String state;

  @override
  State<RequestClosureScreen> createState() => _RequestClosureScreenState();
}

class _RequestClosureScreenState extends State<RequestClosureScreen> {
  Map<String, Object?> _request = <String, Object?>{};
  final TextEditingController _feedback = TextEditingController();
  String? _outcome;
  int? _rating;
  bool _hydrated = false;
  bool _attempted = false;
  bool _saved = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    _request = store.mapValue('activeRequest');
    final draft = store.mapValue('closureDraft');
    _outcome = draft['outcome'] as String?;
    _rating = draft['rating'] as int?;
    _feedback.text = draft['feedback'] as String? ?? '';
    _saved = _request['closureSubmitted'] as bool? ?? false;
    _hydrated = true;
  }

  @override
  void dispose() {
    _feedback.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final store = DemoStoreScope.of(context);
    if (!store.isLoaded) {
      return Scaffold(
        appBar: LLAppBar(title: l10n.text('closureTitle')),
        body: const Padding(
          padding: EdgeInsets.all(LLSpacing.screen),
          child: LLSkeleton(height: 280, radius: LLRadii.card),
        ),
      );
    }
    final group =
        _request['bloodGroup'] as String? ??
        (store.mapValue('requestDraft')['bloodGroup'] as String? ?? 'A+');
    final units =
        _request['units'] as int? ??
        (store.mapValue('requestDraft')['units'] as int? ?? 1);
    final hospital =
        _request['hospital'] as String? ??
        (store.mapValue('requestDraft')['hospital'] as String? ??
            l10n.text('requesterSampleHospital1'));

    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('closureTitle'),
        leading: IconButton(
          tooltip: l10n.text('statusTimelineTitle'),
          onPressed: () =>
              context.go(LLRoutePaths.mobileScreen('R-07?state=fulfilled')),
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
            const SizedBox(height: LLSpacing.cardGap),
            _summaryCard(l10n, group: group, units: units, hospital: hospital),
            const SizedBox(height: LLSpacing.cardGap),
            if (_saved)
              _savedState(l10n)
            else ...[
              Text(
                l10n.text('closureTitle'),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: LLSpacing.cardGap),
              for (final outcome in const [
                'fulfilled',
                'partially_fulfilled',
                'not_fulfilled',
              ])
                Padding(
                  padding: const EdgeInsets.only(bottom: LLSpacing.unit),
                  child: _outcomeCard(l10n, outcome),
                ),
              if (_attempted && _outcome == null)
                _validationMessage(l10n.text('chooseOutcome')),
              const SizedBox(height: LLSpacing.cardGap),
              _ratingPicker(l10n),
              const SizedBox(height: LLSpacing.cardGap),
              TextField(
                controller: _feedback,
                maxLines: 4,
                maxLength: 500,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.text('feedbackHint'),
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
                onChanged: (_) => _saveDraft(),
              ),
              const SizedBox(height: LLSpacing.unit),
              Text(
                l10n.text('feedbackPrivate'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: LLSpacing.cardGap),
              LLCard(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.favorite_outline, color: LLColors.lifeRed),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(child: Text(l10n.text('thankYouSample'))),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: _saved
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(LLSpacing.cardGap),
                child: LLButton(
                  label: l10n.text('submitOutcome'),
                  icon: Icons.check,
                  variant: LLButtonVariant.emergency,
                  onPressed: _saveOutcome,
                ),
              ),
            ),
    );
  }

  Widget _summaryCard(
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

  Widget _outcomeCard(AppLocalizations l10n, String outcome) {
    final selected = _outcome == outcome;
    return Semantics(
      button: true,
      selected: selected,
      child: LLCard(
        onTap: () {
          setState(() => _outcome = outcome);
          _saveDraft();
        },
        padding: const EdgeInsets.all(LLSpacing.cardGap),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? LLColors.lifeRed : null,
            ),
            const SizedBox(width: LLSpacing.cardGap),
            Expanded(child: Text(_outcomeLabel(l10n, outcome))),
          ],
        ),
      ),
    );
  }

  Widget _ratingPicker(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(l10n.text('ratingPrompt')),
      const SizedBox(height: LLSpacing.unit),
      Wrap(
        spacing: LLSpacing.unit,
        children: [
          for (var score = 1; score <= 5; score++)
            Semantics(
              button: true,
              selected: _rating == score,
              label: '$score',
              child: IconButton(
                tooltip: '$score',
                onPressed: () {
                  setState(() => _rating = score);
                  _saveDraft();
                },
                icon: Icon(
                  _rating != null && score <= _rating!
                      ? Icons.star
                      : Icons.star_border,
                  color: _rating != null && score <= _rating!
                      ? LLColors.lifeRed
                      : null,
                ),
              ),
            ),
        ],
      ),
    ],
  );

  Widget _savedState(AppLocalizations l10n) => Column(
    children: [
      Container(
        width: LLSpacing.heroLarge,
        height: LLSpacing.heroLarge,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [LLColors.pureWhite, LLColors.redTint25, LLColors.lifeRed],
          ),
          boxShadow: [BoxShadow(color: LLColors.redGlowShadow, blurRadius: 24)],
        ),
        child: const Icon(
          Icons.check_circle_outline,
          color: LLColors.pureWhite,
          size: LLSpacing.heroIcon,
        ),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      Text(
        l10n.text('closureSaved'),
        textAlign: TextAlign.center,
        style: Theme.of(
          context,
        ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: LLSpacing.cardGap),
      Text(l10n.text('thankYouSample'), textAlign: TextAlign.center),
      const SizedBox(height: LLSpacing.cardGap),
      LLCard(child: Text(l10n.text('feedbackPrivate'))),
    ],
  );

  Widget _validationMessage(String message) => Padding(
    padding: const EdgeInsets.only(top: LLSpacing.cardGap),
    child: Semantics(
      liveRegion: true,
      child: Text(
        message,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Theme.of(context).colorScheme.error,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );

  String _outcomeLabel(AppLocalizations l10n, String outcome) =>
      switch (outcome) {
        'fulfilled' => l10n.text('outcomeFulfilled'),
        'partially_fulfilled' => l10n.text('outcomePartiallyFulfilled'),
        _ => l10n.text('outcomeNotFulfilled'),
      };

  void _saveDraft() {
    DemoStoreScope.of(context).setMapValue('closureDraft', {
      'outcome': _outcome,
      'rating': _rating,
      'feedback': _feedback.text,
      'sample': true,
    });
  }

  void _saveOutcome() {
    if (_saved || _request['closureSubmitted'] == true) return;
    setState(() => _attempted = true);
    if (_outcome == null) return;
    final store = DemoStoreScope.of(context);
    final request = {
      ...store.mapValue('activeRequest'),
      'state': _outcome == 'fulfilled' ? 'fulfilled' : 'closed',
      'outcome': _outcome,
      'rating': _rating,
      'feedback': _feedback.text,
      'closureSubmitted': true,
      'sample': true,
    };
    store
      ..setValue('activeRequest', request)
      ..setValue('requests', [
        for (final entry in store.listValue('requests'))
          if (entry['idempotencyKey'] == request['idempotencyKey'])
            request
          else
            entry,
      ])
      ..setMapValue('closureDraft', {
        'outcome': _outcome,
        'rating': _rating,
        'feedback': _feedback.text,
        'sample': true,
      });
    setState(() {
      _request = request;
      _saved = true;
    });
  }
}
