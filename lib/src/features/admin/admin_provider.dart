import 'package:flutter/material.dart';
import '../catalog/models/product.dart';
import 'admin_repository.dart';

class AdminProvider extends ChangeNotifier {
  final AdminRepository _repository = AdminRepository();
  bool isLoading = false;
  Map<String, int> stats = {};
  List<Product> products = [];
  List<Map<String, dynamic>> users = [];
  List<Map<String, dynamic>> recentOrders = [];
  String? error;

  Future<void> loadDashboard() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      stats = await _repository.fetchStats();
      recentOrders = await _repository.fetchRecentOrders();
      products = await _repository.fetchProducts();
      users = await _repository.fetchUsers();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadUsers() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      users = await _repository.fetchUsers();
    } catch (e) {
      error = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _repository.deleteProduct(productId);
      products.removeWhere((product) => product.id == productId);
      notifyListeners();
    } catch (e) {
      error = e.toString();
      notifyListeners();
    }
  }
}
