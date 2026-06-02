import 'package:flutter/material.dart';
import 'catalog_repository.dart';
import 'models/category.dart';
import 'models/product.dart';

class CatalogProvider extends ChangeNotifier {
  final CatalogRepository _repository = CatalogRepository();
  bool isLoading = false;
  List<Category> categories = [];
  List<Product> featuredProducts = [];
  List<Product> newArrivals = [];
  List<Product> allProducts = [];
  String searchTerm = '';

  Future<void> loadCatalog() async {
    isLoading = true;
    notifyListeners();
    categories = await _repository.fetchCategories();
    featuredProducts = await _repository.fetchFeaturedProducts();
    newArrivals = await _repository.fetchProducts();
    allProducts = featuredProducts;
    isLoading = false;
    notifyListeners();
  }

  Future<void> search(String query) async {
    searchTerm = query;
    if (query.isEmpty) {
      allProducts = featuredProducts;
      notifyListeners();
      return;
    }
    isLoading = true;
    notifyListeners();
    allProducts = await _repository.searchProducts(query);
    isLoading = false;
    notifyListeners();
  }
}
