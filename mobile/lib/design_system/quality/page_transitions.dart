import 'package:material_ui/material_ui.dart';

import '../motion_preferences.dart';
import '../motion_tokens.dart';

/// Shared page transition: the incoming page fades up from 98.5% with a short
/// horizontal drift, and the outgoing page stays put so the stack does not
/// wobble. Reduced motion gets a plain swap.
class LLPageTransitionsBuilder extends PageTransitionsBuilder {
  const LLPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (route.isFirst || LLMotionPreferences.shouldDisableAnimations(context)) {
      return child;
    }
    final forward = CurvedAnimation(
      parent: animation,
      curve: LLMotion.standard,
      reverseCurve: LLMotion.accelerate,
    );
    final fade = CurvedAnimation(
      parent: animation,
      curve: const Interval(0, .6, curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: fade,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(.06, .012),
          end: Offset.zero,
        ).animate(forward),
        child: ScaleTransition(
          scale: Tween<double>(begin: .986, end: 1).animate(forward),
          child: child,
        ),
      ),
    );
  }
}
