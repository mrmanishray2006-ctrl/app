import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';
import 'package:smart_qr_billing/core/widgets/success_animation.dart';

/// Payment processing screen with Razorpay integration and success animation.
class PaymentScreen extends ConsumerStatefulWidget {
  final String orderId;
  const PaymentScreen({super.key, required this.orderId});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  _PaymentState _state = _PaymentState.processing;

  @override
  void initState() {
    super.initState();
    _simulatePayment();
  }

  Future<void> _simulatePayment() async {
    // Simulate Razorpay payment processing
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _state = _PaymentState.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            switchInCurve: Curves.easeOut,
            child: _state == _PaymentState.processing
                ? _buildProcessing(context)
                : _state == _PaymentState.success
                    ? _buildSuccess(context)
                    : _buildFailed(context),
          ),
        ),
      ),
    );
  }

  Widget _buildProcessing(BuildContext context) {
    return Center(
      key: const ValueKey('processing'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppTheme.primaryIndigo.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const SizedBox(
              width: 48,
              height: 48,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation(AppTheme.primaryIndigo),
              ),
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.95, end: 1.05, duration: 800.ms),
          const SizedBox(height: 28),
          Text('Processing Payment...',
              style: Theme.of(context).textTheme.headlineSmall)
              .animate()
              .fadeIn(duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Please wait while we process your payment',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                ),
          )
              .animate()
              .fadeIn(delay: 200.ms, duration: 400.ms),
          const SizedBox(height: 16),
          Text(
            Formatters.currency(2820.48),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppTheme.primaryIndigo,
                  fontWeight: FontWeight.w700,
                ),
          )
              .animate()
              .fadeIn(delay: 400.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildSuccess(BuildContext context) {
    return Center(
      key: const ValueKey('success'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Animated success check with confetti
          const SuccessAnimation(size: 100),
          const SizedBox(height: 24),
          Text('Payment Successful!',
              style: Theme.of(context).textTheme.headlineMedium)
              .animate()
              .fadeIn(delay: 800.ms, duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            Formatters.currency(2820.48),
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  color: AppTheme.accentEmerald,
                  fontWeight: FontWeight.w700,
                ),
          )
              .animate()
              .fadeIn(delay: 1000.ms, duration: 400.ms),
          const SizedBox(height: 8),
          Text(
            'Transaction ID: TXN-${widget.orderId.substring(0, 8).toUpperCase()}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted),
          )
              .animate()
              .fadeIn(delay: 1200.ms, duration: 400.ms),
          const SizedBox(height: 32),
          AppButton(
            label: 'View Receipt',
            icon: Icons.receipt_long_outlined,
            onPressed: () => context.goNamed(
              RouteNames.receipt,
              pathParameters: {'orderId': widget.orderId},
            ),
          )
              .animate()
              .fadeIn(delay: 1400.ms, duration: 400.ms)
              .moveY(begin: 16, end: 0, duration: 400.ms),
          const SizedBox(height: 12),
          AppButton(
            label: 'Back to Home',
            icon: Icons.home_outlined,
            isOutlined: true,
            onPressed: () => context.goNamed(RouteNames.customerHome),
          )
              .animate()
              .fadeIn(delay: 1600.ms, duration: 400.ms),
        ],
      ),
    );
  }

  Widget _buildFailed(BuildContext context) {
    return Center(
      key: const ValueKey('failed'),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.accentRose.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.close_rounded, size: 56, color: AppTheme.accentRose),
          )
              .animate()
              .scaleXY(begin: 0.5, end: 1, duration: 400.ms, curve: Curves.easeOutBack),
          const SizedBox(height: 24),
          Text('Payment Failed',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          Text(
            'Something went wrong. Please try again.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textMuted,
                ),
          ),
          const SizedBox(height: 32),
          AppButton(
            label: 'Retry Payment',
            icon: Icons.refresh_rounded,
            onPressed: () {
              setState(() => _state = _PaymentState.processing);
              _simulatePayment();
            },
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Cancel',
            icon: Icons.arrow_back,
            isOutlined: true,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

enum _PaymentState { processing, success, failed }
