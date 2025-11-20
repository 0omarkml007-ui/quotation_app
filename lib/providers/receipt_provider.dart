// lib/providers/receipt_provider.dart
import 'package:flutter/material.dart';
import '../models/receipt.dart';
import 'storage_provider.dart';
import 'dart:convert';

class ReceiptProvider with ChangeNotifier {
  List<Receipt> _receiptList = [];
  static const String _receiptKey = 'receipt_list';

  ReceiptProvider() {
    _loadReceipts();
  }

  List<Receipt> get receiptList => _receiptList;

  Future<void> addReceipt(Receipt receipt) async {
    _receiptList.add(receipt);
    await _saveReceipts();
    notifyListeners();
  }

  Future<void> updateReceipt(String id, Receipt newReceipt) async {
    final index = _receiptList.indexWhere((r) => r.id == id);
    if (index != -1) {
      _receiptList[index] = newReceipt;
      await _saveReceipts();
      notifyListeners();
    }
  }

  Future<void> deleteReceipt(String id) async {
    _receiptList.removeWhere((r) => r.id == id);
    await _saveReceipts();
    notifyListeners();
  }

  Future<void> _saveReceipts() async {
    try {
      List<String> receiptJsonList = _receiptList.map((r) {
        return jsonEncode(r.toJson());
      }).toList();
      await StorageProvider.saveStringList(_receiptKey, receiptJsonList);
    } catch (e) {
      print("Error saving receipts: $e");
    }
  }

  Future<void> _loadReceipts() async {
    try {
      List<String> receiptJsonList =
          StorageProvider.loadStringList(_receiptKey);
      _receiptList = receiptJsonList.map((rString) {
        Map<String, dynamic> jsonMap = jsonDecode(rString);
        return Receipt.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading receipts (corrupt data): $e");
      _receiptList = [];
      await StorageProvider.saveStringList(_receiptKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _receiptList = jsonData.map((data) => Receipt.fromJson(data)).toList();
      await _saveReceipts();
      notifyListeners();
    } catch (e) {
      print("Error restoring receipts: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _receiptList = []; // Khali list
    await _saveReceipts();
    notifyListeners();
  }
}
