import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:stylehub/src/core/config/supabase_config.dart';
import '../../auth/auth_provider.dart';
import '../../wishlist/wishlist_provider.dart';
import '../../catalog/catalog_repository.dart';
import '../models/category.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  static const String routeName = '/category';
  final Category? category;
  final String title;

  const CategoryScreen({
    super.key,
    this.category,
    this.title = 'Products',
  });

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  String _fixUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
    return '${SupabaseConfig.supabaseUrl}/storage/v1/object/public/product-images/$cleanUrl';
  }

  Future<void> _loadProducts() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final userId = auth.user?.id;
    final repo = CatalogRepository();
    
    final products = await repo.fetchProducts(categoryId: widget.category?.id);
    
    if (!mounted) return;
    if (userId != null) {
      await Provider.of<WishlistProvider>(
        context,
        listen: false,
      ).loadWishlistIfNeeded(userId);
    }

    if (!mounted) return;
    setState(() {
      _products = products;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final wishlist = Provider.of<WishlistProvider>(context);
    final userId = auth.user?.id;
    final title = widget.category?.name ?? widget.title;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('No products found'))
              : GridView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _products.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 0.7,
                  ),
                  itemBuilder: (_, index) {
                    final product = _products[index];
                    final isWishlisted = wishlist.isWishlisted(product.id);
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              ProductDetailScreen(productId: product.id),
                        ),
                      ),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.06),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(24),
                                  ),
                                  child: CachedNetworkImage(
                                    imageUrl: _fixUrl(product.thumbnail),
                                    height: 150,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      height: 150,
                                      color: Colors.grey[100],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      height: 150,
                                      color: Colors.grey[200],
                                      child: const Icon(Icons.image_outlined),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Material(
                                    color: Colors.white.withOpacity(0.92),
                                    shape: const CircleBorder(),
                                    child: IconButton(
                                      icon: Icon(
                                        isWishlisted
                                            ? Icons.favorite
                                            : Icons.favorite_border,
                                        color: const Color(0xFFC9A16B),
                                      ),
                                      onPressed: userId == null
                                          ? null
                                          : () => wishlist.toggleWishlist(
                                                userId,
                                                product.id,
                                              ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.all(12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'KSh ${product.price.toStringAsFixed(2)}',
                                    style: const TextStyle(
                                      color: Color(0xFFC9A16B),
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
