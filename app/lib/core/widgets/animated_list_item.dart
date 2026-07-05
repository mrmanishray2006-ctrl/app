import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// A wrapper widget that applies staggered slide + fade entry animation
/// to a list item. Use [index] to create cascading entrance effects.
///
/// ```dart
/// AnimatedListItem(
///   index: i,
///   child: MyCard(),
/// )
/// ```
class AnimatedListItem extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration baseDelay;
  final Duration duration;
  final Offset slideOffset;

  const AnimatedListItem({
    super.key,
    required this.index,
    required this.child,
    this.baseDelay = const Duration(milliseconds: 50),
    this.duration = const Duration(milliseconds: 400),
    this.slideOffset = const Offset(0, 24),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: baseDelay * index)
        .fadeIn(duration: duration, curve: Curves.easeOutCubic)
        .moveY(
          begin: slideOffset.dy,
          end: 0,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
  }
}

/// Slide-up + fade-in for a single element (non-list).
class AnimatedEntrance extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double slideDistance;

  const AnimatedEntrance({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
    this.slideDistance = 20,
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: delay)
        .fadeIn(duration: duration, curve: Curves.easeOut)
        .moveY(
          begin: slideDistance,
          end: 0,
          duration: duration,
          curve: Curves.easeOut,
        );
  }
}

/// Scale-in animation for hero elements like buttons and icons.
class AnimatedScaleIn extends StatelessWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;

  const AnimatedScaleIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 500),
  });

  @override
  Widget build(BuildContext context) {
    return child
        .animate(delay: delay)
        .scaleXY(begin: 0.8, end: 1.0, duration: duration, curve: Curves.easeOutBack)
        .fadeIn(duration: duration);
  }
}
