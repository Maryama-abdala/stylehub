import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'auth_repository.dart';
import 'models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  final AuthRepository _repository = AuthRepository();
  AppUser? user;
  bool isLoading = false;
  String? error;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser != null) {
      user = await _loadProfile(currentUser);
    }
    isLoading = false;
    notifyListeners();
  }

  Future<void> refreshProfile() async {
    final currentUser = Supabase.instance.client.auth.currentUser;
    if (currentUser == null) return;
    user = await _loadProfile(currentUser);
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();
      final authUser = await _repository.login(
        email: email,
        password: password,
      );
      if (authUser == null) {
        error = 'Unable to log in with provided credentials';
        return false;
      }
      user = await _loadProfile(authUser);
      return user != null;
    } catch (e) {
      error = _friendlyAuthError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> signUp(String fullName, String email, String password) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();
      final authUser = await _repository.signUp(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (authUser == null) {
        error = 'Unable to create account';
        return false;
      }
      user = await _loadProfile(authUser);
      return user != null;
    } catch (e) {
      error = _friendlyAuthError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> forgotPassword(String email) async {
    try {
      isLoading = true;
      error = null;
      notifyListeners();
      await _repository.resetPassword(email);
      return true;
    } catch (e) {
      error = _friendlyAuthError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    user = null;
    notifyListeners();
  }

  Future<bool> updateProfile(String fullName, String? avatarUrl) async {
    if (user == null) return false;
    try {
      isLoading = true;
      error = null;
      notifyListeners();
      await _repository.updateProfile(
        userId: user!.id,
        fullName: fullName,
        avatarUrl: avatarUrl,
      );
      final currentUser = Supabase.instance.client.auth.currentUser;
      if (currentUser != null) {
        user = await _loadProfile(currentUser);
      }
      return user != null;
    } catch (e) {
      error = _friendlyAuthError(e);
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  String _friendlyAuthError(Object error) {
    final message = error.toString().toLowerCase();
    if (message.contains('429') || message.contains('too many requests')) {
      return 'Too many signup attempts. Please wait a minute, then try again.';
    }
    if (message.contains('400') ||
        message.contains('already') ||
        message.contains('registered')) {
      return 'This email may already have an account. Try logging in instead.';
    }
    if (message.contains('password')) {
      return 'Please use a stronger password.';
    }
    if (message.contains('invalid login') ||
        message.contains('invalid credentials')) {
      return 'Email or password is incorrect.';
    }
    return error.toString();
  }

  Future<AppUser> _loadProfile(User authUser) async {
    return await _repository.fetchProfile(authUser.id) ??
        _repository.profileFromAuthUser(authUser);
  }
}