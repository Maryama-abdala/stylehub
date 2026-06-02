import '../../catalog/models/product.dart';

class OrderItem {
  final String id;
  final String orderId;
  final Product product;
  final int quantity;
  final double price;

  OrderItem({
    required this.id,
    required this.orderId,
    required this.product,
    required this.quantity,
    required this.price,
  });

  factory OrderItem.fromMap(Map<String, dynamic> map) {
    return OrderItem(
      id: map['id'] as String,
      orderId: map['order_id'] as String? ?? '',
      quantity: (map['quantity'] as int?) ?? 0,
      price: (map['price'] as num?)?.toDouble() ?? 0,
      product: Product.fromMap(
        (map['product'] ?? map['products']) as Map<String, dynamic>,
      ),
    );
  }
}
