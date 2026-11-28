import 'package:flutter/material.dart';

import 'app_sizes.dart';

/// Màn mới trượt nhẹ từ dưới lên và hiện dần.
class SlideUpPageTransitionsBuilder extends PageTransitionsBuilder {
  const SlideUpPageTransitionsBuilder();

  @override
  Duration get transitionDuration => AppSizes.motionSlow;

  @override
  Duration get reverseTransitionDuration => AppSizes.motionFast;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, AppSizes.pageSlideFraction),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
