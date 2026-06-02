import 'package:supabase_flutter/supabase_flutter.dart';

import '../../services/supabase_service.dart';
import 'models/order.dart';
import 'models/order_item.dart';

class OrderRepository {
  final SupabaseClient _client = SupabaseService.client;

  Future<List<Order>> fetchOrders(String userId) async {
    try {
      final response = await _client
          .from('orders')
          .select('*, order_items(product:products(*))')
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .execute();
      final data = response.data;
      if (data == null) return [];
      return (data as List)
          .map((item) => Order.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
    } on PostgrestException {
      return [];
    }
  }

  Future<Order?> fetchOrderById(String orderId) async {
    try {
      final response = await _client
          .from('orders')
          .select('*, order_items(product:products(*))')
          .eq('id', orderId)
          .single()
          .execute();
      final data = response.data;
      if (data == null) return null;
      return Order.fromMap(Map<String, dynamic>.from(data as Map));
    } on PostgrestException {
      return null;
    }
  }

  Future<String?> placeOrder({
    required String userId,
    required String address,
    required String phone,
    required double total,
    required List<OrderItem> items,
  }) async {
    try {
      final orderResponse = await _client
          .from('orders')
          .insert({
            'user_id': userId,
            'total_price': total,
            'status': 'processing',
            'address': address,
            'phone': phone,
          })
          .select()
          .single()
          .execute();
      final orderData = orderResponse.data;
      if (orderData == null) return null;
      final orderId = (orderData as Map)['id'] as String;
      final rows = items
          .map(
            (item) => {
              'order_id': orderId,
              'product_id': item.product.id,
              'quantity': item.quantity,
              'price': item.price,
            },
          )
          .toList();
      await _client.from('order_items').insert(rows);
      return orderId;
    } on PostgrestException {
      return null;
    }
  }
}
