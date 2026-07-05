import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/widgets/animated_list_item.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';

/// Cart screen with item list, animated quantity controls, and bill summary.
class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  // Placeholder cart items
  final List<_CartItem> _items = [
    _CartItem(name: 'Wireless Earbuds', sku: 'PRD-1001', price: 1299, qty: 1, tax: 18),
    _CartItem(name: 'Phone Case', sku: 'PRD-1002', price: 499, qty: 2, tax: 18),
    _CartItem(name: 'USB Cable', sku: 'PRD-1003', price: 199, qty: 1, tax: 18),
  ];

  double get subtotal => _items.fold(0, (sum, item) => sum + (item.price * item.qty));
  double get taxAmount => _items.fold(0, (sum, item) => sum + (item.price * item.qty * item.tax / 100));
  double get discount => subtotal * 0.05;
  double get total => subtotal + taxAmount - discount;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Cart'),
        actions: [
          if (_items.isNotEmpty)
            TextButton(
              onPressed: () {
                setState(() => _items.clear());
                AppSnackbar.info(context, 'Cart cleared');
              },
              child: const Text('Clear All', style: TextStyle(color: AppTheme.accentRose)),
            ),
        ],
      ),
      body: _items.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 64, color: AppTheme.textMuted.withOpacity(0.5))
                      .animate()
                      .scaleXY(begin: 0.5, end: 1, duration: 400.ms, curve: Curves.easeOutBack)
                      .fadeIn(duration: 400.ms),
                  const SizedBox(height: 16),
                  Text('Your cart is empty', style: Theme.of(context).textTheme.headlineSmall)
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 400.ms),
                  const SizedBox(height: 8),
                  Text('Scan a product QR to add items', style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textMuted))
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 400.ms),
                  const SizedBox(height: 24),
                  AppButton(
                    label: 'Scan Product',
                    icon: Icons.qr_code_scanner,
                    width: 200,
                    onPressed: () => context.goNamed(RouteNames.scanner),
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 400.ms)
                      .moveY(begin: 12, end: 0, duration: 400.ms),
                ],
              ),
            )
          : Column(
              children: [
                // Cart items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      final item = _items[index];
                      return AnimatedListItem(
                        index: index,
                        child: Dismissible(
                          key: Key(item.sku),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.only(right: 20),
                            alignment: Alignment.centerRight,
                            decoration: BoxDecoration(
                              color: AppTheme.accentRose.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                            ),
                            child: const Icon(Icons.delete_outline, color: AppTheme.accentRose),
                          ),
                          onDismissed: (_) {
                            setState(() => _items.removeAt(index));
                            AppSnackbar.info(context, '${item.name} removed from cart');
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppTheme.darkCard,
                              borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                              border: Border.all(color: AppTheme.darkBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 48, height: 48,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryIndigo.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.shopping_bag_outlined, color: AppTheme.primaryIndigo, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.name, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600, color: AppTheme.textPrimary)),
                                      const SizedBox(height: 2),
                                      Text(Formatters.currency(item.price), style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.accentEmerald)),
                                    ],
                                  ),
                                ),
                                // Quantity controls with AnimatedSwitcher
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.darkSurface,
                                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                                    border: Border.all(color: AppTheme.darkBorder),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () {
                                          if (item.qty > 1) setState(() => item.qty--);
                                        },
                                        child: const Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Icon(Icons.remove, size: 18, color: AppTheme.textSecondary),
                                        ),
                                      ),
                                      AnimatedSwitcher(
                                        duration: const Duration(milliseconds: 200),
                                        transitionBuilder: (child, animation) {
                                          return ScaleTransition(scale: animation, child: child);
                                        },
                                        child: Padding(
                                          key: ValueKey(item.qty),
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          child: Text(
                                            '${item.qty}',
                                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                              fontWeight: FontWeight.w600,
                                              color: AppTheme.textPrimary,
                                            ),
                                          ),
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => setState(() => item.qty++),
                                        child: const Padding(
                                          padding: EdgeInsets.all(8),
                                          child: Icon(Icons.add, size: 18, color: AppTheme.primaryIndigo),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Animated bill summary
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppTheme.darkSurface,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                    border: const Border(top: BorderSide(color: AppTheme.darkBorder)),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 20, offset: const Offset(0, -8))],
                  ),
                  child: Column(
                    children: [
                      _BillRow(label: 'Subtotal', value: Formatters.currency(subtotal)),
                      const SizedBox(height: 8),
                      _BillRow(label: 'GST (18%)', value: '+ ${Formatters.currency(taxAmount)}'),
                      const SizedBox(height: 8),
                      _BillRow(label: 'Discount (5%)', value: '- ${Formatters.currency(discount)}', valueColor: AppTheme.accentEmerald),
                      const Divider(height: 24, color: AppTheme.darkBorder),
                      _BillRow(label: 'Total', value: Formatters.currency(total), isBold: true),
                      const SizedBox(height: 16),
                      AppButton(
                        label: 'Proceed to Checkout',
                        icon: Icons.payment_rounded,
                        onPressed: () => context.goNamed(RouteNames.checkout),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 400.ms)
                    .moveY(begin: 20, end: 0, duration: 400.ms, curve: Curves.easeOut),
              ],
            ),
    );
  }
}

class _BillRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isBold;
  final Color? valueColor;
  const _BillRow({required this.label, required this.value, this.isBold = false, this.valueColor});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: isBold
            ? Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)
            : Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary)),
        Text(value, style: isBold
            ? Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)
            : Theme.of(context).textTheme.bodyMedium?.copyWith(color: valueColor ?? AppTheme.textPrimary, fontWeight: FontWeight.w500)),
      ],
    );
  }
}

class _CartItem {
  final String name;
  final String sku;
  final double price;
  int qty;
  final double tax;
  _CartItem({required this.name, required this.sku, required this.price, required this.qty, this.tax = 0});
}
