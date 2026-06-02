import 'package:flutter/material.dart';
import 'cart_repository.dart';
import 'models/cart_item.dart';

class CartProvider extends ChangeNotifier {
  final CartRepository _repository = CartRepository();
  List<CartItem> items = [];
  bool isLoading = false;
  String? error;

  Future<void> loadCart(String userId) async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      items = await _repository.fetchCartItems(userId);
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addToCart(String userId, String productId, int quantity) async {
    try {
      error = null;
      await _repository.addToCart(userId, productId, quantity);
      await loadCart(userId);
    } catch (e) {
      error = 'Could not add item to cart. Check cart_items table policies.';
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateQuantity(
    String userId,
    String itemId,
    int quantity,
  ) async {
    try {
      await _repository.updateQuantity(itemId, quantity);
      await loadCart(userId);
    } catch (e) {
      error = 'Could not update cart.';
      notifyListeners();
    }
  }

  Future<void> removeItem(String userId, String itemId) async {
    try {
      await _repository.removeItem(itemId);
      await loadCart(userId);
    } catch (e) {
      error = 'Could not remove item from cart.';
      notifyListeners();
    }
  }
}
