import 'package:supabase_flutter/supabase_flutter.dart';

class AppUser {
  final String id;
  final String fullName;
  final String email;
  final String? avatarUrl;
  final String role;
  final DateTime createdAt;

  bool get isAdmin => role.trim().toLowerCase() == 'admin';

  AppUser({
    required this.id,
    required this.fullName,
    required this.email,
    this.avatarUrl,
    required this.role,
    required this.createdAt,
  });

  factory AppUser.fromMap(Map<String, dynamic> map) {
    return AppUser(
      id: map['id'] as String,
      fullName: map['full_name'] as String? ?? '',
      email: map['email'] as String? ?? '',
      avatarUrl: map['avatar_url'] as String?,
      role: map['role'] as String? ?? 'customer',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  factory AppUser.fromAuthUser(User user) {
    final metadata = user.userMetadata ?? {};
    final appMetadata = user.appMetadata;
    return AppUser(
      id: user.id,
      fullName: metadata['full_name'] as String? ?? '',
      email: user.email ?? (metadata['email'] as String? ?? ''),
      avatarUrl: metadata['avatar_url'] as String?,
      role:
          appMetadata['role'] as String? ??
          metadata['role'] as String? ??
          'customer',
      createdAt: DateTime.tryParse(user.createdAt) ?? DateTime.now(),
    );
  }
}
