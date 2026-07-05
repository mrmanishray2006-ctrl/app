import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/utils/validators.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';
import 'package:smart_qr_billing/core/widgets/app_text_field.dart';

/// Add/Edit product form screen with entry animations and keyboard dismiss.
class ProductFormScreen extends ConsumerStatefulWidget {
  final String? productId;
  const ProductFormScreen({super.key, this.productId});

  @override
  ConsumerState<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends ConsumerState<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _skuController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _stockController = TextEditingController();
  final _taxController = TextEditingController();
  final _discountController = TextEditingController();
  bool _isLoading = false;
  bool get _isEditing => widget.productId != null;

  @override
  void dispose() {
    _nameController.dispose();
    _skuController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _stockController.dispose();
    _taxController.dispose();
    _discountController.dispose();
    super.dispose();
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // TODO: Connect to ProductRepository for actual save
      await Future.delayed(const Duration(seconds: 1));

      if (mounted) {
        AppSnackbar.success(
          context,
          _isEditing ? 'Product updated successfully!' : 'Product added successfully!',
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(context, 'Failed to save product. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEditing ? 'Edit Product' : 'Add Product'),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: () => context.pop(),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(AppTheme.spaceMd),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Image picker
                Center(
                  child: GestureDetector(
                    onTap: () {
                      AppSnackbar.info(context, 'Image picker coming soon');
                    },
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurface,
                        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
                        border: Border.all(
                          color: AppTheme.darkBorder,
                          style: BorderStyle.solid,
                        ),
                      ),
                      child: const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo_outlined,
                              size: 32, color: AppTheme.textMuted),
                          SizedBox(height: 8),
                          Text('Add Image',
                              style: TextStyle(
                                  color: AppTheme.textMuted, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                )
                    .animate()
                    .scaleXY(begin: 0.8, end: 1, duration: 400.ms, curve: Curves.easeOutBack)
                    .fadeIn(duration: 300.ms),
                const SizedBox(height: 24),

                // Product name
                AppTextField(
                  label: 'Product Name',
                  hint: 'Enter product name',
                  controller: _nameController,
                  validator: (v) => Validators.required(v, 'Product name'),
                  prefixIcon: Icons.shopping_bag_outlined,
                )
                    .animate()
                    .fadeIn(delay: 100.ms, duration: 350.ms)
                    .moveX(begin: -16, end: 0, duration: 350.ms),
                const SizedBox(height: 16),

                // SKU
                AppTextField(
                  label: 'SKU',
                  hint: 'e.g., PRD-001',
                  controller: _skuController,
                  validator: Validators.sku,
                  prefixIcon: Icons.qr_code,
                )
                    .animate()
                    .fadeIn(delay: 150.ms, duration: 350.ms)
                    .moveX(begin: -16, end: 0, duration: 350.ms),
                const SizedBox(height: 16),

                // Category
                AppTextField(
                  label: 'Category (optional)',
                  hint: 'e.g., Electronics',
                  controller: _categoryController,
                  prefixIcon: Icons.category_outlined,
                )
                    .animate()
                    .fadeIn(delay: 200.ms, duration: 350.ms)
                    .moveX(begin: -16, end: 0, duration: 350.ms),
                const SizedBox(height: 16),

                // Price and stock in a row
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Price (₹)',
                        hint: '0.00',
                        controller: _priceController,
                        validator: Validators.price,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.currency_rupee,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Stock Qty',
                        hint: '0',
                        controller: _stockController,
                        validator: Validators.quantity,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.inventory,
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(delay: 250.ms, duration: 350.ms)
                    .moveX(begin: -16, end: 0, duration: 350.ms),
                const SizedBox(height: 16),

                // Tax and discount
                Row(
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'GST %',
                        hint: '18',
                        controller: _taxController,
                        validator: Validators.percentage,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.receipt_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        label: 'Discount %',
                        hint: '0',
                        controller: _discountController,
                        validator: Validators.percentage,
                        keyboardType: TextInputType.number,
                        prefixIcon: Icons.discount_outlined,
                      ),
                    ),
                  ],
                )
                    .animate()
                    .fadeIn(delay: 300.ms, duration: 350.ms)
                    .moveX(begin: -16, end: 0, duration: 350.ms),
                const SizedBox(height: 16),

                // Description
                AppTextField(
                  label: 'Description (optional)',
                  hint: 'Enter product description',
                  controller: _descriptionController,
                  maxLines: 3,
                  prefixIcon: Icons.description_outlined,
                )
                    .animate()
                    .fadeIn(delay: 350.ms, duration: 350.ms)
                    .moveX(begin: -16, end: 0, duration: 350.ms),
                const SizedBox(height: 32),

                // Save button
                AppButton(
                  label: _isEditing ? 'Update Product' : 'Add Product',
                  onPressed: _handleSave,
                  isLoading: _isLoading,
                  icon: _isEditing ? Icons.save_outlined : Icons.add,
                )
                    .animate()
                    .fadeIn(delay: 400.ms, duration: 400.ms)
                    .moveY(begin: 16, end: 0, duration: 400.ms),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
