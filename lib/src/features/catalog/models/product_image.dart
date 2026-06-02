class ProductImage {
  final String id;
  final String productId;
  final String imageUrl;

  ProductImage({
    required this.id,
    required this.productId,
    required this.imageUrl,
  });

  factory ProductImage.fromMap(Map<String, dynamic> map) {
    return ProductImage(
      id: map['id'] as String,
      productId: map['product_id'] as String? ?? '',
      imageUrl: map['image_url'] as String? ?? '',
    );
  }
}
