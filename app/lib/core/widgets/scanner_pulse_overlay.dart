import 'package:flutter/material.dart';
import 'package:smart_qr_billing/core/config/theme.dart';

/// Animated pulsing scan-line that sweeps vertically over the QR scanner
/// cutout area, giving the scanner a live, dynamic feel.
class ScannerPulseOverlay extends StatefulWidget {
  final double cutOutWidth;
  final double cutOutHeight;

  const ScannerPulseOverlay({
    super.key,
    this.cutOutWidth = 280,
    this.cutOutHeight = 280,
  });

  @override
  State<ScannerPulseOverlay> createState() => _ScannerPulseOverlayState();
}

class _ScannerPulseOverlayState extends State<ScannerPulseOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scanLinePosition;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat(reverse: true);

    _scanLinePosition = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _ScanLinePainter(
            progress: _scanLinePosition.value,
            cutOutWidth: widget.cutOutWidth,
            cutOutHeight: widget.cutOutHeight,
          ),
        );
      },
    );
  }
}

class _ScanLinePainter extends CustomPainter {
  final double progress;
  final double cutOutWidth;
  final double cutOutHeight;

  _ScanLinePainter({
    required this.progress,
    required this.cutOutWidth,
    required this.cutOutHeight,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cutOutRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cutOutWidth,
      height: cutOutHeight,
    );

    final lineY =
        cutOutRect.top + (cutOutRect.height * progress);

    // Scan line with gradient fade
    final paint = Paint()
      ..shader = LinearGradient(
        colors: [
          AppTheme.primaryIndigo.withOpacity(0),
          AppTheme.primaryIndigo.withOpacity(0.6),
          AppTheme.primaryViolet.withOpacity(0.6),
          AppTheme.primaryIndigo.withOpacity(0),
        ],
        stops: const [0.0, 0.3, 0.7, 1.0],
      ).createShader(
        Rect.fromLTWH(cutOutRect.left, lineY - 1, cutOutRect.width, 2),
      )
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(cutOutRect.left + 8, lineY),
      Offset(cutOutRect.right - 8, lineY),
      paint,
    );

    // Subtle glow beneath the scan line
    final glowPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          AppTheme.primaryIndigo.withOpacity(0.12),
          AppTheme.primaryIndigo.withOpacity(0),
        ],
      ).createShader(
        Rect.fromLTWH(
          cutOutRect.left + 8,
          lineY,
          cutOutRect.width - 16,
          20,
        ),
      )
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTWH(
        cutOutRect.left + 8,
        lineY,
        cutOutRect.width - 16,
        20,
      ),
      glowPaint,
    );
  }

  @override
  bool shouldRepaint(_ScanLinePainter oldDelegate) =>
      oldDelegate.progress != progress;
}
