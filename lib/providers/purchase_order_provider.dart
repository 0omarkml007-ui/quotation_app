// lib/providers/purchase_order_provider.dart
import 'package:flutter/material.dart';
import '../models/purchase_order.dart';
import 'storage_provider.dart';
import 'dart:convert';

class PurchaseOrderProvider with ChangeNotifier {
  List<PurchaseOrder> _poList = [];
  static const String _poKey = 'purchase_order_list';

  PurchaseOrderProvider() {
    _loadPurchaseOrders();
  }

  List<PurchaseOrder> get poList => _poList;

  Future<void> addPurchaseOrder(PurchaseOrder po) async {
    _poList.add(po);
    await _savePurchaseOrders();
    notifyListeners();
  }

  Future<void> updatePurchaseOrder(String id, PurchaseOrder newPO) async {
    final index = _poList.indexWhere((po) => po.id == id);
    if (index != -1) {
      _poList[index] = newPO;
      await _savePurchaseOrders();
      notifyListeners();
    }
  }

  Future<void> deletePurchaseOrder(String id) async {
    _poList.removeWhere((po) => po.id == id);
    await _savePurchaseOrders();
    notifyListeners();
  }

  Future<void> _savePurchaseOrders() async {
    try {
      List<String> poJsonList = _poList.map((po) {
        return jsonEncode(po.toJson());
      }).toList();
      await StorageProvider.saveStringList(_poKey, poJsonList);
    } catch (e) {
      print("Error saving purchase orders: $e");
    }
  }

  Future<void> _loadPurchaseOrders() async {
    try {
      List<String> poJsonList = StorageProvider.loadStringList(_poKey);
      _poList = poJsonList.map((poString) {
        Map<String, dynamic> jsonMap = jsonDecode(poString);
        return PurchaseOrder.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading purchase orders (corrupt data): $e");
      _poList = [];
      await StorageProvider.saveStringList(_poKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _poList = jsonData.map((data) => PurchaseOrder.fromJson(data)).toList();
      await _savePurchaseOrders();
      notifyListeners();
    } catch (e) {
      print("Error restoring purchase orders: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _poList = []; // Khali list
    await _savePurchaseOrders();
    notifyListeners();
  }
}
