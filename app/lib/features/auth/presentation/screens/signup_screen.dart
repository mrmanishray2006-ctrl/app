import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:smart_qr_billing/core/config/theme.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/providers/auth_provider.dart';
import 'package:smart_qr_billing/core/utils/snackbar_helper.dart';
import 'package:smart_qr_billing/core/utils/validators.dart';
import 'package:smart_qr_billing/core/widgets/app_button.dart';
import 'package:smart_qr_billing/core/widgets/app_text_field.dart';
import 'package:smart_qr_billing/features/auth/data/auth_repository.dart';

/// Signup screen with name, email, password, and role selection.
class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _phoneController = TextEditingController();
  UserRole _selectedRole = UserRole.customer;
  bool _isLoading = false;
  double _passwordStrength = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _updatePasswordStrength(String password) {
    double strength = 0;
    if (password.length >= 8) strength += 0.25;
    if (password.length >= 12) strength += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(password)) strength += 0.2;
    if (RegExp(r'[0-9]').hasMatch(password)) strength += 0.2;
    if (RegExp(r'[!@#$%^&*(),.?":{}|<>]').hasMatch(password)) strength += 0.2;
    setState(() => _passwordStrength = strength.clamp(0.0, 1.0));
  }

  Color get _strengthColor {
    if (_passwordStrength < 0.3) return AppTheme.accentRose;
    if (_passwordStrength < 0.6) return AppTheme.accentAmber;
    return AppTheme.accentEmerald;
  }

  String get _strengthLabel {
    if (_passwordStrength == 0) return '';
    if (_passwordStrength < 0.3) return 'Weak';
    if (_passwordStrength < 0.6) return 'Fair';
    if (_passwordStrength < 0.8) return 'Good';
    return 'Strong';
  }

  Future<void> _handleSignup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authRepo = ref.read(authRepositoryProvider);
      final user = await authRepo.signUp(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        role: _selectedRole,
        phone: _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
      );

      ref.read(currentUserProvider.notifier).setUser(user);

      if (!mounted) return;

      AppSnackbar.success(context, 'Account created successfully!');

      if (user.role == UserRole.owner) {
        context.goNamed(RouteNames.ownerDashboard);
      } else {
        context.goNamed(RouteNames.customerHome);
      }
    } catch (e) {
      if (mounted) {
        AppSnackbar.error(
            context, 'Registration failed. Email may already be in use.');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppTheme.spaceLg),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 20),
                  // Back button
                  GestureDetector(
                    onTap: () => context.goNamed(RouteNames.login),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.darkSurface,
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusSm),
                        border: Border.all(color: AppTheme.darkBorder),
                      ),
                      child: const Icon(Icons.arrow_back, size: 20),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 300.ms)
                      .moveX(begin: -16, end: 0, duration: 300.ms),
                  const SizedBox(height: 24),

                  // Header
                  Text(
                    'Create Account',
                    style: Theme.of(context).textTheme.displaySmall,
                  )
                      .animate()
                      .fadeIn(delay: 100.ms, duration: 400.ms)
                      .moveY(begin: 12, end: 0, duration: 400.ms),
                  const SizedBox(height: 8),
                  Text(
                    'Join Smart QR Billing today',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textMuted,
                        ),
                  )
                      .animate()
                      .fadeIn(delay: 200.ms, duration: 400.ms),
                  const SizedBox(height: 32),

                  // Role selector
                  Text(
                    'I am a',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: AppTheme.textSecondary,
                          fontSize: 13,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _RoleChip(
                          label: 'Store Owner',
                          icon: Icons.store_outlined,
                          isSelected: _selectedRole == UserRole.owner,
                          onTap: () =>
                              setState(() => _selectedRole = UserRole.owner),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _RoleChip(
                          label: 'Customer',
                          icon: Icons.person_outlined,
                          isSelected: _selectedRole == UserRole.customer,
                          onTap: () =>
                              setState(() => _selectedRole = UserRole.customer),
                        ),
                      ),
                    ],
                  )
                      .animate()
                      .fadeIn(delay: 300.ms, duration: 400.ms)
                      .moveY(begin: 12, end: 0, duration: 400.ms),
                  const SizedBox(height: 24),

                  // Name
                  AppTextField(
                    label: 'Full Name',
                    hint: 'Enter your name',
                    controller: _nameController,
                    validator: (v) => Validators.required(v, 'Name'),
                    prefixIcon: Icons.person_outlined,
                    textInputAction: TextInputAction.next,
                  )
                      .animate()
                      .fadeIn(delay: 400.ms, duration: 350.ms)
                      .moveX(begin: -16, end: 0, duration: 350.ms),
                  const SizedBox(height: 20),

                  // Email
                  AppTextField(
                    label: 'Email',
                    hint: 'you@example.com',
                    controller: _emailController,
                    validator: Validators.email,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Icons.email_outlined,
                    textInputAction: TextInputAction.next,
                  )
                      .animate()
                      .fadeIn(delay: 450.ms, duration: 350.ms)
                      .moveX(begin: -16, end: 0, duration: 350.ms),
                  const SizedBox(height: 20),

                  // Phone (optional)
                  AppTextField(
                    label: 'Phone (optional)',
                    hint: '9876543210',
                    controller: _phoneController,
                    validator: Validators.phone,
                    keyboardType: TextInputType.phone,
                    prefixIcon: Icons.phone_outlined,
                    textInputAction: TextInputAction.next,
                  )
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 350.ms)
                      .moveX(begin: -16, end: 0, duration: 350.ms),
                  const SizedBox(height: 20),

                  // Password with strength indicator
                  AppTextField(
                    label: 'Password',
                    hint: 'Minimum 8 characters',
                    controller: _passwordController,
                    validator: Validators.password,
                    obscureText: true,
                    prefixIcon: Icons.lock_outlined,
                    textInputAction: TextInputAction.next,
                    onChanged: _updatePasswordStrength,
                  )
                      .animate()
                      .fadeIn(delay: 550.ms, duration: 350.ms)
                      .moveX(begin: -16, end: 0, duration: 350.ms),

                  // Password strength indicator
                  if (_passwordStrength > 0) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: TweenAnimationBuilder<double>(
                              tween: Tween(begin: 0, end: _passwordStrength),
                              duration: const Duration(milliseconds: 300),
                              builder: (context, value, _) {
                                return LinearProgressIndicator(
                                  value: value,
                                  backgroundColor:
                                      AppTheme.darkBorder.withOpacity(0.5),
                                  valueColor: AlwaysStoppedAnimation(
                                      _strengthColor),
                                  minHeight: 4,
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _strengthLabel,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: _strengthColor,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ],
                    )
                        .animate()
                        .fadeIn(duration: 200.ms),
                  ],
                  const SizedBox(height: 20),

                  // Confirm Password
                  AppTextField(
                    label: 'Confirm Password',
                    hint: 'Re-enter your password',
                    controller: _confirmPasswordController,
                    validator: (v) => Validators.confirmPassword(
                      v,
                      _passwordController.text,
                    ),
                    obscureText: true,
                    prefixIcon: Icons.lock_outlined,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _handleSignup(),
                  )
                      .animate()
                      .fadeIn(delay: 600.ms, duration: 350.ms)
                      .moveX(begin: -16, end: 0, duration: 350.ms),
                  const SizedBox(height: 32),

                  // Signup button
                  AppButton(
                    label: 'Create Account',
                    onPressed: _handleSignup,
                    isLoading: _isLoading,
                    icon: Icons.person_add_outlined,
                  )
                      .animate()
                      .fadeIn(delay: 700.ms, duration: 400.ms)
                      .moveY(begin: 16, end: 0, duration: 400.ms),
                  const SizedBox(height: 20),

                  // Login link
                  Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Already have an account? ',
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.textMuted,
                                  ),
                        ),
                        GestureDetector(
                          onTap: () => context.goNamed(RouteNames.login),
                          child: Text(
                            'Sign In',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppTheme.primaryIndigo,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 400.ms),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Role selection chip widget.
class _RoleChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleChip({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: isSelected ? AppTheme.primaryGradient : null,
          color: isSelected ? null : AppTheme.darkSurface,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          border: Border.all(
            color: isSelected ? Colors.transparent : AppTheme.darkBorder,
          ),
          boxShadow: isSelected ? AppTheme.glowShadow : null,
        ),
        child: Column(
          children: [
            Icon(
              icon,
              size: 28,
              color: isSelected ? Colors.white : AppTheme.textMuted,
            ),
            const SizedBox(height: 8),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: isSelected ? Colors.white : AppTheme.textSecondary,
                    fontWeight:
                        isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
