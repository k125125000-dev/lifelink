import 'dart:async';
import 'dart:math' show max;
import 'dart:ui' show FontFeature, ImageFilter;

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../core/text/bidi.dart';
import '../design_tokens.dart';
import '../motion_preferences.dart';
import '../motion_tokens.dart';
import '../quality/canvas_kit.dart';
import '../quality/depth.dart';
import '../quality/motion_widgets.dart';

/// Shared F0 widgets. Feature screens should compose these rather than
/// re-implementing LifeLink's palette, radius, or interaction behavior.

/// Height of the floating pill plus its outer margins, without the system
/// inset. Mirrors the geometry inside [LLBottomNav].
double llNavBarHeight(BuildContext context) {
  final scale = MediaQuery.maybeOf(context)?.textScaler.scale(1) ?? 1;
  return LLSpacing.navHeight + (scale - 1).clamp(0, 1) * 48 + 18;
}

/// Full bottom reserve for content drawn behind [LLBottomNav].
double llNavBottomInset(BuildContext context) =>
    llNavBarHeight(context) +
    (MediaQuery.maybeOf(context)?.padding.bottom ?? 0);

/// Scaffold whose body extends behind the floating navigation and receives the
/// matching bottom inset in `MediaQuery.padding`.
///
/// Scroll views and `SafeArea`s inside the body then reserve exactly the right
/// space without every screen re-deriving the nav height.
class LLNavScaffold extends StatelessWidget {
  const LLNavScaffold({
    super.key,
    required this.body,
    required this.navigation,
    this.extendBody = true,
  });

  final Widget body;
  final Widget navigation;
  final bool extendBody;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final reserved = extendBody ? llNavBarHeight(context) : 0.0;
    return Scaffold(
      extendBody: extendBody,
      body: MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(
            bottom: media.padding.bottom + reserved,
          ),
        ),
        child: body,
      ),
      bottomNavigationBar: navigation,
    );
  }
}

class LLAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LLAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.textScale = 1,
  });
  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final double textScale;
  @override
  Size get preferredSize => Size.fromHeight(
    max(kToolbarHeight, kToolbarHeight + (textScale - 1).clamp(0, 1) * 32),
  );
  @override
  Widget build(BuildContext context) => AppBar(
    title: Text(title, maxLines: 2, overflow: TextOverflow.ellipsis),
    leading: leading,
    actions: actions,
  );
}

enum LLButtonVariant {
  primary,
  secondary,
  outline,
  text,
  icon,
  destructive,
  emergency,
}

enum LLButtonState {
  normal,
  pressed,
  focused,
  loading,
  success,
  disabled,
  error,
}

class LLButton extends StatelessWidget {
  const LLButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = LLButtonVariant.primary,
    this.state = LLButtonState.normal,
    this.icon,
    this.padding,
    this.borderRadius,
    this.expanded = false,
  });
  final String label;
  final VoidCallback? onPressed;
  final LLButtonVariant variant;
  final LLButtonState state;
  final IconData? icon;

  /// Extra room for tall scripts on filled buttons.
  final EdgeInsetsGeometry? padding;

  /// Corner radius override; defaults to [LLRadii.button]. The onboarding
  /// call to action is a full pill (28) in the design, not the standard 16.
  final double? borderRadius;

  /// Fills the available width and centres the label inside it. Off by
  /// default so docked and inline buttons keep their intrinsic width.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final busy = state == LLButtonState.loading;
    final reduceMotion = LLMotionPreferences.shouldDisableAnimations(context);
    final disabled =
        state == LLButtonState.disabled || onPressed == null || busy;
    final color =
        state == LLButtonState.error ||
            variant == LLButtonVariant.destructive ||
            variant == LLButtonVariant.emergency
        ? LLColors.lifeRed
        : Theme.of(context).colorScheme.primary;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (busy) ...[
          SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              value: reduceMotion ? 0.62 : null,
              strokeWidth: 2,
              color:
                  variant == LLButtonVariant.outline ||
                      variant == LLButtonVariant.secondary ||
                      variant == LLButtonVariant.text
                  ? color
                  : Theme.of(context).colorScheme.onPrimary,
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (state == LLButtonState.success) ...[
          const Icon(Icons.check_circle_outline, size: 18),
          const SizedBox(width: 8),
        ],
        if (icon != null && !busy && state != LLButtonState.success) ...[
          Icon(icon, size: 18),
          const SizedBox(width: 8),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final action = disabled ? null : onPressed;
    late final Widget button;
    if (variant == LLButtonVariant.outline ||
        variant == LLButtonVariant.secondary) {
      button = OutlinedButton(
        onPressed: action,
        style: OutlinedButton.styleFrom(
          foregroundColor: color,
          side: BorderSide(color: color),
          minimumSize: const Size(0, LLSpacing.touchTarget),
        ),
        child: child,
      );
    } else if (variant == LLButtonVariant.text) {
      button = TextButton(onPressed: action, child: child);
    } else if (variant == LLButtonVariant.icon) {
      button = IconButton(
        onPressed: action,
        tooltip: label,
        icon: Icon(icon ?? Icons.circle_outlined, color: color),
        constraints: const BoxConstraints.tightFor(
          width: LLSpacing.touchTarget,
          height: LLSpacing.touchTarget,
        ),
      );
    } else {
      button = _LLGradientSurface(
        color: color,
        onPressed: action,
        padding: padding,
        borderRadius: borderRadius,
        expandChild: expanded,
        minimumHeight: variant == LLButtonVariant.emergency
            ? LLSpacing.emergencyTarget
            : LLSpacing.touchTarget,
        child: child,
      );
    }
    final focused = state == LLButtonState.focused;
    return Semantics(
      liveRegion: state == LLButtonState.error,
      label: label,
      child: AnimatedScale(
        scale: state == LLButtonState.pressed ? 0.97 : 1,
        duration: LLMotion.instant,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius ?? LLRadii.button),
            border: focused ? Border.all(color: color, width: 3) : null,
          ),
          child: Padding(
            padding: focused ? const EdgeInsets.all(2) : EdgeInsets.zero,
            child: button,
          ),
        ),
      ),
    );
  }
}

class LLCard extends StatelessWidget {
  const LLCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(LLRadii.card);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        color: surface,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(surface, LLColors.pureWhite, dark ? .07 : .55)!,
            surface,
          ],
        ),
        boxShadow: LLElevation.card,
      ),
      child: LLRimBorder(
        strength: .8,
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: LLColors.lifeRed.withValues(alpha: .08),
            highlightColor: LLColors.lifeRed.withValues(alpha: .04),
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class LLGlassCard extends StatelessWidget {
  const LLGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(LLRadii.card),
      boxShadow: LLElevation.raised,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(LLRadii.card),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: LLRimBorder(
          strength: 1.2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Theme.of(
                context,
              ).colorScheme.surface.withValues(alpha: .86),
              borderRadius: BorderRadius.circular(LLRadii.card),
              border: Border.all(
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: .12),
              ),
            ),
            child: Material(
              type: MaterialType.transparency,
              child: Padding(padding: padding, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

enum LLUrgency { emergency, urgent, scheduled }

class LLUrgencyPill extends StatelessWidget {
  const LLUrgencyPill({super.key, required this.urgency, required this.label});
  final LLUrgency urgency;
  final String label;
  @override
  Widget build(BuildContext context) {
    final scheduled = urgency == LLUrgency.scheduled;
    final ink = scheduled ? LLColors.deepShadow : LLColors.pureWhite;
    return Semantics(
      label: label,
      child: Container(
        constraints: const BoxConstraints(minHeight: 30),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
        decoration: BoxDecoration(
          color: switch (urgency) {
            LLUrgency.emergency => LLColors.lifeRed,
            LLUrgency.urgent => LLColors.deepCrimson,
            LLUrgency.scheduled => LLColors.pureWhite,
          },
          borderRadius: BorderRadius.circular(LLRadii.pill),
          border: urgency == LLUrgency.urgent
              ? Border.all(color: LLColors.redTint50)
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              scheduled ? Icons.event : Icons.warning_amber_rounded,
              size: 15,
              color: ink,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  color: ink,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LLRequestCard extends StatelessWidget {
  const LLRequestCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.urgency,
    this.compact = false,
    this.onTap,
  });
  final String title;
  final String subtitle;
  final LLUrgency urgency;
  final bool compact;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => LLCard(
    onTap: onTap,
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.bloodtype,
          color: LLColors.lifeRed,
          size: LLSpacing.centerActionIcon,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              if (!compact)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(subtitle),
                ),
              const SizedBox(height: 8),
              LLUrgencyPill(
                urgency: urgency,
                label: urgency.name.toUpperCase(),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class LLBloodGroupChip extends StatelessWidget {
  const LLBloodGroupChip({
    super.key,
    required this.group,
    this.selected = false,
    this.enabled = true,
    this.verified = false,
    this.onTap,
  });
  final String group;
  final bool selected;
  final bool enabled;
  final bool verified;
  final VoidCallback? onTap;
  static const groups = ['A+', 'A−', 'B+', 'B−', 'AB+', 'AB−', 'O+', 'O−'];
  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    enabled: enabled,
    label: 'Blood group ${ltrIsolate(group)}${verified ? ', verified' : ''}',
    child: ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            ltrIsolate(group),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          if (verified)
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 4),
              child: Icon(Icons.verified, size: 16),
            ),
        ],
      ),
      selected: selected,
      onSelected: enabled ? (_) => onTap?.call() : null,
      showCheckmark: false,
      side: BorderSide(
        color: selected
            ? LLColors.lifeRed
            : Theme.of(context).colorScheme.outline,
      ),
      backgroundColor: Theme.of(context).colorScheme.surface,
      selectedColor: LLColors.redTint50.withValues(alpha: .25),
    ),
  );
}

class LLStatusTimeline extends StatelessWidget {
  const LLStatusTimeline({
    super.key,
    required this.steps,
    required this.currentIndex,
  });
  final List<String> steps;
  final int currentIndex;
  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (var i = 0; i < steps.length; i++)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 32,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: i <= currentIndex
                        ? LLColors.lifeRed
                        : Theme.of(context).colorScheme.outline,
                    child: Icon(
                      i < currentIndex ? Icons.check : Icons.circle,
                      size: 12,
                      color: LLColors.pureWhite,
                    ),
                  ),
                  if (i < steps.length - 1)
                    Container(
                      width: 2,
                      height: 28,
                      color: i < currentIndex
                          ? LLColors.lifeRed
                          : Theme.of(context).colorScheme.outline,
                    ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(steps[i]),
              ),
            ),
          ],
        ),
    ],
  );
}

enum LLRadarState { searching, found, exhausted }

class LLRadarSearch extends StatelessWidget {
  const LLRadarSearch({super.key, required this.state, this.label});
  final LLRadarState state;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label ?? state.name,
    child: SizedBox(
      height: 100,
      child: Center(
        child: AnimatedContainer(
          duration: LLMotion.base,
          width: state == LLRadarState.found ? 80 : 64,
          height: state == LLRadarState.found ? 80 : 64,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: state == LLRadarState.exhausted
                ? Theme.of(context).colorScheme.surface
                : LLColors.redTint50.withValues(alpha: .22),
            border: Border.all(color: LLColors.lifeRed, width: 2),
          ),
          child: Icon(
            state == LLRadarState.found ? Icons.favorite : Icons.radar,
            color: LLColors.lifeRed,
          ),
        ),
      ),
    ),
  );
}

class LLDropletProgress extends StatelessWidget {
  const LLDropletProgress({
    super.key,
    required this.received,
    required this.needed,
  });
  final int received;
  final int needed;
  @override
  Widget build(BuildContext context) {
    final value = needed <= 0 ? 0.0 : (received / needed).clamp(0.0, 1.0);
    return Semantics(
      label: '$received of $needed units received',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LinearProgressIndicator(
            value: value,
            color: LLColors.lifeRed,
            backgroundColor: LLColors.redTint50.withValues(alpha: .25),
          ),
          const SizedBox(height: 6),
          Text('$received / $needed units'),
        ],
      ),
    );
  }
}

class LLEtaRing extends StatelessWidget {
  const LLEtaRing({super.key, required this.minutes, required this.progress});
  final int minutes;
  final double progress;
  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Estimated arrival in $minutes minutes',
    child: SizedBox.square(
      dimension: 88,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: progress.clamp(0.0, 1.0),
            strokeWidth: 7,
            color: LLColors.lifeRed,
            backgroundColor: LLColors.redTint50.withValues(alpha: .25),
          ),
          Text(
            '$minutes min',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    ),
  );
}

enum LLQrStatus { fresh, expiring, expired, offlineCached }

class LLQrCard extends StatelessWidget {
  const LLQrCard({super.key, required this.status, required this.label});
  final LLQrStatus status;
  final String label;
  @override
  Widget build(BuildContext context) => LLCard(
    child: Row(
      children: [
        const Icon(Icons.qr_code_2, size: 56, color: LLColors.deepCrimson),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.titleMedium),
              Text(status.name, semanticsLabel: 'QR status ${status.name}'),
            ],
          ),
        ),
      ],
    ),
  );
}

enum LLStockState { ok, low, out, unverified }

class LLInventoryTile extends StatelessWidget {
  const LLInventoryTile({
    super.key,
    required this.group,
    required this.state,
    required this.units,
  });
  final String group;
  final LLStockState state;
  final int units;
  @override
  Widget build(BuildContext context) => LLCard(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        LLBloodGroupChip(group: group),
        const Spacer(),
        Text('$units units'),
        const SizedBox(width: 8),
        Text(
          state.name.toUpperCase(),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ],
    ),
  );
}

class LLStatTile extends StatelessWidget {
  const LLStatTile({
    super.key,
    required this.label,
    required this.value,
    this.delta,
    this.sparkline = const [],
  });
  final String label;
  final String value;
  final String? delta;
  final List<double> sparkline;
  @override
  Widget build(BuildContext context) => LLCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900),
        ),
        if (delta != null) Text(delta!),
        if (sparkline.isNotEmpty)
          SizedBox(
            height: 24,
            child: CustomPaint(painter: _SparklinePainter(sparkline)),
          ),
      ],
    ),
  );
}

class _SparklinePainter extends CustomPainter {
  _SparklinePainter(this.values);
  final List<double> values;
  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    final span = (high - low).abs() < .001 ? 1 : high - low;
    final path = Path();
    for (var i = 0; i < values.length; i++) {
      final point = Offset(
        size.width * i / (values.length - 1),
        size.height - (values[i] - low) / span * size.height,
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = LLColors.lifeRed
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) =>
      oldDelegate.values != values;
}

class LLTextField extends StatelessWidget {
  const LLTextField({
    super.key,
    required this.label,
    this.controller,
    this.errorText,
    this.keyboardType,
    this.onChanged,
  });
  final String label;
  final TextEditingController? controller;
  final String? errorText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: keyboardType,
    onChanged: onChanged,
    decoration: InputDecoration(labelText: label, errorText: errorText),
  );
}

class LLOtpField extends StatelessWidget {
  const LLOtpField({super.key, required this.controller, this.length = 6});
  final TextEditingController controller;
  final int length;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    keyboardType: TextInputType.number,
    maxLength: length,
    textAlign: TextAlign.center,
    autofillHints: const [AutofillHints.oneTimeCode],
    decoration: const InputDecoration(
      labelText: 'One-time code',
      counterText: '',
    ),
  );
}

class LLSearchField extends StatelessWidget {
  const LLSearchField({
    super.key,
    this.controller,
    this.hint = 'Search',
    this.onChanged,
  });
  final TextEditingController? controller;
  final String hint;
  final ValueChanged<String>? onChanged;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    decoration: InputDecoration(
      prefixIcon: const Icon(Icons.search),
      hintText: hint,
    ),
  );
}

class LLBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    bool isScrollControlled = true,
  }) => showModalBottomSheet<T>(
    context: context,
    isScrollControlled: isScrollControlled,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(LLRadii.sheetTop),
      ),
    ),
    builder: (_) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: LLSpacing.cardGap),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: LLColors.redTint50.withValues(alpha: .5),
              borderRadius: BorderRadius.circular(LLRadii.pill),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(LLSpacing.screen),
            child: child,
          ),
        ],
      ),
    ),
  );
}

class LLDialog {
  static Future<bool?> confirm(
    BuildContext context, {
    required String title,
    required String message,
    bool destructive = false,
    bool otpStepUp = false,
  }) => showDialog<bool>(
    context: context,
    builder: (context) => _LLConfirmDialog(
      title: title,
      message: message,
      destructive: destructive,
      otpStepUp: otpStepUp,
    ),
  );
}

class _LLConfirmDialog extends StatelessWidget {
  const _LLConfirmDialog({
    required this.title,
    required this.message,
    required this.destructive,
    required this.otpStepUp,
  });

  final String title;
  final String message;
  final bool destructive;
  final bool otpStepUp;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final surface = theme.colorScheme.surface;
    final icon = destructive
        ? Icons.warning_amber_rounded
        : otpStepUp
        ? Icons.lock_outline
        : Icons.help_outline;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(LLSpacing.screen),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(LLRadii.sheetTop),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color.lerp(surface, LLColors.pureWhite, .5)!, surface],
          ),
          boxShadow: LLElevation.raised,
        ),
        child: LLRimBorder(
          radius: LLRadii.sheetTop,
          strength: 1.2,
          child: Padding(
            padding: const EdgeInsets.all(LLSpacing.screen + 4),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(LLRadii.button),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: destructive
                          ? const [LLColors.lifeRed, LLColors.deepCrimson]
                          : const [LLColors.redTint50, LLColors.lifeRed],
                    ),
                  ),
                  child: Icon(icon, color: LLColors.pureWhite, size: 24),
                ),
                const SizedBox(height: LLSpacing.cardGap + 4),
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(message),
                if (otpStepUp)
                  const Padding(
                    padding: EdgeInsets.only(top: LLSpacing.cardGap),
                    child: TextField(
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: 'Verification code',
                      ),
                    ),
                  ),
                const SizedBox(height: LLSpacing.screen),
                Row(
                  children: [
                    Expanded(
                      child: LLButton(
                        label: 'Cancel',
                        variant: LLButtonVariant.outline,
                        onPressed: () => Navigator.pop(context, false),
                      ),
                    ),
                    const SizedBox(width: LLSpacing.cardGap),
                    Expanded(
                      child: LLButton(
                        label: 'Confirm',
                        onPressed: () => Navigator.pop(context, true),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LLToast extends StatelessWidget {
  const LLToast({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
  });
  final String message;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(LLRadii.input),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LLColors.deepCrimson, LLColors.deepShadow],
        ),
        boxShadow: LLElevation.raised,
      ),
      child: LLRimBorder(
        radius: LLRadii.input,
        strength: 1.4,
        child: Padding(
          padding: const EdgeInsets.all(LLSpacing.cardGap),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: LLColors.pureWhite.withValues(alpha: .12),
                ),
                child: Icon(icon, color: LLColors.pureWhite, size: 20),
              ),
              const SizedBox(width: LLSpacing.cardGap),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: LLColors.pureWhite,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

enum LLBannerKind { success, error, info, offline }

class LLBanner extends StatelessWidget {
  const LLBanner({super.key, required this.message, required this.kind});
  final String message;
  final LLBannerKind kind;
  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Material(
      color: Theme.of(context).colorScheme.surface,
      child: ListTile(
        leading: Icon(switch (kind) {
          LLBannerKind.success => Icons.check_circle_outline,
          LLBannerKind.error => Icons.error_outline,
          LLBannerKind.info => Icons.info_outline,
          LLBannerKind.offline => Icons.wifi_off,
        }, color: LLColors.lifeRed),
        title: Text(message),
      ),
    ),
  );
}

class LLEmptyState extends StatelessWidget {
  const LLEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.action,
  });
  final String title;
  final String message;
  final IconData icon;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _LLEmptyArt(icon: icon),
          const SizedBox(height: LLSpacing.cardGap),
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(message, textAlign: TextAlign.center),
          if (action != null)
            Padding(padding: const EdgeInsets.only(top: 16), child: action),
        ],
      ),
    ),
  );
}

class LLSkeleton extends StatelessWidget {
  const LLSkeleton({super.key, this.width, this.height = 16, this.radius = 8});
  final double? width;
  final double height;
  final double radius;
  @override
  Widget build(BuildContext context) =>
      LLShimmer(width: width, height: height, radius: radius);
}

class LLMapPin extends StatelessWidget {
  const LLMapPin({super.key, required this.label, this.accepted = false});
  final String label;
  final bool accepted;
  @override
  Widget build(BuildContext context) => Semantics(
    label: label,
    child: Icon(
      accepted ? Icons.location_on : Icons.circle,
      color: LLColors.lifeRed,
      size: accepted ? 36 : 20,
    ),
  );
}

class LLRouteLine extends StatelessWidget {
  const LLRouteLine({super.key, this.height = 80});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    width: double.infinity,
    child: CustomPaint(painter: _RoutePainter()),
  );
}

class _RoutePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(8, size.height - 8)
      ..cubicTo(
        size.width * .2,
        size.height * .7,
        size.width * .3,
        size.height * .25,
        size.width * .52,
        size.height * .52,
      )
      ..cubicTo(
        size.width * .72,
        size.height * .75,
        size.width * .75,
        size.height * .2,
        size.width - 8,
        8,
      );
    canvas.drawPath(
      path,
      Paint()
        ..color = LLColors.lifeRed
        ..strokeWidth = 4
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

enum LLPushCardKind {
  urgentRequest,
  responseAccepted,
  centreUpdate,
  safetyNotice,
}

/// Rich, in-app preview of the compact push notification payload.
/// It is presentation-only; no push delivery is triggered by this widget.
class LLPushNotificationCard extends StatelessWidget {
  const LLPushNotificationCard({
    super.key,
    required this.kind,
    required this.categoryLabel,
    required this.title,
    required this.body,
    required this.timestamp,
    this.unread = false,
    this.onTap,
  });

  final LLPushCardKind kind;
  final String categoryLabel;
  final String title;
  final String body;
  final String timestamp;
  final bool unread;
  final VoidCallback? onTap;

  IconData get _icon => switch (kind) {
    LLPushCardKind.urgentRequest => Icons.water_drop_outlined,
    LLPushCardKind.responseAccepted => Icons.check_circle_outline,
    LLPushCardKind.centreUpdate => Icons.local_hospital_outlined,
    LLPushCardKind.safetyNotice => Icons.shield_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: AlignmentDirectional.topStart,
              end: AlignmentDirectional.bottomEnd,
              colors: [
                LLColors.pureWhite,
                LLColors.redTint50.withValues(alpha: .16),
              ],
            ),
            border: BorderDirectional(
              start: BorderSide(
                color: unread ? LLColors.lifeRed : LLColors.redTint50,
                width: unread ? 4 : 2,
              ),
            ),
            borderRadius: BorderRadius.circular(LLRadii.card),
            boxShadow: const [
              BoxShadow(
                color: LLColors.redGlowShadow,
                blurRadius: 18,
                offset: Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      LLColors.redTint50,
                      LLColors.lifeRed,
                      LLColors.deepCrimson,
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: LLColors.redGlowShadow,
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(_icon, color: LLColors.pureWhite, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'LifeLink · Demo',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: LLColors.deepCrimson,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          timestamp,
                          maxLines: 1,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: LLColors.deepCrimson,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Icon(_icon, size: 15, color: LLColors.lifeRed),
                        Text(
                          categoryLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: LLColors.deepCrimson,
                          ),
                        ),
                        if (unread)
                          const Icon(
                            Icons.circle,
                            size: 8,
                            color: LLColors.lifeRed,
                            semanticLabel: 'Unread',
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      title,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: unread ? FontWeight.w800 : FontWeight.w600,
                        color: LLColors.deepShadow,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      body,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: LLColors.deepShadow,
                        height: 1.35,
                      ),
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
}

class LLNotificationTile extends StatelessWidget {
  const LLNotificationTile({
    super.key,
    required this.title,
    required this.subtitle,
    this.unread = false,
    this.onTap,
  });
  final String title;
  final String subtitle;
  final bool unread;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    leading: Icon(
      unread ? Icons.notifications_active_outlined : Icons.notifications_none,
    ),
    title: Text(
      title,
      style: TextStyle(fontWeight: unread ? FontWeight.w800 : FontWeight.w500),
    ),
    subtitle: Text(subtitle),
    trailing: unread
        ? const CircleAvatar(radius: 5, backgroundColor: LLColors.lifeRed)
        : null,
  );
}

class LLListTile extends StatelessWidget {
  const LLListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
  });
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(
      title,
      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: subtitle == null
        ? null
        : Text(
            subtitle!,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 13,
              letterSpacing: 0,
              height: Localizations.localeOf(context).languageCode == 'ur'
                  ? null
                  : 1.25,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: .77),
            ),
          ),
    horizontalTitleGap: 14,
    minTileHeight: 60,
    leading: leading,
    trailing: trailing ?? const Icon(Icons.chevron_right),
    onTap: onTap,
    minVerticalPadding: 9,
  );
}

class LLSwitchTile extends StatelessWidget {
  const LLSwitchTile({
    super.key,
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile(
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    value: value,
    onChanged: onChanged,
    activeThumbColor: LLColors.lifeRed,
    contentPadding: EdgeInsets.zero,
  );
}

class LLConsentTile extends StatelessWidget {
  const LLConsentTile({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });
  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool?> onChanged;
  @override
  Widget build(BuildContext context) => SwitchListTile.adaptive(
    title: Text(title),
    subtitle: Text(description),
    value: value,
    onChanged: onChanged,
    activeThumbColor: LLColors.lifeRed,
    contentPadding: EdgeInsets.zero,
    controlAffinity: ListTileControlAffinity.trailing,
  );
}

/// `.seg.hg2`: glass track with a sliding Pearl thumb, for hero surfaces.
class LLSegmented extends StatelessWidget {
  const LLSegmented({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
    this.labelFor,
    this.onHero = false,
  });
  final List<String> values;
  final String selected;

  /// Display text for a value; the value itself stays the stable key.
  final String Function(String value)? labelFor;

  /// Use the glass style on a dark hero surface.
  final bool onHero;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    if (!onHero) return _material(context);
    final motion = LLMotionPreferences.shouldDisableAnimations(context)
        ? Duration.zero
        : LLMotion.base;
    final index = max(0, values.indexOf(selected));
    return Container(
      constraints: const BoxConstraints(minHeight: 58),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: LLColors.pureWhite.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: LLColors.pureWhite.withValues(alpha: .25)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: motion,
              curve: LLMotion.standard,
              alignment: AlignmentDirectional(
                values.length < 2 ? 0 : -1 + 2 * index / (values.length - 1),
                0,
              ),
              child: FractionallySizedBox(
                widthFactor: 1 / values.length,
                heightFactor: 1,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: LLColors.pureWhite,
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                    boxShadow: [
                      BoxShadow(
                        color: LLColors.shadowSoft,
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final value in values)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: value == selected,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => onChanged(value),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: LLSpacing.touchTarget,
                        ),
                        child: Center(
                          heightFactor: 1,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              labelFor?.call(value) ?? value,
                              style: Theme.of(context).textTheme.labelLarge
                                  ?.copyWith(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: value == selected
                                        ? LLColors.deepShadow
                                        : LLColors.pureWhite,
                                  ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _material(BuildContext context) => SegmentedButton<String>(
    segments: [
      for (final value in values)
        ButtonSegment(
          value: value,
          // A long label shrinks to one line instead of being clipped.
          label: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(labelFor?.call(value) ?? value),
          ),
        ),
    ],
    selected: {selected},
    onSelectionChanged: (values) {
      if (values.isNotEmpty) onChanged(values.first);
    },
  );
}

class LLBottomNav extends StatelessWidget {
  const LLBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onDestinationSelected,
    this.inboxBadge = 0,
    this.labels,
  });
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;
  final int inboxBadge;
  final List<String>? labels;
  static const _items = <(IconData, String)>[
    (Icons.home_outlined, 'Home'),
    (Icons.monitor_heart_outlined, 'Activity'),
    (Icons.water_drop, 'Need blood'),
    (Icons.inbox_outlined, 'Inbox'),
    (Icons.person_outline, 'Profile'),
  ];
  @override
  Widget build(BuildContext context) {
    final textScaleFactor = MediaQuery.textScalerOf(context).scale(1);
    final navHeight =
        LLSpacing.navHeight + (textScaleFactor - 1).clamp(0, 1) * 48;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          child: MediaQuery.withClampedTextScaling(
            maxScaleFactor: 1.3,
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(LLRadii.navBar),
                boxShadow: LLElevation.raised,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(LLRadii.navBar),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 22, sigmaY: 22),
                  child: LLRimBorder(
                    radius: LLRadii.navBar,
                    strength: 1.15,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: (dark ? LLColors.deepShadow : LLColors.pureWhite)
                            .withValues(alpha: dark ? .82 : .88),
                        borderRadius: BorderRadius.circular(LLRadii.navBar),
                      ),
                      child: SizedBox(
                        height: navHeight,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (var i = 0; i < _items.length; i++)
                              Expanded(child: _navItem(context, i)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(BuildContext context, int index) {
    final (icon, defaultLabel) = _items[index];
    final label = labels != null && index < labels!.length
        ? labels![index]
        : defaultLabel;
    final selected = selectedIndex == index;
    final centre = index == 2;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? LLColors.pureWhite : LLColors.deepShadow;
    final color = selected ? ink : ink.withValues(alpha: .7);
    final text = Text(
      label,
      maxLines: 1,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontSize: 13,
        height: Localizations.localeOf(context).languageCode == 'ur' ? null : 1,
        color: color,
        fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
      ),
    );
    var glyph = index == 1
        ? CustomPaint(
            size: const Size.square(LLSpacing.navIcon),
            painter: _EcgPainter(color),
          )
        : Icon(icon, color: color, size: LLSpacing.navIcon);
    if (selected && !centre) {
      glyph = AnimatedContainer(
        duration: LLMotion.fast,
        curve: LLMotion.standard,
        width: 54,
        height: 34,
        decoration: BoxDecoration(
          color: dark ? null : LLColors.redTint50.withValues(alpha: .35),
          gradient: dark
              ? const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [LLColors.lifeRed, LLColors.deepCrimson],
                )
              : null,
          borderRadius: BorderRadius.circular(LLRadii.pill),
        ),
        child: glyph,
      );
    } else {
      glyph = SizedBox(height: 34, child: Center(child: glyph));
    }
    if (index == 3 && inboxBadge > 0) {
      glyph = Badge(label: Text('$inboxBadge'), child: glyph);
    }
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        borderRadius: BorderRadius.circular(LLRadii.navBar),
        onTap: () => onDestinationSelected(index),
        child: centre
            ? Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  const Positioned(
                    top: -35,
                    child: LLPulse(amount: .05, child: _NavDrop()),
                  ),
                  Positioned(
                    left: -14,
                    right: -14,
                    bottom: 15,
                    child: FittedBox(fit: BoxFit.scaleDown, child: text),
                  ),
                ],
              )
            : FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [glyph, const SizedBox(height: 4), text],
                ),
              ),
      ),
    );
  }
}

/// Raised centre action of [LLBottomNav].
class _NavDrop extends StatelessWidget {
  const _NavDrop();

  @override
  Widget build(BuildContext context) => Container(
    width: 62,
    height: 62,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        center: Alignment(-.3, -.45),
        radius: .8,
        colors: [LLColors.redTint50, LLColors.lifeRed, LLColors.deepCrimson],
        stops: [0, .5, 1],
      ),
      boxShadow: [
        BoxShadow(
          color: LLColors.redGlowShadow,
          blurRadius: 16,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: const Center(
      child: CustomPaint(size: Size(30, 34), painter: _DropBeatPainter()),
    ),
  );
}

/// Heartbeat trace used for the Activity destination.
class _EcgPainter extends CustomPainter {
  const _EcgPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final u = size.width / 24;
    canvas.drawPath(
      Path()
        ..moveTo(2 * u, 12 * u)
        ..lineTo(7 * u, 12 * u)
        ..lineTo(10 * u, 5 * u)
        ..lineTo(14 * u, 19 * u)
        ..lineTo(17 * u, 12 * u)
        ..lineTo(22 * u, 12 * u),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2 * u
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_EcgPainter old) => old.color != color;
}

/// White drop with a red heartbeat on the centre action.
class _DropBeatPainter extends CustomPainter {
  const _DropBeatPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * .5, h * .04)
          ..cubicTo(w * .5, h * .04, w * .12, h * .46, w * .12, h * .66)
          ..cubicTo(w * .12, h * .86, w * .29, h * .99, w * .5, h * .99)
          ..cubicTo(w * .71, h * .99, w * .88, h * .86, w * .88, h * .66)
          ..cubicTo(w * .88, h * .46, w * .5, h * .04, w * .5, h * .04)
          ..close(),
        Paint()..color = LLColors.pureWhite,
      )
      ..drawPath(
        Path()
          ..moveTo(w * .22, h * .68)
          ..lineTo(w * .37, h * .68)
          ..lineTo(w * .46, h * .54)
          ..lineTo(w * .57, h * .82)
          ..lineTo(w * .65, h * .68)
          ..lineTo(w * .79, h * .68),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = LLColors.lifeRed,
      );
  }

  @override
  bool shouldRepaint(_DropBeatPainter old) => false;
}

/// Gradient-filled primary surface used by [LLButton].
///
/// Material's FilledButton cannot carry a gradient or a glow, so the filled
/// variants paint their own surface while keeping ink, semantics and the
/// 48dp target.
class _LLGradientSurface extends StatefulWidget {
  const _LLGradientSurface({
    required this.color,
    required this.onPressed,
    required this.minimumHeight,
    required this.child,
    this.padding,
    this.borderRadius,
    this.expandChild = false,
  });

  final Color color;
  final VoidCallback? onPressed;
  final double minimumHeight;
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;
  final bool expandChild;

  @override
  State<_LLGradientSurface> createState() => _LLGradientSurfaceState();
}

class _LLGradientSurfaceState extends State<_LLGradientSurface> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = LLMotionPreferences.shouldDisableAnimations(context);
    final enabled = widget.onPressed != null;
    final corner = widget.borderRadius ?? LLRadii.button;
    final radius = BorderRadius.circular(corner);
    final light = Color.lerp(widget.color, LLColors.pureWhite, .24)!;
    final shade = Color.lerp(widget.color, LLColors.deepShadow, .24)!;
    final ink = Theme.of(context).colorScheme.onPrimary;
    // Nastaliq ink reaches well outside its line box; give Urdu labels a
    // taller line so the gradient pill still contains the script.
    final urdu = Localizations.maybeLocaleOf(context)?.languageCode == 'ur';
    return Semantics(
      button: true,
      enabled: enabled,
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? .97 : 1,
        duration: LLMotion.instant,
        curve: LLMotion.standard,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [light, widget.color, shade],
              stops: const [0, .55, 1],
            ),
            boxShadow: enabled ? LLElevation.glow(widget.color) : null,
          ),
          child: LLRimBorder(
            radius: corner,
            strength: .9,
            child: Material(
              color: Colors.transparent,
              borderRadius: radius,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: enabled
                    ? () {
                        unawaited(HapticFeedback.selectionClick());
                        widget.onPressed!();
                      }
                    : null,
                onHighlightChanged: _setPressed,
                splashColor: LLColors.pureWhite.withValues(alpha: .18),
                highlightColor: LLColors.pureWhite.withValues(alpha: .08),
                child: DefaultTextStyle.merge(
                  style: TextStyle(
                    color: ink,
                    fontFamily: LLTypography.latin,
                    fontFamilyFallback: const [LLTypography.urdu],
                    fontWeight: FontWeight.w800,
                    letterSpacing: .1,
                    height: urdu ? 1.5 : null,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: ink, size: 18),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: widget.minimumHeight,
                      ),
                      child: Padding(
                        padding:
                            widget.padding ??
                            const EdgeInsets.symmetric(
                              horizontal: LLSpacing.screen,
                              vertical: LLSpacing.cardGap,
                            ),
                        child: Center(
                          widthFactor: widget.expandChild ? null : 1,
                          heightFactor: 1,
                          child: widget.child,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Illustrated halo behind [LLEmptyState] content.
class _LLEmptyArt extends StatelessWidget {
  const _LLEmptyArt({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 104,
    child: Stack(
      alignment: Alignment.center,
      children: [
        const CustomPaint(size: Size.square(104), painter: _EmptyHaloPainter()),
        Icon(icon, size: 40, color: LLColors.lifeRed),
      ],
    ),
  );
}

class _EmptyHaloPainter extends CustomPainter {
  const _EmptyHaloPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final centre = bounds.center;
    canvas
      ..drawCircle(
        centre,
        size.width * .5,
        LLBrush.radial(bounds, [
          LLColors.redTint50.withValues(alpha: .18),
          LLColors.redTint50.withValues(alpha: 0),
        ]),
      )
      ..drawCircle(
        centre,
        size.width * .34,
        LLBrush.stroke(LLColors.lifeRed.withValues(alpha: .26), 1.2),
      )
      ..drawCircle(
        centre,
        size.width * .5 - .6,
        LLBrush.stroke(LLColors.lifeRed.withValues(alpha: .12), 1),
      );
  }

  @override
  bool shouldRepaint(_EmptyHaloPainter oldDelegate) => false;
}
