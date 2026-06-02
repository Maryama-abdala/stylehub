import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import '../catalog/models/product.dart';

class AdminRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<Map<String, int>> fetchStats() async {
    return {
      'users': await _countRows('users'),
      'products': await _countRows('products'),
      'categories': await _countRows('categories'),
      'orders': await _countRows('orders'),
    };
  }

  Future<int> _countRows(String table) async {
    try {
      final response = await _client
          .from(table)
          .select('id', const FetchOptions(count: CountOption.exact))
          .execute();
      return response.count ?? 0;
    } catch (_) {
      return 0;
    }
  }

  Future<List<Map<String, dynamic>>> fetchRecentOrders() async {
    try {
      final response = await _client
          .from('orders')
          .select()
          .order('created_at', ascending: false)
          .limit(5)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return List<Map<String, dynamic>>.from(data as List);
    } catch (_) {
      return [];
    }
  }

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await _client
          .from('products')
          .select()
          .order('created_at', ascending: false)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) => Product.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchUsers() async {
    try {
      final response = await _client
          .from('users')
          .select()
          .order('created_at', ascending: false)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return List<Map<String, dynamic>>.from(data as List);
    } catch (_) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> createCategory({
    required String name,
    required String image,
  }) async {
    try {
      final response = await _client
          .from('categories')
          .insert({'name': name, 'image': image})
          .select()
          .single()
          .execute();
      final data = response.data;
      if (data == null) return null;
      return Map<String, dynamic>.from(data as Map);
    } catch (_) {
      return null;
    }
  }

  Future<String?> uploadProductImage(String fileName, Uint8List bytes) async {
    try {
      final path = fileName;
      await _client.storage
          .from('product-images')
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );
      return _client.storage.from('product-images').getPublicUrl(path);
    } catch (_) {
      return null;
    }
  }

  Future<Product?> createProduct({
    required String title,
    required String description,
    required double price,
    required int stock,
    required String thumbnail,
    required String categoryId,
  }) async {
    try {
      final response = await _client
          .from('products')
          .insert({
            'title': title,
            'description': description,
            'price': price,
            'stock': stock,
            'thumbnail': thumbnail,
            'category_id': categoryId,
          })
          .select()
          .single()
          .execute();
      final data = response.data;
      if (data == null) return null;
      return Product.fromMap(Map<String, dynamic>.from(data as Map));
    } catch (_) {
      return null;
    }
  }

  Future<void> uploadProductImages(
    String productId,
    List<String> imageUrls,
  ) async {
    if (imageUrls.isEmpty) return;
    final rows = imageUrls
        .map((url) => {'product_id': productId, 'image_url': url})
        .toList();
    try {
      await _client.from('product_images').insert(rows);
    } catch (_) {
      // Extra product images are optional; the thumbnail is stored on products.
    }
  }

  Future<void> deleteProduct(String productId) async {
    await _client.from('product_images').delete().eq('product_id', productId);
    await _client.from('products').delete().eq('id', productId);
  }

  Future<void> updateProduct({
    required String id,
    required String title,
    required String description,
    required double price,
    required int stock,
    required String thumbnail,
    required String categoryId,
  }) async {
    await _client
        .from('products')
        .update({
          'title': title,
          'description': description,
          'price': price,
          'stock': stock,
          'thumbnail': thumbnail,
          'category_id': categoryId,
        })
        .eq('id', id);
  }
}
