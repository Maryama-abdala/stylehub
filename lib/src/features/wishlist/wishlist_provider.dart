import 'package:flutter/material.dart';
import 'models/wishlist_item.dart';
import 'wishlist_repository.dart';

class WishlistProvider extends ChangeNotifier {
  final WishlistRepository _repository = WishlistRepository();
  List<WishlistItem> items = [];
  bool isLoading = false;
  String? error;
  String? _loadedUserId;

  bool isWishlisted(String productId) {
    return items.any((item) => item.product.id == productId);
  }

  bool get hasLoaded => _loadedUserId != null;

  Future<void> loadWishlistIfNeeded(String userId) async {
    if (_loadedUserId == userId || isLoading) return;
    await loadWishlist(userId);
  }

  Future<void> loadWishlist(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.fetchWishlist(userId);
      _loadedUserId = userId;
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleWishlist(String userId, String productId) async {
    try {
      error = null;
      await _repository.toggleWishlist(userId, productId);
      await loadWishlist(userId);
    } catch (e) {
      error = 'Could not update wishlist. Check wishlist table policies.';
      notifyListeners();
      rethrow;
    }
  }
}
