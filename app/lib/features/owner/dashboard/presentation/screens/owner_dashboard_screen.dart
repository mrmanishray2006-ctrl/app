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
import 'package:smart_qr_billing/core/widgets/stat_card.dart';
import 'package:smart_qr_billing/features/auth/data/auth_repository.dart';

/// Owner dashboard with sales stats, low stock alerts, and quick actions.
class OwnerDashboardScreen extends ConsumerWidget {
  const OwnerDashboardScreen({super.key});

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
                        'Hello, ${user?.name ?? 'Owner'} 👋',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        Formatters.date(DateTime.now()),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppTheme.textMuted,
                            ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      // Notifications
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.darkSurface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: AppTheme.darkBorder),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_outlined,
                              size: 22),
                          onPressed: () {
                            AppSnackbar.info(context, 'No new notifications');
                          },
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Logout
                      Container(
                        decoration: BoxDecoration(
                          color: AppTheme.darkSurface,
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                          border: Border.all(color: AppTheme.darkBorder),
                        ),
                        child: IconButton(
                          icon:
                              const Icon(Icons.logout_rounded, size: 22),
                          onPressed: () async {
                            try {
                              final authRepo =
                                  ref.read(authRepositoryProvider);
                              await authRepo.logout();
                              ref
                                  .read(currentUserProvider.notifier)
                                  .setUser(null);
                              if (context.mounted) {
                                context.goNamed(RouteNames.login);
                              }
                            } catch (e) {
                              if (context.mounted) {
                                AppSnackbar.error(context, 'Logout failed. Please try again.');
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              )
                  .animate()
                  .fadeIn(duration: 400.ms)
                  .moveY(begin: -10, end: 0, duration: 400.ms),
              const SizedBox(height: 24),

              // Stats grid with staggered entrance
              GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.1,
                children: [
                  AnimatedListItem(
                    index: 0,
                    child: StatCard(
                      title: "Today's Sales",
                      value: Formatters.currency(12450),
                      icon: Icons.trending_up_rounded,
                      iconColor: AppTheme.accentEmerald,
                      subtitle: '+12% from yesterday',
                      onTap: () => context.goNamed(RouteNames.salesDashboard),
                    ),
                  ),
                  AnimatedListItem(
                    index: 1,
                    child: StatCard(
                      title: 'Active Products',
                      value: '48',
                      icon: Icons.inventory_2_outlined,
                      iconColor: AppTheme.primaryIndigo,
                      onTap: () => context.goNamed(RouteNames.productList),
                    ),
                  ),
                  AnimatedListItem(
                    index: 2,
                    child: StatCard(
                      title: 'Low Stock Items',
                      value: '5',
                      icon: Icons.warning_amber_rounded,
                      iconColor: AppTheme.accentAmber,
                      onTap: () => context.goNamed(RouteNames.inventory),
                    ),
                  ),
                  AnimatedListItem(
                    index: 3,
                    child: StatCard(
                      title: 'Total Orders',
                      value: '127',
                      icon: Icons.receipt_long_outlined,
                      iconColor: AppTheme.primaryViolet,
                      onTap: () =>
                          context.goNamed(RouteNames.ownerOrderHistory),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Subscription status card
              AnimatedEntrance(
                delay: 300.ms,
                child: Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1a1148), Color(0xFF2d1b69)],
                    ),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                    border: Border.all(
                      color: AppTheme.primaryViolet.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryViolet.withOpacity(0.2),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusSm),
                        ),
                        child: const Icon(
                          Icons.workspace_premium_rounded,
                          color: AppTheme.primaryViolet,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pro Plan Active',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              'Renews on 15 Aug 2026',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(color: AppTheme.textMuted),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () =>
                            context.goNamed(RouteNames.subscription),
                        child: const Text('Manage'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Quick actions
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.headlineSmall,
              )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 400.ms),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: AnimatedListItem(
                      index: 0,
                      baseDelay: 450.ms,
                      child: _QuickAction(
                        icon: Icons.add_box_outlined,
                        label: 'Add Product',
                        onTap: () => context.goNamed(RouteNames.productForm),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedListItem(
                      index: 1,
                      baseDelay: 450.ms,
                      child: _QuickAction(
                        icon: Icons.qr_code_2_outlined,
                        label: 'QR Codes',
                        onTap: () => context.goNamed(RouteNames.qrList),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AnimatedListItem(
                      index: 2,
                      baseDelay: 450.ms,
                      child: _QuickAction(
                        icon: Icons.picture_as_pdf_outlined,
                        label: 'Export PDF',
                        onTap: () => context.goNamed(RouteNames.pdfExport),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Recent orders section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recent Orders',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  TextButton(
                    onPressed: () =>
                        context.goNamed(RouteNames.ownerOrderHistory),
                    child: const Text('View All'),
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 550.ms, duration: 400.ms),
              const SizedBox(height: 8),
              // Recent orders with staggered animation
              ...List.generate(3, (i) {
                return AnimatedListItem(
                  index: i,
                  baseDelay: 600.ms,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(AppTheme.spaceMd),
                    decoration: BoxDecoration(
                      color: AppTheme.darkCard,
                      borderRadius:
                          BorderRadius.circular(AppTheme.radiusSm),
                      border: Border.all(color: AppTheme.darkBorder),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppTheme.accentEmerald.withOpacity(0.1),
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusXs),
                          ),
                          child: const Icon(
                            Icons.check_circle_outline,
                            color: AppTheme.accentEmerald,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '#ORD-${(1000 + i).toString()}',
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.textPrimary),
                              ),
                              Text(
                                '${3 - i} items • ${i + 1}h ago',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          Formatters.currency(450.0 * (i + 1)),
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                                color: AppTheme.accentEmerald,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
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

class _QuickAction extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  State<_QuickAction> createState() => _QuickActionState();
}

class _QuickActionState extends State<_QuickAction> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _isPressed = false),
      child: AnimatedScale(
        scale: _isPressed ? 0.92 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: AppTheme.darkSurface,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            border: Border.all(color: AppTheme.darkBorder),
          ),
          child: Column(
            children: [
              Icon(widget.icon, size: 28, color: AppTheme.primaryIndigo),
              const SizedBox(height: 8),
              Text(
                widget.label,
                style: Theme.of(context).textTheme.labelMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
