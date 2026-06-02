import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
// Import-kan hoose waa midka ugu muhiimsan
import '../../../core/config/supabase_config.dart';
import '../../catalog/catalog_provider.dart';
import '../../catalog/models/category.dart';
import '../../catalog/models/product.dart';
import '../../admin/widgets/admin_drawer.dart';
import '../../auth/auth_provider.dart';
import 'category_screen.dart';
import 'product_detail_screen.dart';
import '../../wishlist/screens/wishlist_screen.dart';
import '../../wishlist/wishlist_provider.dart';
import '../../cart/screens/cart_screen.dart';
import '../../auth/screens/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  static const String routeName = '/home';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CatalogProvider>(context, listen: false).loadCatalog();
      final auth = Provider.of<AuthProvider>(context, listen: false);
      auth.refreshProfile();
      final userId = auth.user?.id;
      if (userId != null) {
        Provider.of<WishlistProvider>(context, listen: false).loadWishlistIfNeeded(userId);
      }
    });
  }

  // Function-kan wuxuu saxayaa sawirada
  String _fixUrl(String? url) {
    if (url == null || url.isEmpty) return '';
    if (url.startsWith('http')) return url;
    final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
    return '${SupabaseConfig.supabaseUrl}/storage/v1/object/public/product-images/$cleanUrl';
  }

  @override
  Widget build(BuildContext context) {
    final catalog = Provider.of<CatalogProvider>(context);
    final auth = Provider.of<AuthProvider>(context);
    final isAdmin = auth.user?.isAdmin ?? false;
    final isSearching = catalog.searchTerm.trim().isNotEmpty;
    final visibleProducts = isSearching ? catalog.allProducts : catalog.featuredProducts;

    return Scaffold(
      appBar: AppBar(
        leading: isAdmin
            ? Builder(
          builder: (context) => IconButton(
            onPressed: () => Scaffold.of(context).openDrawer(),
            icon: const Icon(Icons.admin_panel_settings_outlined),
          ),
        )
            : null,
        title: const Text('StyleHub'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WishlistScreen())),
            icon: const Icon(Icons.favorite_border),
          ),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartScreen())),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen())),
            icon: const Icon(Icons.person_outline),
          ),
        ],
      ),
      drawer: isAdmin ? const AdminDrawer() : null,
      body: catalog.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
        onRefresh: () => catalog.loadCatalog(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _searchController,
              onChanged: catalog.search,
              decoration: InputDecoration(
                hintText: 'Search premium styles',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    catalog.search('');
                  },
                )
                    : null,
              ),
            ),
            const SizedBox(height: 24),
            if (!isSearching) ...[
              _SectionHeader(
                title: 'Trending Collections',
                onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryScreen(title: 'All Collections'))),
              ),
              SizedBox(
                height: 170,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: catalog.categories.length,
                  itemBuilder: (_, index) {
                    final category = catalog.categories[index];
                    return _CategoryCard(category: category, fixUrl: _fixUrl);
                  },
                ),
              ),
              const SizedBox(height: 24),
            ],
            _SectionHeader(
              title: isSearching ? 'Search Results' : 'Featured Products',
              onSeeAll: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryScreen(title: 'All Products'))),
            ),
            if (visibleProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: Center(child: Text('No products found')),
              ),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleProducts.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.68,
              ),
              itemBuilder: (_, index) {
                final product = visibleProducts[index];
                return _ProductCard(product: product, fixUrl: _fixUrl);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  final Category category;
  final String Function(String?) fixUrl;
  const _CategoryCard({required this.category, required this.fixUrl});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => CategoryScreen(category: category))),
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: Colors.grey[200],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              CachedNetworkImage(
                imageUrl: fixUrl(category.image),
                width: 140,
                height: 170,
                fit: BoxFit.cover,
                errorWidget: (context, url, error) => const Icon(Icons.image_not_supported),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.6)],
                  ),
                ),
                padding: const EdgeInsets.all(16),
                alignment: Alignment.bottomLeft,
                child: Text(category.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final String Function(String?) fixUrl;
  const _ProductCard({required this.product, required this.fixUrl});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final wishlist = Provider.of<WishlistProvider>(context);
    final userId = auth.user?.id;
    final isWishlisted = wishlist.isWishlisted(product.id);
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(productId: product.id))),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  child: CachedNetworkImage(
                    imageUrl: fixUrl(product.thumbnail),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8, right: 8,
                  child: _WishlistIconButton(
                    isWishlisted: isWishlisted,
                    onPressed: userId == null ? null : () => wishlist.toggleWishlist(userId, product.id),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(product.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(' ${product.price.toStringAsFixed(2)} dollar', style: const TextStyle(color: Color(0xFFC9A16B), fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WishlistIconButton extends StatelessWidget {
  final bool isWishlisted;
  final VoidCallback? onPressed;
  const _WishlistIconButton({required this.isWishlisted, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white.withOpacity(0.92),
      shape: const CircleBorder(),
      child: IconButton(
        icon: Icon(isWishlisted ? Icons.favorite : Icons.favorite_border, color: const Color(0xFFC9A16B)),
        onPressed: onPressed,
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          if (onSeeAll != null)
            TextButton(
              onPressed: onSeeAll,
              child: const Text('See all', style: TextStyle(color: Color(0xFFC9A16B), fontWeight: FontWeight.bold)),
            ),
        ],
      ),
    );
  }
}