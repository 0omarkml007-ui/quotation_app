// lib/providers/product_provider.dart
import 'package:flutter/material.dart';
import '../models/product.dart';
import 'storage_provider.dart';
import 'dart:convert';

class ProductProvider with ChangeNotifier {
  List<Product> _productList = [];
  static const String _productKey = 'product_list';

  ProductProvider() {
    _loadProducts();
  }

  List<Product> get productList => _productList;

  void addProduct(Product product) {
    _productList.add(product);
    _saveProducts();
    notifyListeners();
  }

  void updateProduct(int index, Product newProduct) {
    if (index >= 0 && index < _productList.length) {
      _productList[index] = newProduct;
      _saveProducts();
      notifyListeners();
    }
  }

  void deleteProduct(int index) {
    if (index >= 0 && index < _productList.length) {
      _productList.removeAt(index);
      _saveProducts();
      notifyListeners();
    }
  }

  Future<void> _saveProducts() async {
    try {
      List<String> productsJsonList = _productList.map((product) {
        return jsonEncode(product.toJson());
      }).toList();
      await StorageProvider.saveStringList(_productKey, productsJsonList);
    } catch (e) {
      print("Error saving products: $e");
    }
  }

  Future<void> _loadProducts() async {
    try {
      List<String> productsJsonList =
          StorageProvider.loadStringList(_productKey);
      _productList = productsJsonList.map((productString) {
        Map<String, dynamic> jsonMap = jsonDecode(productString);
        return Product.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading products (corrupt data): $e");
      _productList = [];
      await StorageProvider.saveStringList(_productKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _productList = jsonData.map((data) => Product.fromJson(data)).toList();
      await _saveProducts();
      notifyListeners();
    } catch (e) {
      print("Error restoring products: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _productList = []; // Khali list
    await _saveProducts();
    notifyListeners();
  }
}
