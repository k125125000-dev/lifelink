import 'dart:async';

import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../design_tokens.dart';
import '../motion_preferences.dart';
import '../motion_tokens.dart';

/// Wraps any surface with press feedback: a 3% squeeze, optional haptics and a
/// real button role for screen readers.
class LLPressable extends StatefulWidget {
  const LLPressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.semanticLabel,
    this.pressedScale = .975,
    this.haptic = true,
    this.behavior = HitTestBehavior.opaque,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final String? semanticLabel;
  final double pressedScale;
  final bool haptic;
  final HitTestBehavior behavior;

  @override
  State<LLPressable> createState() => _LLPressableState();
}

class _LLPressableState extends State<LLPressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = LLMotionPreferences.shouldDisableAnimations(context);
    final scale = _pressed && !reduceMotion ? widget.pressedScale : 1.0;
    final enabled = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: enabled,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: widget.behavior,
        onTapDown: enabled ? (_) => _setPressed(true) : null,
        onTapCancel: enabled ? () => _setPressed(false) : null,
        onTapUp: enabled ? (_) => _setPressed(false) : null,
        onTap: widget.onTap == null
            ? null
            : () {
                if (widget.haptic) {
                  unawaited(HapticFeedback.selectionClick());
                }
                widget.onTap!();
              },
        onLongPress: widget.onLongPress,
        child: AnimatedScale(
          scale: scale,
          duration: LLMotion.instant,
          curve: LLMotion.standard,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Fade-and-rise entrance used for lists and sheets.
///
/// Delayed starts are expressed as an interval inside one controller, so no
/// timers are left behind in widget tests.
class LLAppear extends StatefulWidget {
  const LLAppear({
    super.key,
    required this.child,
    this.delay = LLMotion.instant,
    this.duration = LLMotion.slow,
    this.offset = const Offset(0, 14),
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final Offset offset;

  @override
  State<LLAppear> createState() => _LLAppearState();
}

class _LLAppearState extends State<LLAppear>
    with SingleTickerProviderStateMixin {
  late final Duration _total = widget.delay + widget.duration;
  late final double _start =
      _total.inMicroseconds == 0
      ? 0
      : widget.delay.inMicroseconds / _total.inMicroseconds;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _total == Duration.zero ? LLMotion.instant : _total,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(_start, 1, curve: LLMotion.standard),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (LLMotionPreferences.shouldDisableAnimations(context)) {
      _controller.value = 1;
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _progress,
    builder: (context, child) {
      final value = _progress.value.clamp(0.0, 1.0);
      return Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, widget.offset.dy * (1 - value)),
          child: child,
        ),
      );
    },
    child: widget.child,
  );
}

/// Convenience wrapper for lists: each item starts a little later than the one
/// before it, capped so long lists do not feel slow.
class LLStagger extends StatelessWidget {
  const LLStagger({
    super.key,
    required this.index,
    required this.child,
    this.step = LLMotion.instant,
    this.maxIndex = 8,
  });

  final int index;
  final Widget child;
  final Duration step;
  final int maxIndex;

  @override
  Widget build(BuildContext context) => LLAppear(
    delay: step * index.clamp(0, maxIndex),
    child: child,
  );
}

/// Shimmering placeholder block. Falls back to a static tint when the platform
/// asks for reduced motion.
class LLShimmer extends StatefulWidget {
  const LLShimmer({
    super.key,
    this.width,
    this.height = 16,
    this.radius = 8,
  });

  final double? width;
  final double height;
  final double radius;

  @override
  State<LLShimmer> createState() => _LLShimmerState();
}

class _LLShimmerState extends State<LLShimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: LLMotion.shimmer,
  );
  bool _running = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = LLMotionPreferences.shouldDisableAnimations(context);
    if (reduce) {
      _running = false;
      _controller.stop();
      _controller.value = 0;
    } else if (!_running) {
      _running = true;
      unawaited(_controller.repeat());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final base = LLColors.redTint50.withValues(alpha: dark ? .18 : .24);
    final highlight = (dark ? LLColors.pureWhite : LLColors.pureWhite)
        .withValues(alpha: dark ? .16 : .65);
    final radius = BorderRadius.circular(widget.radius);
    return Semantics(
      label: 'Loading',
      child: ExcludeSemantics(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            final shift = _controller.value * 4 - 2;
            return Container(
              width: widget.width ?? double.infinity,
              height: widget.height,
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: LinearGradient(
                  begin: Alignment(shift - 1, -.4),
                  end: Alignment(shift + 1, .4),
                  colors: [base, highlight, base],
                  stops: const [0, .5, 1],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Slow heartbeat scale for live indicators. One beat every 1.2s, never more.
class LLPulse extends StatefulWidget {
  const LLPulse({
    super.key,
    required this.child,
    this.amount = .06,
    this.always = false,
  });

  final Widget child;
  final double amount;
  final bool always;

  @override
  State<LLPulse> createState() => _LLPulseState();
}

class _LLPulseState extends State<LLPulse> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: LLMotion.base * 5,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: 1 + widget.amount,
  ).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, .35, curve: Curves.easeOut),
      reverseCurve: const Interval(.35, 1, curve: Curves.easeInOut),
    ),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (LLMotionPreferences.shouldDisableAnimations(context)) {
      _controller.value = 0;
    } else {
      unawaited(_controller.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScaleTransition(
    scale: _scale,
    child: widget.child,
  );
}
