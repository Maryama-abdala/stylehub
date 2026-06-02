import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../../catalog/catalog_repository.dart';
import '../../catalog/models/product.dart';
import '../../cart/cart_provider.dart';
import '../../wishlist/wishlist_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  static const String routeName = '/product-detail';
  final String productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final CatalogRepository _repository = CatalogRepository();
  Product? _product;
  bool _loading = true;
  int _quantity = 1;

  @override
  void initState() {
    super.initState();
    _loadProduct();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final userId = auth.user?.id;
      if (userId != null) {
        Provider.of<WishlistProvider>(
          context,
          listen: false,
        ).loadWishlistIfNeeded(userId);
      }
    });
  }

  Future<void> _loadProduct() async {
    final product = await _repository.fetchProductById(widget.productId);
    if (mounted) {
      setState(() {
        _product = product;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final cart = Provider.of<CartProvider>(context);
    final wishlist = Provider.of<WishlistProvider>(context);
    final userId = auth.user?.id;
    final isWishlisted = _product != null && wishlist.isWishlisted(_product!.id);
    return Scaffold(
      appBar: AppBar(title: const Text('Product Details')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _product == null
          ? const Center(child: Text('Product not found'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                CachedNetworkImage(
                  imageUrl: _product!.thumbnail,
                  height: 320,
                  fit: BoxFit.cover,
                ),
                const SizedBox(height: 24),
                Text(
                  _product!.title,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                Text(
                  _product!.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      ' ${_product!.price.toStringAsFixed(2)} dollar',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFC9A16B),
                      ),
                    ),
                    Text(
                      'Stock ${_product!.stock}',
                      style: const TextStyle(color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    _QuantityButton(
                      icon: Icons.remove,
                      onTap: () => setState(() {
                        if (_quantity > 1) _quantity--;
                      }),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: Text(
                        _quantity.toString(),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _QuantityButton(
                      icon: Icons.add,
                      onTap: () => setState(() {
                        if (_quantity < _product!.stock) _quantity++;
                      }),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: Icon(
                        isWishlisted ? Icons.favorite : Icons.favorite_border,
                        color: const Color(0xFFC9A16B),
                      ),
                      tooltip: isWishlisted
                          ? 'Remove from wishlist'
                          : 'Add to wishlist',
                      onPressed: userId == null
                          ? null
                          : () async {
                              try {
                                await wishlist.toggleWishlist(
                                  userId,
                                  _product!.id,
                                );
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      isWishlisted
                                          ? 'Removed from wishlist'
                                          : 'Added to wishlist',
                                    ),
                                  ),
                                );
                              } catch (_) {
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      wishlist.error ??
                                          'Could not update wishlist',
                                    ),
                                  ),
                                );
                              }
                            },
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: userId == null
                      ? null
                      : () async {
                          try {
                            await cart.addToCart(
                              userId,
                              _product!.id,
                              _quantity,
                            );
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Added to cart')),
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  cart.error ?? 'Could not add to cart',
                                ),
                              ),
                            );
                          }
                        },
                  child: const SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: Center(
                      child: Text(
                        'Add to Cart',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _QuantityButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _QuantityButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 8),
          ],
        ),
        child: Icon(icon, color: Colors.black87),
      ),
    );
  }
}
