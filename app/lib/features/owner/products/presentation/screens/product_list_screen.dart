import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/utils/formatters.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/widgets/animated_list_item.dart';
import 'package:smart_qr_billing/core/widgets/shimmer_widgets.dart';

/// Product list screen with search, filter, sort, shimmer loading,
/// and staggered list item animations.
class ProductListScreen extends ConsumerStatefulWidget {
  const ProductListScreen({super.key});

  @override
  ConsumerState<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends ConsumerState<ProductListScreen> {
  final _searchController = TextEditingController();
  String? _selectedCategory;
  String _sortBy = 'createdAt';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    // Simulate initial data load
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sort_rounded),
            onPressed: _showSortDialog,
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search products...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() {});
                              },
                            )
                          : null,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: _selectedCategory != null
                        ? AppTheme.primaryIndigo.withOpacity(0.2)
                        : AppTheme.darkSurface,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(
                      color: _selectedCategory != null
                          ? AppTheme.primaryIndigo
                          : AppTheme.darkBorder,
                    ),
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.filter_list, size: 22),
                    onPressed: _showFilterDialog,
                  ),
                ),
              ],
            ),
          )
              .animate()
              .fadeIn(duration: 300.ms)
              .moveY(begin: -8, end: 0, duration: 300.ms),

          // Products list
          Expanded(
            child: _isLoading
                ? const ShimmerList(itemCount: 8)
                : _buildProductList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.goNamed(RouteNames.productForm),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      )
          .animate()
          .scaleXY(begin: 0, end: 1, delay: 400.ms, duration: 300.ms, curve: Curves.easeOutBack),
    );
  }

  Widget _buildProductList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 10,
      itemBuilder: (context, index) {
        return AnimatedListItem(
          index: index,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: BorderRadius.circular(AppTheme.radiusMd),
              border: Border.all(color: AppTheme.darkBorder),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(12),
              leading: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppTheme.darkSurface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.primaryIndigo.withOpacity(0.2),
                      AppTheme.primaryViolet.withOpacity(0.1),
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: AppTheme.primaryIndigo,
                ),
              ),
              title: Text(
                'Product ${index + 1}',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'SKU: PRD-${1000 + index}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        Formatters.currency(250.0 * (index + 1)),
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: AppTheme.accentEmerald,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: (index % 3 == 0
                                  ? AppTheme.accentRose
                                  : AppTheme.accentEmerald)
                              .withOpacity(0.1),
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusXs),
                        ),
                        child: Text(
                          index % 3 == 0
                              ? 'Low Stock: ${index + 2}'
                              : 'Stock: ${50 + index * 10}',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: index % 3 == 0
                                    ? AppTheme.accentRose
                                    : AppTheme.accentEmerald,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              trailing: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, size: 20),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'qr',
                    child: Row(
                      children: [
                        Icon(Icons.qr_code_2, size: 18),
                        SizedBox(width: 8),
                        Text('View QR'),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline, size: 18,
                            color: AppTheme.accentRose),
                        SizedBox(width: 8),
                        Text('Delete',
                            style: TextStyle(color: AppTheme.accentRose)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'edit') {
                    context.goNamed(RouteNames.productForm,
                        queryParameters: {'id': 'product_$index'});
                  } else if (value == 'qr') {
                    context.goNamed(RouteNames.qrDetail,
                        pathParameters: {'id': 'product_$index'});
                  } else if (value == 'delete') {
                    _showDeleteConfirmation(index);
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  void _showDeleteConfirmation(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product'),
        content: Text('Are you sure you want to delete "Product ${index + 1}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              AppSnackbar.success(context, 'Product deleted successfully');
            },
            style: TextButton.styleFrom(foregroundColor: AppTheme.accentRose),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _showSortDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sort By',
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),
              ...[
                ('createdAt', 'Newest First', Icons.schedule),
                ('name', 'Name A-Z', Icons.sort_by_alpha),
                ('price', 'Price', Icons.attach_money),
                ('stockQty', 'Stock Level', Icons.inventory),
              ].map((item) {
                return ListTile(
                  leading: Icon(item.$3,
                      color: _sortBy == item.$1
                          ? AppTheme.primaryIndigo
                          : AppTheme.textMuted),
                  title: Text(item.$2),
                  trailing: _sortBy == item.$1
                      ? const Icon(Icons.check,
                          color: AppTheme.primaryIndigo)
                      : null,
                  onTap: () {
                    setState(() => _sortBy = item.$1);
                    Navigator.pop(context);
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Filter by Category',
                      style: Theme.of(context).textTheme.headlineSmall),
                  if (_selectedCategory != null)
                    TextButton(
                      onPressed: () {
                        setState(() => _selectedCategory = null);
                        Navigator.pop(context);
                      },
                      child: const Text('Clear'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  'Electronics',
                  'Groceries',
                  'Clothing',
                  'Home & Kitchen',
                  'Personal Care',
                  'Stationery',
                ].map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return FilterChip(
                    label: Text(cat),
                    selected: isSelected,
                    selectedColor: AppTheme.primaryIndigo.withOpacity(0.2),
                    checkmarkColor: AppTheme.primaryIndigo,
                    onSelected: (selected) {
                      setState(() {
                        _selectedCategory = selected ? cat : null;
                      });
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
