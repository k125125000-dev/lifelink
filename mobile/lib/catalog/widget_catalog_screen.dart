import 'package:material_ui/material_ui.dart';

import '../design_system/design_tokens.dart';
import '../design_system/widgets/foundation_widgets.dart';
import '../l10n/app_localizations.dart';

class WidgetCatalogScreen extends StatefulWidget {
  const WidgetCatalogScreen({super.key});
  @override
  State<WidgetCatalogScreen> createState() => _WidgetCatalogScreenState();
}

class _WidgetCatalogScreenState extends State<WidgetCatalogScreen> {
  String _selectedGroup = 'O−';
  String _segment = 'All';
  bool _switchValue = true;
  bool _consentValue = false;
  int _selectedNavIndex = 2;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: LLAppBar(
        title: l10n.text('catalogueTitle'),
        textScale: MediaQuery.textScalerOf(context).scale(1),
      ),
      bottomNavigationBar: LLBottomNav(
        selectedIndex: _selectedNavIndex,
        inboxBadge: 3,
        onDestinationSelected: (index) =>
            setState(() => _selectedNavIndex = index),
        labels: [
          l10n.text('home'),
          l10n.text('activity'),
          l10n.text('needBlood'),
          l10n.text('inbox'),
          l10n.text('profile'),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(LLSpacing.screen),
        children: [
          Text(
            l10n.text('catalogueSubtitle'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          _section(
            context,
            'LLButton · variants and states',
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                LLButton(label: 'Primary', onPressed: _noop),
                LLButton(
                  label: 'Pressed',
                  state: LLButtonState.pressed,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Focused',
                  state: LLButtonState.focused,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Error',
                  state: LLButtonState.error,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Secondary',
                  variant: LLButtonVariant.secondary,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Outline',
                  variant: LLButtonVariant.outline,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Destructive',
                  variant: LLButtonVariant.destructive,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Emergency',
                  variant: LLButtonVariant.emergency,
                  onPressed: _noop,
                ),
                LLButton(
                  label: 'Action',
                  variant: LLButtonVariant.icon,
                  icon: Icons.more_horiz,
                  onPressed: _noop,
                ),
                LLButton(label: 'Loading', state: LLButtonState.loading),
                LLButton(label: 'Success', state: LLButtonState.success),
                LLButton(label: 'Disabled', state: LLButtonState.disabled),
              ],
            ),
          ),
          _section(
            context,
            'LLCard · LLGlassCard',
            const Column(
              children: [
                LLCard(child: Text('Solid card · 24dp radius')),
                SizedBox(height: 8),
                LLGlassCard(child: Text('Glass card · shared surface')),
              ],
            ),
          ),
          _section(
            context,
            'LLRequestCard · urgency and density',
            const Column(
              children: [
                LLRequestCard(
                  title: 'Emergency · A− · 2 units',
                  subtitle: 'St. Mary’s Medical Center · Required within hours',
                  urgency: LLUrgency.emergency,
                ),
                SizedBox(height: 8),
                LLRequestCard(
                  title: 'Urgent request',
                  subtitle: 'Required within 24 hours',
                  urgency: LLUrgency.urgent,
                  compact: true,
                ),
                SizedBox(height: 8),
                LLRequestCard(
                  title: 'Scheduled request',
                  subtitle: 'Planned date',
                  urgency: LLUrgency.scheduled,
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLBloodGroupChip · all eight groups',
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final group in LLBloodGroupChip.groups)
                  LLBloodGroupChip(
                    group: group,
                    selected: group == _selectedGroup,
                    verified: group == 'O−',
                    onTap: () => setState(() => _selectedGroup = group),
                  ),
                const LLBloodGroupChip(group: 'A+', enabled: false),
              ],
            ),
          ),
          _section(
            context,
            'LLUrgencyPill · LLStatusTimeline',
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    LLUrgencyPill(
                      urgency: LLUrgency.emergency,
                      label: 'EMERGENCY',
                    ),
                    LLUrgencyPill(urgency: LLUrgency.urgent, label: 'URGENT'),
                    LLUrgencyPill(
                      urgency: LLUrgency.scheduled,
                      label: 'SCHEDULED',
                    ),
                  ],
                ),
                SizedBox(height: 12),
                LLStatusTimeline(
                  steps: [
                    'Request verified',
                    'Donors alerted',
                    'Donor accepted',
                  ],
                  currentIndex: 1,
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLRadarSearch · LLDropletProgress · LLEtaRing',
            const Wrap(
              alignment: WrapAlignment.spaceAround,
              runSpacing: 12,
              children: [
                LLRadarSearch(state: LLRadarState.searching),
                LLRadarSearch(state: LLRadarState.found),
                LLRadarSearch(state: LLRadarState.exhausted),
                SizedBox(
                  width: 150,
                  child: LLDropletProgress(received: 2, needed: 4),
                ),
                LLEtaRing(minutes: 12, progress: .62),
              ],
            ),
          ),
          _section(
            context,
            'LLQrCard · status variants',
            const Column(
              children: [
                LLQrCard(status: LLQrStatus.fresh, label: 'Arrival QR · Fresh'),
                LLQrCard(status: LLQrStatus.expiring, label: 'Expiring soon'),
                LLQrCard(status: LLQrStatus.expired, label: 'Expired'),
                LLQrCard(
                  status: LLQrStatus.offlineCached,
                  label: 'Offline cached',
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLInventoryTile · stock variants',
            const Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                LLInventoryTile(group: 'A+', state: LLStockState.ok, units: 14),
                LLInventoryTile(group: 'B−', state: LLStockState.low, units: 2),
                LLInventoryTile(group: 'O+', state: LLStockState.out, units: 0),
                LLInventoryTile(
                  group: 'AB−',
                  state: LLStockState.unverified,
                  units: 0,
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLStatTile · number, delta, sparkline',
            const LLStatTile(
              label: 'Requests coordinated · SAMPLE',
              value: '—',
              delta: 'Sample data is not a live metric',
              sparkline: [1, 2, 1.5, 3, 2.4, 3.6],
            ),
          ),
          _section(
            context,
            'LLTextField · LLOtpField · LLSearchField',
            const Column(
              children: [
                LLTextField(label: 'Area'),
                SizedBox(height: 8),
                _OtpDemo(),
                SizedBox(height: 8),
                LLSearchField(hint: 'Search areas'),
              ],
            ),
          ),
          _section(
            context,
            'LLBottomSheet · LLDialog',
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: () => LLBottomSheet.show<void>(
                    context,
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Shared bottom sheet'),
                        SizedBox(height: 12),
                        Text('Content supplied by the feature.'),
                      ],
                    ),
                  ),
                  child: const Text('Open sheet'),
                ),
                OutlinedButton(
                  onPressed: () => LLDialog.confirm(
                    context,
                    title: 'Confirm',
                    message: 'Confirm this action?',
                  ),
                  child: const Text('Confirm dialog'),
                ),
                OutlinedButton(
                  onPressed: () => LLDialog.confirm(
                    context,
                    title: 'Step-up verification',
                    message: 'Verify before destructive action.',
                    destructive: true,
                    otpStepUp: true,
                  ),
                  child: const Text('OTP step-up'),
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLToast · LLBanner states',
            const Column(
              children: [
                LLToast(message: 'Saved on this device'),
                LLBanner(message: 'Success', kind: LLBannerKind.success),
                LLBanner(
                  message: 'Error · try again',
                  kind: LLBannerKind.error,
                ),
                LLBanner(message: 'Information', kind: LLBannerKind.info),
                LLBanner(
                  message: 'Offline · showing saved information',
                  kind: LLBannerKind.offline,
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLEmptyState · LLSkeleton',
            const Column(
              children: [
                LLEmptyState(
                  title: 'No requests yet',
                  message: 'New requests will appear here.',
                ),
                LLSkeleton(height: 18),
                SizedBox(height: 8),
                LLSkeleton(height: 64, radius: 16),
              ],
            ),
          ),
          _section(
            context,
            'LLMapPin · LLRouteLine',
            const Row(
              children: [
                LLMapPin(label: 'Approximate area'),
                SizedBox(width: 8),
                LLMapPin(label: 'Accepted donor location', accepted: true),
                SizedBox(width: 12),
                Expanded(child: LLRouteLine()),
              ],
            ),
          ),
          _section(
            context,
            'LLNotificationTile · LLListTile',
            const Column(
              children: [
                LLNotificationTile(
                  title: 'A request needs your blood group',
                  subtitle: 'Sample notification · unread',
                  unread: true,
                ),
                LLListTile(
                  title: 'Settings',
                  subtitle: 'Manage preferences',
                  leading: Icon(Icons.settings_outlined),
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLPushNotificationCard · local preview variants',
            const Column(
              children: [
                LLPushNotificationCard(
                  kind: LLPushCardKind.urgentRequest,
                  categoryLabel: 'Urgent request · sample',
                  title: 'A nearby request may match your blood group',
                  body: 'Review the sample details before choosing to respond.',
                  timestamp: '2m',
                  unread: true,
                ),
                LLPushNotificationCard(
                  kind: LLPushCardKind.responseAccepted,
                  categoryLabel: 'Response update · sample',
                  title: 'Your response was recorded',
                  body: 'The blood bank confirms the next steps.',
                  timestamp: '10m',
                ),
                LLPushNotificationCard(
                  kind: LLPushCardKind.centreUpdate,
                  categoryLabel: 'Centre update · sample',
                  title: 'Centre details changed',
                  body: 'Check the participating centre before travelling.',
                  timestamp: '1h',
                ),
                LLPushNotificationCard(
                  kind: LLPushCardKind.safetyNotice,
                  categoryLabel: 'Safety notice · sample',
                  title: 'Keep your contact details private',
                  body: 'LifeLink does not reveal a donor’s phone number.',
                  timestamp: '1d',
                ),
              ],
            ),
          ),
          _section(
            context,
            'LLSwitchTile · LLConsentTile · LLSegmented',
            Column(
              children: [
                LLSwitchTile(
                  title: 'Availability',
                  subtitle: 'Sample toggle state',
                  value: _switchValue,
                  onChanged: (value) => setState(() => _switchValue = value),
                ),
                LLConsentTile(
                  title: 'Approximate area',
                  description: 'Consent copy is feature-owned.',
                  value: _consentValue,
                  onChanged: (value) =>
                      setState(() => _consentValue = value ?? false),
                ),
                LLSegmented(
                  values: const ['All', 'Urgent', 'Updates'],
                  selected: _segment,
                  onChanged: (value) => setState(() => _segment = value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _section(BuildContext context, String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 10),
        child,
      ],
    ),
  );
  static void _noop() {}
}

class _OtpDemo extends StatefulWidget {
  const _OtpDemo();
  @override
  State<_OtpDemo> createState() => _OtpDemoState();
}

class _OtpDemoState extends State<_OtpDemo> {
  final _controller = TextEditingController();
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LLOtpField(controller: _controller);
}
