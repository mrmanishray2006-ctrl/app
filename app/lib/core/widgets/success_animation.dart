import 'dart:math';
import 'package:flutter/material.dart';
import 'package:smart_qr_billing/core/config/theme.dart';

/// Animated success check with radiating rings and confetti particles.
/// Pure Flutter — no Lottie JSON required.
class SuccessAnimation extends StatefulWidget {
  final double size;
  final VoidCallback? onComplete;

  const SuccessAnimation({
    super.key,
    this.size = 120,
    this.onComplete,
  });

  @override
  State<SuccessAnimation> createState() => _SuccessAnimationState();
}

class _SuccessAnimationState extends State<SuccessAnimation>
    with TickerProviderStateMixin {
  late AnimationController _ringController;
  late AnimationController _checkController;
  late AnimationController _confettiController;

  late Animation<double> _ringScale;
  late Animation<double> _ringOpacity;
  late Animation<double> _checkProgress;
  late Animation<double> _confettiProgress;

  @override
  void initState() {
    super.initState();

    // Ring burst animation
    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _ringScale = Tween<double>(begin: 0.5, end: 1.4).animate(
      CurvedAnimation(parent: _ringController, curve: Curves.easeOutCubic),
    );
    _ringOpacity = Tween<double>(begin: 0.6, end: 0.0).animate(
      CurvedAnimation(parent: _ringController, curve: Curves.easeOut),
    );

    // Check mark draw animation
    _checkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _checkProgress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _checkController, curve: Curves.easeOutCubic),
    );

    // Confetti particle animation
    _confettiController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _confettiProgress = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _confettiController, curve: Curves.easeOut),
    );

    // Sequence: ring → check → confetti
    _ringController.forward().then((_) {
      _checkController.forward().then((_) {
        _confettiController.forward().then((_) {
          widget.onComplete?.call();
        });
      });
    });
  }

  @override
  void dispose() {
    _ringController.dispose();
    _checkController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size * 1.8,
      height: widget.size * 1.8,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Radiating ring
          AnimatedBuilder(
            animation: _ringController,
            builder: (context, child) {
              return Opacity(
                opacity: _ringOpacity.value,
                child: Container(
                  width: widget.size * _ringScale.value,
                  height: widget.size * _ringScale.value,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.accentEmerald,
                      width: 3,
                    ),
                  ),
                ),
              );
            },
          ),

          // Green circle + check mark
          AnimatedBuilder(
            animation: _checkController,
            builder: (context, child) {
              return Transform.scale(
                scale: 0.5 + (_checkProgress.value * 0.5),
                child: Container(
                  width: widget.size * 0.7,
                  height: widget.size * 0.7,
                  decoration: BoxDecoration(
                    color: AppTheme.accentEmerald.withOpacity(0.15),
                    shape: BoxShape.circle,
                  ),
                  child: CustomPaint(
                    painter: _CheckPainter(
                      progress: _checkProgress.value,
                      color: AppTheme.accentEmerald,
                      strokeWidth: 4,
                    ),
                  ),
                ),
              );
            },
          ),

          // Confetti particles
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                size: Size(widget.size * 1.8, widget.size * 1.8),
                painter: _ConfettiPainter(
                  progress: _confettiProgress.value,
                  particleCount: 12,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Draws an animated check mark.
class _CheckPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _CheckPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final unit = size.width * 0.15;

    // Check mark: two line segments
    final p1 = Offset(cx - unit * 1.2, cy);
    final p2 = Offset(cx - unit * 0.2, cy + unit * 0.9);
    final p3 = Offset(cx + unit * 1.3, cy - unit * 0.8);

    final path = Path();
    if (progress <= 0.5) {
      // First stroke (short leg)
      final t = progress / 0.5;
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(
        p1.dx + (p2.dx - p1.dx) * t,
        p1.dy + (p2.dy - p1.dy) * t,
      );
    } else {
      // Full first stroke + second stroke
      path.moveTo(p1.dx, p1.dy);
      path.lineTo(p2.dx, p2.dy);
      final t = (progress - 0.5) / 0.5;
      path.lineTo(
        p2.dx + (p3.dx - p2.dx) * t,
        p2.dy + (p3.dy - p2.dy) * t,
      );
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_CheckPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// Draws small colorful confetti particles radiating outward.
class _ConfettiPainter extends CustomPainter {
  final double progress;
  final int particleCount;

  static final _colors = [
    AppTheme.accentEmerald,
    AppTheme.primaryIndigo,
    AppTheme.primaryViolet,
    AppTheme.accentAmber,
    const Color(0xFF34D399),
    const Color(0xFF818CF8),
  ];

  _ConfettiPainter({required this.progress, this.particleCount = 12});

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;

    final rng = Random(42); // Fixed seed for deterministic pattern
    final cx = size.width / 2;
    final cy = size.height / 2;
    final maxRadius = size.width * 0.45;

    for (int i = 0; i < particleCount; i++) {
      final angle = (2 * pi * i / particleCount) + rng.nextDouble() * 0.5;
      final distance = maxRadius * progress * (0.6 + rng.nextDouble() * 0.4);
      final opacity = (1.0 - progress).clamp(0.0, 1.0);
      final particleSize = 3.0 + rng.nextDouble() * 3.0;

      final paint = Paint()
        ..color = _colors[i % _colors.length].withOpacity(opacity)
        ..style = PaintingStyle.fill;

      final x = cx + cos(angle) * distance;
      final y = cy + sin(angle) * distance;

      // Mix circles and rounded rects
      if (i % 3 == 0) {
        canvas.drawCircle(Offset(x, y), particleSize, paint);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset(x, y),
              width: particleSize * 1.5,
              height: particleSize,
            ),
            const Radius.circular(2),
          ),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
