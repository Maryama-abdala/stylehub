import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../admin/admin_provider.dart';
import '../../admin/widgets/admin_drawer.dart';
import '../../orders/screens/order_detail_screen.dart';
import 'admin_products_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const String routeName = '/admin/dashboard';
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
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
    return Scaffold(
      appBar: AppBar(title: const Text('Admin Dashboard')),
      body: admin.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 16,
                    runSpacing: 16,
                    children: admin.stats.entries.map((entry) {
                      return _StatCard(
                        label: entry.key,
                        value: entry.value.toString(),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Latest Orders',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: admin.recentOrders.isEmpty
                        ? const Center(child: Text('No recent orders yet'))
                        : ListView.builder(
                            itemCount: admin.recentOrders.length,
                            itemBuilder: (_, index) {
                              final order = admin.recentOrders[index];
                              return _RecentOrderTile(order: order);
                            },
                          ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AdminProductsScreen()),
        ),
        label: const Text('Manage Products'),
        icon: const Icon(Icons.storefront),
      ),
      drawer: const AdminDrawer(currentSection: AdminDrawerSection.dashboard),
    );
  }
}

class _RecentOrderTile extends StatelessWidget {
  final Map<String, dynamic> order;

  const _RecentOrderTile({required this.order});

  @override
  Widget build(BuildContext context) {
    final id = order['id']?.toString() ?? '';
    final shortId = id.length > 8 ? id.substring(0, 8) : id;
    final status = order['status']?.toString() ?? 'pending';
    final total = (order['total_price'] as num?)?.toDouble() ?? 0;
    final createdAt = DateTime.tryParse(order['created_at']?.toString() ?? '');
    final dateLabel = createdAt == null
        ? ''
        : '${createdAt.day}/${createdAt.month}/${createdAt.year}';

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: const CircleAvatar(
          backgroundColor: Color(0xFFF3EBDD),
          child: Icon(Icons.receipt_long_outlined, color: Color(0xFFC9A16B)),
        ),
        title: Text('Order #$shortId'),
        subtitle: Text('$status - $dateLabel'),
        trailing: Text(
          ' ${total.toStringAsFixed(2)} dollar',
          style: const TextStyle(
            color: Color(0xFFC9A16B),
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: id.isEmpty
            ? null
            : () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => OrderDetailScreen(orderId: id),
                  ),
                ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 160,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54)),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Color(0xFFC9A16B),
            ),
          ),
        ],
      ),
    );
  }
}
