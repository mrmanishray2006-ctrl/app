import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';

/// Checkout screen with final bill preview before payment.
class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Store info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.darkCard,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppTheme.darkBorder),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryIndigo.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    ),
                    child: const Icon(Icons.store, color: AppTheme.primaryIndigo),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('My Store', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                      Text('Verified Merchant', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.accentEmerald)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Order summary
            Text('Order Summary', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ...List.generate(3, (i) {
              final items = [('Wireless Earbuds', 1299.0, 1), ('Phone Case', 499.0, 2), ('USB Cable', 199.0, 1)];
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: AppTheme.darkBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(items[i].$1, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w500, color: AppTheme.textPrimary)),
                          Text('${Formatters.currency(items[i].$2)} × ${items[i].$3}', style: Theme.of(context).textTheme.bodySmall),
                        ],
                      ),
                    ),
                    Text(Formatters.currency(items[i].$2 * items[i].$3), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                  ],
                ),
              );
            }),

            const SizedBox(height: 20),

            // Bill breakdown
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppTheme.darkBorder),
              ),
              child: Column(
                children: [
                  _Row('Subtotal', Formatters.currency(2496)),
                  const SizedBox(height: 10),
                  _Row('GST (18%)', '+ ${Formatters.currency(449.28)}'),
                  const SizedBox(height: 10),
                  _Row('Discount (5%)', '- ${Formatters.currency(124.80)}', color: AppTheme.accentEmerald),
                  const Divider(height: 24, color: AppTheme.darkBorder),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Payable', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      Text(Formatters.currency(2820.48), style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: AppTheme.accentEmerald, fontWeight: FontWeight.w700)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Payment method
            Text('Payment Method', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryIndigo.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: AppTheme.primaryIndigo.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.account_balance, color: AppTheme.primaryIndigo),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('UPI Payment', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                        Text('Google Pay, PhonePe, Paytm & more', style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                  const Icon(Icons.check_circle, color: AppTheme.primaryIndigo, size: 22),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Pay button
            AppButton(
              label: 'Pay ${Formatters.currency(2820.48)}',
              icon: Icons.lock_outlined,
              onPressed: () => context.goNamed(RouteNames.payment, pathParameters: {'orderId': 'demo_order_1'}),
            ),
            const SizedBox(height: 8),
            Center(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.shield_outlined, size: 14, color: AppTheme.textMuted),
                  const SizedBox(width: 4),
                  Text('Secured by Razorpay', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppTheme.textMuted)),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  const _Row(this.label, this.value, {this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary)),
        Text(value, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color ?? AppTheme.textPrimary, fontWeight: FontWeight.w500)),
      ],
    );
  }
}
