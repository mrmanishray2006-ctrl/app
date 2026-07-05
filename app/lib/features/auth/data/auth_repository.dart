import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_qr_billing/core/config/app_config.dart';
import 'package:smart_qr_billing/core/constants/app_constants.dart';
import 'package:smart_qr_billing/core/providers/appwrite_provider.dart';
import 'package:smart_qr_billing/features/auth/domain/user_model.dart';

/// Provider for auth repository.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    account: ref.watch(appwriteAccountProvider),
    databases: ref.watch(appwriteDatabasesProvider),
  );
});

/// Repository handling all authentication and user profile operations.
class AuthRepository {
  final Account _account;
  final Databases _databases;

  AuthRepository({
    required Account account,
    required Databases databases,
  })  : _account = account,
        _databases = databases;

  /// Sign up a new user with email, password, name, and role.
  Future<AppUser> signUp({
    required String name,
    required String email,
    required String password,
    required UserRole role,
    String? phone,
  }) async {
    // Create Appwrite auth account
    final authUser = await _account.create(
      userId: ID.unique(),
      email: email,
      password: password,
      name: name,
    );

    // Log in immediately after signup
    await _account.createEmailPasswordSession(
      email: email,
      password: password,
    );

    // Create user profile document in database
    final now = DateTime.now().toIso8601String();
    final userDoc = await _databases.createDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.usersCollectionId,
      documentId: authUser.$id,
      data: {
        'name': name,
        'email': email,
        'role': role.name,
        'phone': phone,
        'avatarUrl': null,
        'createdAt': now,
      },
      permissions: [
        Permission.read(Role.user(authUser.$id)),
        Permission.update(Role.user(authUser.$id)),
      ],
    );

    return AppUser.fromMap(userDoc.data);
  }

  /// Log in with email and password.
  Future<AppUser> login({
    required String email,
    required String password,
  }) async {
    await _account.createEmailPasswordSession(
      email: email,
      password: password,
    );

    return await getCurrentUser();
  }

  /// Get the currently logged-in user profile.
  Future<AppUser> getCurrentUser() async {
    final authUser = await _account.get();

    final userDoc = await _databases.getDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.usersCollectionId,
      documentId: authUser.$id,
    );

    return AppUser.fromMap(userDoc.data);
  }

  /// Log out and clear session.
  Future<void> logout() async {
    await _account.deleteSession(sessionId: 'current');
  }

  /// Update user profile.
  Future<AppUser> updateProfile({
    required String userId,
    String? name,
    String? phone,
    String? avatarUrl,
  }) async {
    final data = <String, dynamic>{};
    if (name != null) data['name'] = name;
    if (phone != null) data['phone'] = phone;
    if (avatarUrl != null) data['avatarUrl'] = avatarUrl;

    final userDoc = await _databases.updateDocument(
      databaseId: AppConfig.appwriteDatabaseId,
      collectionId: AppConfig.usersCollectionId,
      documentId: userId,
      data: data,
    );

    return AppUser.fromMap(userDoc.data);
  }

  /// Check if there's an active session.
  Future<bool> hasActiveSession() async {
    try {
      await _account.get();
      return true;
    } catch (e) {
      return false;
    }
  }
}
