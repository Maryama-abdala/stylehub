import 'order_item.dart';

class Order {
  final String id;
  final String userId;
  final double totalPrice;
  final String status;
  final String address;
  final String phone;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.userId,
    required this.totalPrice,
    required this.status,
    required this.address,
    required this.phone,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromMap(Map<String, dynamic> map) {
    final items =
        (map['order_items'] as List?)
            ?.map((item) => OrderItem.fromMap(item as Map<String, dynamic>))
            .toList() ??
        [];
    return Order(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      totalPrice: (map['total_price'] as num?)?.toDouble() ?? 0,
      status: map['status'] as String? ?? 'pending',
      address: map['address'] as String? ?? '',
      phone: map['phone'] as String? ?? '',
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      items: items,
    );
  }
}
