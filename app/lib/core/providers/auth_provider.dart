import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/features/auth/data/auth_repository.dart';
import 'package:smart_qr_billing/features/auth/domain/user_model.dart';

/// Provides the current authenticated user state.
/// Returns null if not logged in.
final currentUserProvider = StateNotifierProvider<CurrentUserNotifier, AsyncValue<AppUser?>>((ref) {
  return CurrentUserNotifier(ref);
});

/// Notifier for managing current user state across the app.
class CurrentUserNotifier extends StateNotifier<AsyncValue<AppUser?>> {
  final Ref _ref;

  CurrentUserNotifier(this._ref) : super(const AsyncValue.loading()) {
    _init();
  }

  Future<void> _init() async {
    try {
      final authRepo = _ref.read(authRepositoryProvider);
      final user = await authRepo.getCurrentUser();
      state = AsyncValue.data(user);
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }

  void setUser(AppUser? user) {
    state = AsyncValue.data(user);
  }

  UserRole? get currentRole => state.valueOrNull?.role;

  bool get isOwner => currentRole == UserRole.owner;
  bool get isCustomer => currentRole == UserRole.customer;
  bool get isLoggedIn => state.valueOrNull != null;
}

/// Convenience provider for just the role.
final currentUserRoleProvider = Provider<UserRole?>((ref) {
  return ref.watch(currentUserProvider).valueOrNull?.role;
});

/// Convenience provider for checking if user is logged in.
final isLoggedInProvider = Provider<bool>((ref) {
  return ref.watch(currentUserProvider).valueOrNull != null;
});
