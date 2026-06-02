import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import 'models/app_user.dart';

class AuthRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<User?> signUp({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final response = await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        'email': email,
        'role': 'customer',
      },
    );
    final user = response.user;
    if (user != null) {
      await _syncUserProfile(
        id: user.id,
        fullName: fullName,
        email: email,
        role: 'customer',
      );
    }
    return user;
  }

  Future<User?> login({required String email, required String password}) async {
    final response = await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
    return response.user;
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await _client.auth.resetPasswordForEmail(email);
  }

  Future<AppUser?> fetchProfile(String userId) async {
    try {
      final response = await _client
          .from('users')
          .select()
          .eq('id', userId)
          .single()
          .execute();
      final data = response.data;
      if (data == null) return null;
      return AppUser.fromMap(Map<String, dynamic>.from(data as Map));
    } catch (_) {
      return null;
    }
  }

  AppUser profileFromAuthUser(User user) {
    return AppUser.fromAuthUser(user);
  }

  Future<AppUser?> refreshUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;
    return profileFromAuthUser(user);
  }

  Future<void> updateProfile({
    required String userId,
    required String fullName,
    String? avatarUrl,
  }) async {
    final currentUser = _client.auth.currentUser;
    final metadata = currentUser?.userMetadata ?? {};

    await _client.auth.updateUser(
      UserAttributes(
        data: {
          ...metadata,
          'full_name': fullName,
          'avatar_url': avatarUrl,
        },
      ),
    );

    try {
      await _client
          .from('users')
          .update({'full_name': fullName, 'avatar_url': avatarUrl})
          .eq('id', userId);
    } catch (_) {
      // Keep the app working even if the optional public users table fails.
    }
  }

  Future<void> _syncUserProfile({
    required String id,
    required String fullName,
    required String email,
    required String role,
  }) async {
    try {
      await _client.from('users').upsert({
        'id': id,
        'full_name': fullName,
        'email': email,
        'role': role,
      });
    } catch (_) {
      // Auth is the source of truth for login. The public users table may be
      // unavailable if its RLS policies or triggers are misconfigured.
    }
  }
}
