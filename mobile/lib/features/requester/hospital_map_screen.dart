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
    final ur = Localizations.localeOf(context).languageCode == 'ur';
    return Scaffold(
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            LLSpacing.screen,
            LLSpacing.cardGap,
            LLSpacing.screen,
            LLSpacing.screen,
          ),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: l10n.text('needBloodTitle'),
                  onPressed: () =>
                      context.go(LLRoutePaths.mobileScreen('R-02')),
                  icon: const Icon(Icons.arrow_back),
                ),
                Expanded(
                  child: Text(
                    l10n.text('hospitalMapTitle'),
                    textScaler: TextScaler.linear(
                      MediaQuery.textScalerOf(context).scale(1).clamp(1, 1.35),
                    ),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      height: ur ? 2 : 1.35,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: LLSpacing.unit),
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
                filled: true,
                fillColor: Theme.of(context).colorScheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LLRadii.card),
                  borderSide: BorderSide(
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: .12),
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(LLRadii.card),
                  borderSide: const BorderSide(color: LLColors.lifeRed),
                ),
                suffixIcon: IconButton(
                  tooltip: l10n.text('requesterTryAgain'),
                  onPressed: () => setState(() => _search.clear()),
                  icon: const Icon(Icons.close),
                ),
              ),
            ),
            const SizedBox(height: LLSpacing.cardGap),
            if (widget.state == 'loading')
              const LLSkeleton(height: 330, radius: 32)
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
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: LLColors.deepCrimson,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.local_hospital_outlined,
                            color: LLColors.pureWhite,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: LLSpacing.cardGap),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hospital,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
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
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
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
      height: 330,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const RadialGradient(
          center: Alignment(0, -.3),
          radius: 1.05,
          colors: [Color(0xAAC20303), Color(0xFF370101), Color(0xFF170100)],
          stops: [0, .65, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x55370101),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final w = constraints.maxWidth;
          final h = constraints.maxHeight;
          return Stack(
            children: [
              Positioned.fill(
                child: CustomPaint(painter: _SampleRoadPainter()),
              ),
              Positioned(
                top: 14,
                left: 14,
                right: w * .28,
                child: Material(
                  color: LLColors.pureWhite.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(LLRadii.pill),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 14,
                          color: LLColors.pureWhite,
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            l10n.text('requesterSampleLabel'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: LLColors.pureWhite,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned(
                left: w * .429 - 28,
                top: h * .41 - 28,
                child: Semantics(
                  button: true,
                  label: l10n.text('placeMapPin'),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () {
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
                    child: Tooltip(
                      message: l10n.text('placeMapPin'),
                      child: Transform.rotate(
                        angle: -.785398,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: LLColors.lifeRed,
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(28),
                              topRight: Radius.circular(28),
                              bottomRight: Radius.circular(28),
                            ),
                            border: Border.all(
                              color: LLColors.pureWhite,
                              width: 3,
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0xAA170100),
                                blurRadius: 16,
                                offset: Offset(-10, 14),
                              ),
                            ],
                          ),
                          alignment: Alignment.center,
                          child: const Icon(
                            Icons.add,
                            color: Color(0xFF170100),
                            size: 30,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 12,
                bottom: 10,
                child: Text(
                  l10n.text('sampleAreaDistance'),
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: LLColors.pureWhite.withValues(alpha: .88),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          );
        },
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
    final w = size.width;
    final h = size.height;
    final road = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .13)
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(0, h * .256), Offset(w, h * .41), road)
      ..drawLine(Offset(0, h * .769), Offset(w, h * .641), road)
      ..drawLine(Offset(w * .257, 0), Offset(w * .371, h), road)
      ..drawLine(Offset(w * .743, 0), Offset(w * .657, h), road);
    final cross = Paint()
      ..color = LLColors.pureWhite.withValues(alpha: .92);
    for (final (cx, cy) in [(w * .171, h * .205), (w * .771, h * .769)]) {
      canvas
        ..drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: 26, height: 8),
          cross,
        )
        ..drawRect(
          Rect.fromCenter(center: Offset(cx, cy), width: 8, height: 26),
          cross,
        );
    }
  }

  @override
  bool shouldRepaint(covariant _SampleRoadPainter oldDelegate) => false;
}
