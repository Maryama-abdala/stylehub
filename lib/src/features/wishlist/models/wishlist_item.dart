import '../../catalog/models/product.dart';

class WishlistItem {
  final String id;
  final String userId;
  final Product product;

  WishlistItem({required this.id, required this.userId, required this.product});

  factory WishlistItem.fromMap(Map<String, dynamic> map) {
    return WishlistItem(
      id: map['id'] as String,
      userId: map['user_id'] as String? ?? '',
      product: Product.fromMap(
        (map['product'] ?? map['products']) as Map<String, dynamic>,
      ),
    );
  }
}
