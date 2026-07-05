import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/providers/auth_provider.dart';
import 'package:smart_qr_billing/core/utils/validators.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';
import 'package:smart_qr_billing/core/widgets/app_text_field.dart';
import 'package:smart_qr_billing/features/auth/data/auth_repository.dart';

/// Store settings screen for owner profile and payment configuration.
class StoreSettingsScreen extends ConsumerStatefulWidget {
  const StoreSettingsScreen({super.key});

  @override
  ConsumerState<StoreSettingsScreen> createState() => _StoreSettingsScreenState();
}

class _StoreSettingsScreenState extends ConsumerState<StoreSettingsScreen> {
  final _storeNameController = TextEditingController(text: 'My Store');
  final _addressController = TextEditingController();
  final _upiIdController = TextEditingController();

  @override
  void dispose() {
    _storeNameController.dispose();
    _addressController.dispose();
    _upiIdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider).valueOrNull;

    return Scaffold(
      appBar: AppBar(title: const Text('Store Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile section
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 44,
                    backgroundColor: AppTheme.primaryIndigo.withOpacity(0.2),
                    child: Text(
                      (user?.name ?? 'O')[0].toUpperCase(),
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(color: AppTheme.primaryIndigo),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?.name ?? 'Owner', style: Theme.of(context).textTheme.headlineSmall),
                  Text(user?.email ?? '', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Store settings
            Text('Store Details', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            AppTextField(label: 'Store Name', controller: _storeNameController, prefixIcon: Icons.store_outlined),
            const SizedBox(height: 16),
            AppTextField(label: 'Address', controller: _addressController, prefixIcon: Icons.location_on_outlined, maxLines: 2),
            const SizedBox(height: 24),

            // Payment settings
            Text('Payment Settings', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            AppTextField(label: 'UPI ID', hint: 'store@upi', controller: _upiIdController, prefixIcon: Icons.account_balance_outlined, validator: Validators.upiId),
            const SizedBox(height: 8),
            Text('Customer payments will be sent to this UPI ID', style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppTheme.textMuted)),
            const SizedBox(height: 32),

            AppButton(label: 'Save Settings', icon: Icons.save_outlined, onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved!'), backgroundColor: AppTheme.accentEmerald));
            }),
            const SizedBox(height: 16),

            // Quick links
            Text('Quick Links', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            _SettingsTile(icon: Icons.workspace_premium_outlined, label: 'Subscription', onTap: () => context.goNamed(RouteNames.subscription)),
            _SettingsTile(icon: Icons.inventory_outlined, label: 'Inventory', onTap: () => context.goNamed(RouteNames.inventory)),
            _SettingsTile(icon: Icons.help_outline, label: 'Help & Support', onTap: () {}),
            _SettingsTile(icon: Icons.info_outline, label: 'About App', onTap: () {}),
            const SizedBox(height: 16),

            // Logout
            AppButton(
              label: 'Logout',
              icon: Icons.logout_rounded,
              isOutlined: true,
              backgroundColor: AppTheme.accentRose,
              foregroundColor: AppTheme.accentRose,
              onPressed: () async {
                final authRepo = ref.read(authRepositoryProvider);
                await authRepo.logout();
                ref.read(currentUserProvider.notifier).setUser(null);
                if (context.mounted) context.goNamed(RouteNames.login);
              },
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SettingsTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppTheme.darkCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        border: Border.all(color: AppTheme.darkBorder),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.textSecondary, size: 22),
        title: Text(label),
        trailing: const Icon(Icons.chevron_right, size: 20, color: AppTheme.textMuted),
        onTap: onTap,
      ),
    );
  }
}
