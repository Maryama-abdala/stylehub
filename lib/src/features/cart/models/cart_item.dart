import '../../catalog/models/product.dart';

class CartItem {
  final String id;
  final String userId;
  final Product product;
  final int quantity;

  CartItem({
    required this.id,
    required this.userId,
    required this.product,
    required this.quantity,
  });

  factory CartItem.fromMap(Map<String, dynamic> map) {
    return CartItem(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      quantity: (map['quantity'] as int?) ?? 0,
      product: Product.fromMap(
        (map['product'] ?? map['products']) as Map<String, dynamic>,
      ),
    );
  }
}
