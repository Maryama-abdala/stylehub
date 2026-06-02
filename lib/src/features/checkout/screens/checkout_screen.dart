import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/auth_provider.dart';
import '../../cart/cart_provider.dart';
import '../../cart/models/cart_item.dart';
import '../../orders/order_provider.dart';
import '../../orders/models/order_item.dart';

class CheckoutScreen extends StatefulWidget {
  static const String routeName = '/checkout';
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder(List<CartItem> cartItems, String userId) async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    final orderItems = cartItems
        .map(
          (item) => OrderItem(
            id: '',
            orderId: '',
            product: item.product,
            quantity: item.quantity,
            price: item.product.price,
          ),
        )
        .toList();
    setState(() {
      _submitting = true;
    });
    await orderProvider.placeOrder(
      userId,
      _addressController.text.trim(),
      _phoneController.text.trim(),
      orderItems,
    );
    setState(() {
      _submitting = false;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Order placed successfully')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final cart = Provider.of<CartProvider>(context);
    final cartItems = cart.items;
    final total = cartItems.fold(
      0.0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'Delivery address'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone number'),
            ),
            const SizedBox(height: 24),
            const Text(
              'Order Summary',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: cartItems.length,
                itemBuilder: (_, index) {
                  final item = cartItems[index];
                  return ListTile(
                    title: Text(item.product.title),
                    subtitle: Text(
                      '${item.quantity} × \u007F${item.product.price.toStringAsFixed(2)}',
                    ),
                  );
                },
              ),
            ),
            Text(
              'Total: \u007F${total.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _submitting || auth.user == null
                  ? null
                  : () => _submitOrder(cartItems, auth.user!.id),
              child: SizedBox(
                height: 56,
                child: Center(
                  child: _submitting
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Place Order',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
