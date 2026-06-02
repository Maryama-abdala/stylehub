import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import 'models/wishlist_item.dart';

class WishlistRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<WishlistItem>> fetchWishlist(String userId) async {
    try {
      final response = await _client
          .from('wishlist')
          .select('*, product:products(*)')
          .eq('user_id', userId)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) =>
                WishlistItem.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<void> toggleWishlist(String userId, String productId) async {
    try {
      final existingResponse = await _client
          .from('wishlist')
          .select('id')
          .eq('user_id', userId)
          .eq('product_id', productId)
          .limit(1)
          .execute();
      final data = existingResponse.data;
      if (data is List && data.isNotEmpty) {
        final existingItem = Map<String, dynamic>.from(data.first as Map);
        await _client.from('wishlist').delete().eq('id', existingItem['id']);
        return;
      }
      await _client.from('wishlist').insert({
        'user_id': userId,
        'product_id': productId,
      });
    } on PostgrestException catch (e) {
      throw Exception(e.message);
    }
  }
}
