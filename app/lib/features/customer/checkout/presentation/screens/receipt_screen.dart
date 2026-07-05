import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';

/// Digital receipt screen after successful payment with staggered animations.
class ReceiptScreen extends ConsumerWidget {
  final String orderId;
  const ReceiptScreen({super.key, required this.orderId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const SizedBox(height: 20),
              // Animated success icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.accentEmerald.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle_rounded, size: 56, color: AppTheme.accentEmerald),
              )
                  .animate()
                  .scaleXY(begin: 0.3, end: 1, duration: 500.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 400.ms),
              const SizedBox(height: 16),
              Text('Order Confirmed!', style: Theme.of(context).textTheme.headlineMedium)
                  .animate()
                  .fadeIn(delay: 300.ms, duration: 400.ms),
              const SizedBox(height: 4),
              Text(Formatters.orderId(orderId), style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textMuted))
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 400.ms),
              const SizedBox(height: 24),

              // Receipt card with staggered sections
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                  border: Border.all(color: AppTheme.darkBorder),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Receipt', style: Theme.of(context).textTheme.headlineSmall),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.accentEmerald.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          ),
                          child: const Text('Paid', style: TextStyle(color: AppTheme.accentEmerald, fontSize: 12, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('My Store', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
                    Text(Formatters.dateTime(DateTime.now()), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
                    const Divider(height: 32, color: AppTheme.darkBorder),

                    // Items
                    ...[
                      ('Wireless Earbuds', 1, 1299.0),
                      ('Phone Case', 2, 499.0),
                      ('USB Cable', 1, 199.0),
                    ].map((item) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(item.$1, style: Theme.of(context).textTheme.bodyMedium),
                                  Text('${Formatters.currency(item.$3)} × ${item.$2}', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
                                ],
                              ),
                            ),
                            Text(Formatters.currency(item.$3 * item.$2), style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                          ],
                        ),
                      );
                    }),

                    const Divider(height: 24, color: AppTheme.darkBorder),

                    // Totals
                    _ReceiptRow('Subtotal', Formatters.currency(2496)),
                    const SizedBox(height: 6),
                    _ReceiptRow('GST (18%)', '+ ${Formatters.currency(449.28)}'),
                    const SizedBox(height: 6),
                    _ReceiptRow('Discount (5%)', '- ${Formatters.currency(124.80)}'),
                    const Divider(height: 24, color: AppTheme.darkBorder),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Paid', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        Text(Formatters.currency(2820.48), style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: AppTheme.accentEmerald, fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ReceiptRow('Payment Method', 'UPI'),
                    const SizedBox(height: 6),
                    _ReceiptRow('Transaction ID', 'TXN-${orderId.substring(0, 8).toUpperCase()}'),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 500.ms, duration: 500.ms)
                  .moveY(begin: 20, end: 0, duration: 500.ms, curve: Curves.easeOut),
              const SizedBox(height: 24),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      label: 'Download',
                      icon: Icons.download_outlined,
                      isOutlined: true,
                      onPressed: () {},
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      label: 'Share',
                      icon: Icons.share_outlined,
                      isOutlined: true,
                      onPressed: () {},
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 400.ms),
              const SizedBox(height: 16),
              AppButton(
                label: 'Back to Home',
                icon: Icons.home_outlined,
                onPressed: () => context.goNamed(RouteNames.customerHome),
              )
                  .animate()
                  .fadeIn(delay: 900.ms, duration: 400.ms),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReceiptRow extends StatelessWidget {
  final String label;
  final String value;
  const _ReceiptRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
        Text(value, style: Theme.of(context).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
      ],
    );
  }
}
