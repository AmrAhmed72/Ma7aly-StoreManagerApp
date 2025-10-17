import 'dart:async';
import 'package:hive/hive.dart';
import '../models/product.dart';
import '../services/database_service.dart';

class ProductRepository {
  // Get box lazily to avoid initialization issues on Web
  Box<Product> get _box => DatabaseService.getProductsBox();

  // Get all products
  List<Product> getAllProducts() {
    return _box.values.toList();
  }

  // Get product by ID
  Product? getProductById(String id) {
    return _box.values.firstWhere(
      (product) => product.id == id,
      orElse: () => throw Exception('Product not found'),
    );
  }

  // Add new product
  Future<void> addProduct(Product product) async {
    await _box.put(product.id, product);
  }

  // Update product
  Future<void> updateProduct(Product product) async {
    product.updatedAt = DateTime.now();
    await _box.put(product.id, product);
  }

  // Delete product
  Future<void> deleteProduct(String id) async {
    await _box.delete(id);
  }

  // Get products by category
  List<Product> getProductsByCategory(String category) {
    return _box.values.where((product) => product.category == category).toList();
  }

  // Get low stock products
  List<Product> getLowStockProducts() {
    return _box.values.where((product) => product.isLowStock).toList();
  }

  // Search products by name
  List<Product> searchProducts(String query) {
    final lowerQuery = query.toLowerCase();
    return _box.values
        .where((product) =>
            product.name.toLowerCase().contains(lowerQuery) ||
            product.category.toLowerCase().contains(lowerQuery))
        .toList();
  }

  // Get all categories
  List<String> getAllCategories() {
    final categories = <String>{};
    for (var product in _box.values) {
      categories.add(product.category);
    }
    return categories.toList()..sort();
  }

  // Update product stock
  Future<void> updateStock(String productId, int newQuantity) async {
    final product = getProductById(productId);
    if (product != null) {
      final updatedProduct = product.copyWith(
        quantityInStock: newQuantity,
        updatedAt: DateTime.now(),
      );
      await updateProduct(updatedProduct);
    }
  }

  // Reduce stock (for sales)
  Future<bool> reduceStock(String productId, int quantity) async {
    final product = getProductById(productId);
    if (product != null && product.quantityInStock >= quantity) {
      final newQuantity = product.quantityInStock - quantity;
      await updateStock(productId, newQuantity);
      return true;
    }
    return false;
  }

  // Get total products count
  int getTotalProductsCount() {
    return _box.length;
  }

  // Get total stock value
  double getTotalStockValue() {
    return _box.values.fold<double>(
      0.0,
      (sum, product) => sum + product.totalStockValue,
    );
  }

  // Watch products (for real-time updates)
  Stream<List<Product>> watchProducts() {
    // Create a stream controller
    final controller = StreamController<List<Product>>();
    
    // Add initial data
    controller.add(getAllProducts());
    
    // Listen to box changes
    final subscription = _box.watch().listen((event) {
      if (!controller.isClosed) {
        controller.add(getAllProducts());
      }
    });
    
    // Clean up when stream is cancelled
    controller.onCancel = () {
      subscription.cancel();
      controller.close();
    };
    
    return controller.stream;
  }
}
