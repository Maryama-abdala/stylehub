import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import '../catalog/models/category.dart';
import '../catalog/models/product.dart';
import '../catalog/models/product_image.dart';

class CatalogRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Category>> fetchCategories() async {
    try {
      final response = await _client
          .from('categories')
          .select()
          .order('name')
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) => Category.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<List<Product>> fetchProducts({String? categoryId}) async {
    try {
      var query = _client.from('products').select();
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }
      final response = await query
          .order('created_at', ascending: false)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) => Product.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<Product?> fetchProductById(String id) async {
    try {
      final response = await _client
          .from('products')
          .select()
          .eq('id', id)
          .single()
          .execute();
      final data = response.data;
      if (data == null) return null;
      return Product.fromMap(Map<String, dynamic>.from(data as Map));
    } on PostgrestException {
      return null;
    }
  }

  Future<List<ProductImage>> fetchProductImages(String productId) async {
    try {
      final response = await _client
          .from('product_images')
          .select()
          .eq('product_id', productId)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) =>
                ProductImage.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<List<Product>> fetchFeaturedProducts() async {
    try {
      final response = await _client
          .from('products')
          .select()
          .order('created_at', ascending: false)
          .limit(6)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) => Product.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<List<Product>> searchProducts(String query) async {
    try {
      final response = await _client
          .from('products')
          .select()
          .ilike('title', '%$query%')
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map(
            (item) => Product.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } on PostgrestException {
      return [];
    }
  }
}
