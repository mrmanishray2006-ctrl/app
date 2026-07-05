import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/providers/auth_provider.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/widgets/animated_list_item.dart';
import 'package:smart_qr_billing/features/auth/data/auth_repository.dart';

/// Customer home screen with animated scan hero, quick info cards,
/// and staggered recent order list.
class CustomerHomeScreen extends ConsumerWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hi, ${user?.name ?? 'Customer'} 👋',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Ready to shop?',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.darkSurface,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: AppTheme.darkBorder),
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.logout_rounded, size: 22),
                      onPressed: () async {
                        try {
                          final authRepo = ref.read(authRepositoryProvider);
                          await authRepo.logout();
                          ref.read(currentUserProvider.notifier).setUser(null);
                          if (context.mounted) context.goNamed(RouteNames.login);
                        } catch (e) {
                          if (context.mounted) {
                            AppSnackbar.error(context, 'Logout failed. Please try again.');
                          }
                        }
                      },
                    ),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .moveY(begin: -8, end: 0, duration: 400.ms),
              const SizedBox(height: 32),

              // Scan button hero with pulse
              GestureDetector(
                onTap: () => context.goNamed(RouteNames.scanner),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  decoration: BoxDecoration(
                    gradient: AppTheme.primaryGradient,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    boxShadow: AppTheme.glowShadow,
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner_rounded,
                          size: 56,
                          color: Colors.white,
                        ),
                      )
                          .animate(onPlay: (c) => c.repeat(reverse: true))
                          .scaleXY(begin: 1.0, end: 1.08, duration: 1200.ms, curve: Curves.easeInOut),
                      const SizedBox(height: 16),
                      Text(
                        'Scan Product QR',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tap to open camera scanner',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white60),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .scaleXY(begin: 0.9, end: 1, delay: 200.ms, duration: 400.ms, curve: Curves.easeOutBack)
                  .fadeIn(delay: 200.ms, duration: 400.ms),
              const SizedBox(height: 24),

              // Quick info cards with staggered entrance
              Row(
                children: [
                  Expanded(
                    child: AnimatedListItem(
                      index: 0,
                      baseDelay: 400.ms,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: AppTheme.darkBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.shopping_cart_outlined, color: AppTheme.accentEmerald, size: 24),
                            const SizedBox(height: 8),
                            Text('3 items', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text('in your cart', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedListItem(
                      index: 1,
                      baseDelay: 400.ms,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: AppTheme.darkBorder),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.receipt_long_outlined, color: AppTheme.primaryViolet, size: 24),
                            const SizedBox(height: 8),
                            Text('12 orders', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                            Text('completed', style: Theme.of(context).textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent orders with staggered animation
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Recent Orders', style: Theme.of(context).textTheme.headlineSmall),
                  TextButton(
                    onPressed: () => context.goNamed(RouteNames.customerOrderHistory),
                    child: const Text('View All'),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 400.ms),
              const SizedBox(height: 8),
              ...List.generate(3, (i) {
                return AnimatedListItem(
                  index: i,
                  baseDelay: 700.ms,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: AppTheme.darkBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.accentEmerald.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.check_circle_outline, color: AppTheme.accentEmerald, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(Formatters.orderId('cust${i}order1'), style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                              Text('${2 + i} items • ${Formatters.date(DateTime.now().subtract(Duration(days: i)))}', style: Theme.of(context).textTheme.bodySmall),
                            ],
                          ),
                        ),
                        Text(Formatters.currency(250.0 + i * 180), style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppTheme.accentEmerald, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
