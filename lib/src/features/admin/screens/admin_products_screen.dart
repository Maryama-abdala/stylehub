import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../admin/admin_provider.dart';
import '../../admin/widgets/admin_drawer.dart';
import 'product_form_screen.dart';

class AdminProductsScreen extends StatefulWidget {
  static const String routeName = '/admin/products';
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => Provider.of<AdminProvider>(context, listen: false).loadDashboard(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final admin = Provider.of<AdminProvider>(context);
    final canGoBack = Navigator.canPop(context);
    return Scaffold(
      appBar: AppBar(
        leading: canGoBack ? const BackButton() : null,
        title: const Text('Manage Products'),
      ),
      drawer: canGoBack
          ? null
          : const AdminDrawer(currentSection: AdminDrawerSection.products),
      body: admin.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: admin.products.length,
              itemBuilder: (_, index) {
                final product = admin.products[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ListTile(
                    leading: Image.network(
                      product.thumbnail,
                      width: 60,
                      fit: BoxFit.cover,
                    ),
                    title: Text(product.title),
                    subtitle: Text(
                      ' ${product.price.toStringAsFixed(2)} dollar - Stock ${product.stock}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductFormScreen(product: product),
                            ),
                          ),
                          icon: const Icon(Icons.edit),
                        ),
                        IconButton(
                          onPressed: () => admin.deleteProduct(product.id),
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ProductFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Product'),
      ),
    );
  }
}
