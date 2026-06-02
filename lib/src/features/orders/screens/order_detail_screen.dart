import 'package:flutter/material.dart';
import '../../orders/order_repository.dart';
import '../../orders/models/order.dart';

class OrderDetailScreen extends StatefulWidget {
  static const String routeName = '/order-detail';
  final String orderId;
  const OrderDetailScreen({super.key, required this.orderId});

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final OrderRepository _repository = OrderRepository();
  Order? order;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    final fetched = await _repository.fetchOrderById(widget.orderId);
    if (mounted) {
      setState(() {
        order = fetched;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Order Details')),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : order == null
          ? const Center(child: Text('Order not found'))
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order!.id}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  Text('Status: ${order!.status}'),
                  const SizedBox(height: 12),
                  Text('Delivery: ${order!.address}'),
                  const SizedBox(height: 12),
                  Text('Phone: ${order!.phone}'),
                  const SizedBox(height: 20),
                  const Text(
                    'Items',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.builder(
                      itemCount: order!.items.length,
                      itemBuilder: (_, index) {
                        final item = order!.items[index];
                        return ListTile(
                          title: Text(item.product.title),
                          subtitle: Text(
                            '${item.quantity} x KSh ${item.price.toStringAsFixed(2)}',
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
