import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../wishlist_provider.dart';

class WishlistScreen extends StatefulWidget {
  static const String routeName = '/wishlist';
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      if (auth.user != null) {
        Provider.of<WishlistProvider>(
          context,
          listen: false,
        ).loadWishlist(auth.user!.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final wishlist = Provider.of<WishlistProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: wishlist.isLoading
          ? const Center(child: CircularProgressIndicator())
          : wishlist.error != null
          ? Center(child: Text(wishlist.error!))
          : wishlist.items.isEmpty
          ? const Center(child: Text('Save stylish items to your wishlist'))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wishlist.items.length,
              itemBuilder: (_, index) {
                final item = wishlist.items[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Image.network(
                      item.product.thumbnail,
                      width: 64,
                      fit: BoxFit.cover,
                    ),
                    title: Text(item.product.title),
                    subtitle: Text(
                      'KSh ${item.product.price.toStringAsFixed(2)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () {
                        final auth = Provider.of<AuthProvider>(
                          context,
                          listen: false,
                        );
                        if (auth.user != null) {
                          wishlist.toggleWishlist(
                            auth.user!.id,
                            item.product.id,
                          );
                        }
                      },
                    ),
                  ),
                );
              },
            ),
    );
  }
}
