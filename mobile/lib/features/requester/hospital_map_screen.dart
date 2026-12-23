import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../data/demo_store.dart';
import '../../design_system/design_tokens.dart';
import '../../design_system/widgets/foundation_widgets.dart';
import '../../l10n/app_localizations.dart';

/// FR-REQ-005: sample-only hospital finder; no live services are accessed.
class HospitalMapScreen extends StatefulWidget {
  const HospitalMapScreen({super.key, this.state = 'success'});

  final String state;

  @override
  State<HospitalMapScreen> createState() => _HospitalMapScreenState();
}

class _HospitalMapScreenState extends State<HospitalMapScreen> {
  late final TextEditingController _search = TextEditingController();
  String? _selected;
  bool _manualEntry = false;
  bool _hydrated = false;
  final _manualName = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final store = DemoStoreScope.of(context);
    if (_hydrated || !store.isLoaded) return;
    final draft = store.mapValue('requestDraft');
    _selected = draft['hospital'] as String?;
    if (_selected != null && !_selected!.startsWith('Sample Hospital')) {
      _manualName.text = _selected!;
      _manualEntry = true;
    }
    _hydrated = true;
  }

  @override
  void dispose() {
    _search.dispose();
    _manualName.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final hospitals = [
      l10n.text('requesterSampleHospital1'),
      l10n.text('requesterSampleHospital2'),
    ];
    final error = widget.state == 'error';
    final offline = widget.state == 'offline';
    final noResults =
        widget.state == 'empty' ||
        (_search.text.isNotEmpty &&
            !hospitals.any(
              (name) => name.toLowerCase().contains(
                _search.text.trim().toLowerCase(),
              ),
            ));
    final visibleHospitals = _search.text.isEmpty
        ? hospitals
        : hospitals
              .where(
                (name) => name.toLowerCase().contains(
                  _search.text.trim().toLowerCase(),
                ),
              )
              .toList();
    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('hospitalMapTitle'),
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
            if (offline)
              Padding(
                padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                child: LLBanner(
                  message: l10n.text('requesterOffline'),
                  kind: LLBannerKind.offline,
                ),
              ),
            if (error)
              Padding(
                padding: const EdgeInsets.only(top: LLSpacing.cardGap),
                child: LLBanner(
                  message: l10n.text('searchUnavailable'),
                  kind: LLBannerKind.error,
                ),
              ),
            const SizedBox(height: LLSpacing.cardGap),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.text('hospitalSearchHint'),
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  tooltip: l10n.text('requesterTryAgain'),
                  onPressed: () => setState(() => _search.clear()),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            if (widget.state == 'loading')
              const LLSkeleton(height: 210, radius: LLRadii.card)
            else
              _sampleMap(l10n),
            const SizedBox(height: LLSpacing.cardGap),
            if (widget.state == 'loading') ...[
              const LLSkeleton(height: 74, radius: LLRadii.card),
              const SizedBox(height: LLSpacing.cardGap),
              const LLSkeleton(height: 74, radius: LLRadii.card),
            ],
            if (widget.state != 'loading' && noResults)
              LLBanner(
                message: l10n.text('noHospitalResults'),
                kind: LLBannerKind.info,
              ),
            if (widget.state != 'loading')
              for (final hospital in visibleHospitals)
                Padding(
                  padding: const EdgeInsets.only(top: LLSpacing.unit),
                  child: LLCard(
                    onTap: () => setState(() => _selected = hospital),
                    child: Row(
                      children: [
                        const Icon(Icons.local_hospital_outlined),
                        const SizedBox(width: LLSpacing.cardGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(hospital),
                              Text(
                                l10n.text('sampleAreaDistance'),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (_selected == hospital)
                          const Icon(
                            Icons.check_circle,
                            color: LLColors.lifeRed,
                          ),
                      ],
                    ),
                  ),
                ),
            const SizedBox(height: LLSpacing.cardGap),
            OutlinedButton.icon(
              onPressed: () => setState(() => _manualEntry = !_manualEntry),
              icon: const Icon(Icons.edit_location_alt_outlined),
              label: Text(l10n.text('manualHospitalEntry')),
            ),
            if (_manualEntry) ...[
              const SizedBox(height: LLSpacing.cardGap),
              TextField(
                controller: _manualName,
                decoration: InputDecoration(
                  labelText: l10n.text('hospitalLabel'),
                  border: const OutlineInputBorder(),
                ),
                onChanged: (value) => setState(
                  () => _selected = value.trim().isEmpty ? null : value.trim(),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.cardGap),
          child: LLButton(
            label: l10n.text('confirmHospital'),
            icon: Icons.check,
            variant: LLButtonVariant.emergency,
            state: _selected == null
                ? LLButtonState.disabled
                : LLButtonState.normal,
            onPressed: _selected == null ? null : _confirm,
          ),
        ),
      ),
    );
  }

  Widget _sampleMap(AppLocalizations l10n) => Semantics(
    label: l10n.text('placeMapPin'),
    child: Container(
      height: 210,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LLRadii.card),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFE5EBDD), Color(0xFFD5E2D0), Color(0xFFC9DBD1)],
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _SampleRoadPainter())),
          Positioned(
            top: 20,
            left: 18,
            child: Chip(
              avatar: const Icon(Icons.info_outline, size: 16),
              label: Text(l10n.text('requesterSampleLabel')),
            ),
          ),
          Center(
            child: IconButton.filled(
              tooltip: l10n.text('placeMapPin'),
              onPressed: () {
                final options = [
                  l10n.text('requesterSampleHospital1'),
                  l10n.text('requesterSampleHospital2'),
                ];
                setState(() {
                  _selected = _selected == options.first
                      ? options.last
                      : options.first;
                });
              },
              icon: const Icon(Icons.location_on, size: 32),
            ),
          ),
          Positioned(
            right: 12,
            bottom: 10,
            child: Text(
              l10n.text('sampleAreaDistance'),
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ),
    ),
  );

  void _confirm() {
    final store = DemoStoreScope.of(context);
    final draft = store.mapValue('requestDraft')..['hospital'] = _selected;
    store.setMapValue('requestDraft', draft);
    context.go(LLRoutePaths.mobileScreen('R-02'));
  }
}

class _SampleRoadPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final road = Paint()
      ..color = const Color(0x99FCF7FC)
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(
        Offset(0, size.height * .25),
        Offset(size.width, size.height * .7),
        road,
      )
      ..drawLine(
        Offset(size.width * .22, 0),
        Offset(size.width * .55, size.height),
        road,
      )
      ..drawLine(
        Offset(size.width, size.height * .13),
        Offset(0, size.height * .82),
        road,
      );
    final fine = Paint()
      ..color = const Color(0x55370101)
      ..strokeWidth = 1.2;
    canvas
      ..drawLine(
        Offset(0, size.height * .25),
        Offset(size.width, size.height * .7),
        fine,
      )
      ..drawLine(
        Offset(size.width * .22, 0),
        Offset(size.width * .55, size.height),
        fine,
      )
      ..drawLine(
        Offset(size.width, size.height * .13),
        Offset(0, size.height * .82),
        fine,
      );
  }

  @override
  bool shouldRepaint(covariant _SampleRoadPainter oldDelegate) => false;
}
