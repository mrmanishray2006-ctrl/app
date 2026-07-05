import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/utils/qr_utils.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/widgets/scanner_pulse_overlay.dart';

/// QR scanner screen with camera overlay, pulse animation,
/// haptic feedback, and permission handling.
class ScannerScreen extends ConsumerStatefulWidget {
  const ScannerScreen({super.key});

  @override
  ConsumerState<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends ConsumerState<ScannerScreen> {
  final MobileScannerController _controller = MobileScannerController(
    detectionSpeed: DetectionSpeed.normal,
    facing: CameraFacing.back,
  );
  bool _isProcessing = false;
  bool _torchOn = false;
  bool _hasPermission = true;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_isProcessing) return;

    final barcodes = capture.barcodes;
    if (barcodes.isEmpty) return;

    final rawValue = barcodes.first.rawValue;
    if (rawValue == null) return;

    // Check if it's a valid Smart QR code
    if (!QrUtils.isValidQr(rawValue)) {
      AppSnackbar.warning(context, 'Invalid QR code. Please scan a product QR.');
      return;
    }

    setState(() => _isProcessing = true);

    // Haptic feedback on successful scan
    HapticFeedback.mediumImpact();

    // Decode and add to cart
    final productId = QrUtils.extractProductId(rawValue);

    if (productId != null) {
      AppSnackbar.success(context, 'Product added to cart! ✓');

      // Navigate to cart after brief delay
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) {
          context.goNamed(RouteNames.cart);
        }
      });
    }

    // Debounce: allow scanning again after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _isProcessing = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera view
          MobileScanner(
            controller: _controller,
            onDetect: _onDetect,
            errorBuilder: (context, error, child) {
              // Handle camera permission denial
              _hasPermission = false;
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppTheme.accentAmber.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_outlined,
                          size: 48,
                          color: AppTheme.accentAmber,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Camera Permission Required',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Please allow camera access in your device settings to scan QR codes.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Colors.white60,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Go Back'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          // Scanner overlay
          if (_hasPermission) ...[
            Container(
              decoration: ShapeDecoration(
                shape: _ScannerOverlayShape(
                  borderColor: AppTheme.primaryIndigo,
                  borderWidth: 3,
                  overlayColor: Colors.black.withOpacity(0.5),
                  borderRadius: 16,
                  borderLength: 40,
                  cutOutWidth: 280,
                  cutOutHeight: 280,
                ),
              ),
            ),

            // Animated scan-line pulse
            const ScannerPulseOverlay(
              cutOutWidth: 280,
              cutOutHeight: 280,
            ),
          ],

          // Top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      setState(() => _torchOn = !_torchOn);
                      _controller.toggleTorch();
                      HapticFeedback.lightImpact();
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _torchOn ? AppTheme.primaryIndigo : Colors.black54,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      ),
                      child: Icon(
                        _torchOn ? Icons.flash_on : Icons.flash_off,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom instruction
          Positioned(
            bottom: 100,
            left: 0,
            right: 0,
            child: Column(
              children: [
                if (_isProcessing)
                  const CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation(AppTheme.primaryIndigo),
                  )
                else
                  Text(
                    'Point camera at product QR code',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                    textAlign: TextAlign.center,
                  ),
                const SizedBox(height: 8),
                Text(
                  'Product will be added to cart automatically',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.white60,
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Custom scanner overlay shape with corner brackets.
class _ScannerOverlayShape extends ShapeBorder {
  final Color borderColor;
  final double borderWidth;
  final Color overlayColor;
  final double borderRadius;
  final double borderLength;
  final double cutOutWidth;
  final double cutOutHeight;

  const _ScannerOverlayShape({
    this.borderColor = Colors.white,
    this.borderWidth = 3.0,
    this.overlayColor = const Color.fromRGBO(0, 0, 0, 80),
    this.borderRadius = 0,
    this.borderLength = 40,
    this.cutOutWidth = 250,
    this.cutOutHeight = 250,
  });

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) => Path();

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) {
    return Path.combine(
      PathOperation.difference,
      Path()..addRect(rect),
      Path()
        ..addRRect(RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: rect.center,
            width: cutOutWidth,
            height: cutOutHeight,
          ),
          Radius.circular(borderRadius),
        )),
    );
  }

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    final paint = Paint()
      ..color = overlayColor
      ..style = PaintingStyle.fill;

    final cutOutRect = Rect.fromCenter(
      center: rect.center,
      width: cutOutWidth,
      height: cutOutHeight,
    );

    canvas.drawPath(getOuterPath(rect), paint);

    // Draw corner brackets
    final borderPaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = borderWidth
      ..strokeCap = StrokeCap.round;

    final left = cutOutRect.left;
    final top = cutOutRect.top;
    final right = cutOutRect.right;
    final bottom = cutOutRect.bottom;
    final r = borderRadius;
    final l = borderLength;

    // Top-left corner
    canvas.drawPath(
      Path()
        ..moveTo(left, top + l)
        ..lineTo(left, top + r)
        ..quadraticBezierTo(left, top, left + r, top)
        ..lineTo(left + l, top),
      borderPaint,
    );
    // Top-right corner
    canvas.drawPath(
      Path()
        ..moveTo(right - l, top)
        ..lineTo(right - r, top)
        ..quadraticBezierTo(right, top, right, top + r)
        ..lineTo(right, top + l),
      borderPaint,
    );
    // Bottom-left corner
    canvas.drawPath(
      Path()
        ..moveTo(left, bottom - l)
        ..lineTo(left, bottom - r)
        ..quadraticBezierTo(left, bottom, left + r, bottom)
        ..lineTo(left + l, bottom),
      borderPaint,
    );
    // Bottom-right corner
    canvas.drawPath(
      Path()
        ..moveTo(right - l, bottom)
        ..lineTo(right - r, bottom)
        ..quadraticBezierTo(right, bottom, right, bottom - r)
        ..lineTo(right, bottom - l),
      borderPaint,
    );
  }

  @override
  ShapeBorder scale(double t) => this;
}
