import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import 'models/cart_item.dart';

class CartRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<CartItem>> fetchCartItems(String userId) async {
    try {
      final response = await _client
          .from('cart_items')
          .select('*, product:products(*)')
          .eq('user_id', userId)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) => CartItem.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<void> addToCart(String userId, String productId, int quantity) async {
    Map<String, dynamic>? existingItem;
    try {
      final existing = await _client
          .from('cart_items')
          .select()
          .eq('user_id', userId)
          .eq('product_id', productId)
          .single()
          .execute();
      if (existing.data != null) {
        existingItem = Map<String, dynamic>.from(existing.data as Map);
      }
    } on PostgrestException {
      existingItem = null;
    }

    if (existingItem != null) {
      final currentQuantity = (existingItem['quantity'] as num?)?.toInt() ?? 0;
      await _client
          .from('cart_items')
          .update({'quantity': currentQuantity + quantity})
          .eq('id', existingItem['id']);
    } else {
      await _client.from('cart_items').insert({
        'user_id': userId,
        'product_id': productId,
        'quantity': quantity,
      });
    }
  }

  Future<void> updateQuantity(String cartItemId, int quantity) async {
    if (quantity <= 0) {
      await removeItem(cartItemId);
      return;
    }
    await _client
        .from('cart_items')
        .update({'quantity': quantity})
        .eq('id', cartItemId);
  }

  Future<void> removeItem(String cartItemId) async {
    await _client.from('cart_items').delete().eq('id', cartItemId);
  }

  Future<void> clearCart(String userId) async {
    await _client.from('cart_items').delete().eq('user_id', userId);
  }
}
