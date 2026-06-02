import 'package:flutter/material.dart';
import 'models/order.dart';
import 'models/order_item.dart';
import 'order_repository.dart';

class OrderProvider extends ChangeNotifier {
  final OrderRepository _repository = OrderRepository();
  List<Order> orders = [];
  bool isLoading = false;

  Future<void> loadOrders(String userId) async {
    isLoading = true;
    notifyListeners();
    orders = await _repository.fetchOrders(userId);
    isLoading = false;
    notifyListeners();
  }

  Future<void> placeOrder(
    String userId,
    String address,
    String phone,
    List<OrderItem> items,
  ) async {
    final total = items.fold(
      0.0,
      (sum, item) => sum + item.price * item.quantity,
    );
    await _repository.placeOrder(
      userId: userId,
      address: address,
      phone: phone,
      total: total,
      items: items,
    );
    await loadOrders(userId);
  }
}
