import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';

/// Subscription management screen.
class SubscriptionScreen extends ConsumerWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Subscription')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Current plan card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                boxShadow: AppTheme.glowShadow,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.workspace_premium_rounded, color: Colors.white, size: 28),
                      const SizedBox(width: 12),
                      Text('Pro Plan', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('Monthly', style: TextStyle(color: Colors.white60, fontSize: 13)),
                        Text(Formatters.currency(499), style: Theme.of(context).textTheme.displaySmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w700)),
                      ]),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                        ),
                        child: const Text('Active', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: Colors.white24),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Renews on', style: TextStyle(color: Colors.white60)),
                      Text('15 Aug 2026', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Auto-renew', style: TextStyle(color: Colors.white60)),
                      const Text('Enabled', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Plan features
            Text('Plan Features', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            ...[
              ('Unlimited Products', Icons.inventory_2, true),
              ('QR Code Generation', Icons.qr_code_2, true),
              ('PDF Export', Icons.picture_as_pdf, true),
              ('Sales Reports', Icons.bar_chart, true),
              ('Priority Support', Icons.support_agent, true),
              ('Multi-store', Icons.store, false),
            ].map((feature) {
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  border: Border.all(color: AppTheme.darkBorder),
                ),
                child: Row(
                  children: [
                    Icon(feature.$2, size: 20, color: feature.$3 ? AppTheme.accentEmerald : AppTheme.textMuted),
                    const SizedBox(width: 12),
                    Expanded(child: Text(feature.$1, style: Theme.of(context).textTheme.bodyMedium)),
                    Icon(feature.$3 ? Icons.check_circle : Icons.lock_outline,
                        size: 20, color: feature.$3 ? AppTheme.accentEmerald : AppTheme.textMuted),
                  ],
                ),
              );
            }),
            const SizedBox(height: 24),

            // Manage button
            AppButton(label: 'Manage Subscription', icon: Icons.settings, isOutlined: true, onPressed: () {}),
            const SizedBox(height: 12),
            AppButton(
              label: 'Cancel Subscription',
              icon: Icons.cancel_outlined,
              isOutlined: true,
              backgroundColor: AppTheme.accentRose,
              foregroundColor: AppTheme.accentRose,
              onPressed: () {},
            ),
          ],
        ),
      ),
    );
  }
}
