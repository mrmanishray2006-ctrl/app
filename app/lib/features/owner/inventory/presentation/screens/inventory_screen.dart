import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/widgets/animated_list_item.dart';
import 'package:smart_qr_billing/core/widgets/shimmer_widgets.dart';

/// Inventory management screen with stock level indicators,
/// shimmer loading, and staggered list animations.
class InventoryScreen extends ConsumerStatefulWidget {
  const InventoryScreen({super.key});

  @override
  ConsumerState<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends ConsumerState<InventoryScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventory'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary bar
          AnimatedEntrance(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: AppTheme.cardGradient,
                borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                border: Border.all(color: AppTheme.darkBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _SummaryItem(
                    label: 'Total Items',
                    value: '48',
                    color: AppTheme.primaryIndigo,
                  ),
                  Container(width: 1, height: 40, color: AppTheme.darkBorder),
                  _SummaryItem(
                    label: 'Low Stock',
                    value: '5',
                    color: AppTheme.accentAmber,
                  ),
                  Container(width: 1, height: 40, color: AppTheme.darkBorder),
                  _SummaryItem(
                    label: 'Out of Stock',
                    value: '2',
                    color: AppTheme.accentRose,
                  ),
                ],
              ),
            ),
          ),

          // Inventory list
          Expanded(
            child: _isLoading
                ? ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: 8,
                    itemBuilder: (_, __) => const ShimmerInventoryTile(),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: 15,
                    itemBuilder: (context, index) {
                      final stockQty = index < 2
                          ? 0
                          : index < 5
                              ? (index + 1) * 2
                              : 50 + index * 5;
                      final stockColor = stockQty == 0
                          ? AppTheme.accentRose
                          : stockQty <= 10
                              ? AppTheme.accentAmber
                              : AppTheme.accentEmerald;
                      final stockLabel = stockQty == 0
                          ? 'Out of Stock'
                          : stockQty <= 10
                              ? 'Low Stock'
                              : 'In Stock';

                      return AnimatedListItem(
                        index: index,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppTheme.darkCard,
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusSm),
                            border: Border.all(color: AppTheme.darkBorder),
                          ),
                          child: Row(
                            children: [
                              // Stock indicator
                              Container(
                                width: 4,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: stockColor,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Product ${index + 1}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: AppTheme.textPrimary,
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                stockColor.withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            stockLabel,
                                            style: TextStyle(
                                              color: stockColor,
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          Formatters.quantity(stockQty),
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodySmall,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              // Animated stock bar
                              SizedBox(
                                width: 80,
                                child: Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(4),
                                      child: TweenAnimationBuilder<double>(
                                        tween: Tween(
                                          begin: 0,
                                          end: stockQty / 100,
                                        ),
                                        duration: Duration(
                                            milliseconds: 600 + index * 50),
                                        curve: Curves.easeOutCubic,
                                        builder: (context, value, _) {
                                          return LinearProgressIndicator(
                                            value: value,
                                            backgroundColor: AppTheme
                                                .darkBorder
                                                .withOpacity(0.5),
                                            valueColor:
                                                AlwaysStoppedAnimation(
                                                    stockColor),
                                            minHeight: 6,
                                          );
                                        },
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$stockQty / 100',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall
                                          ?.copyWith(fontSize: 10),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ],
    );
  }
}
