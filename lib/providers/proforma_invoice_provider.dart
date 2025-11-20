// lib/providers/proforma_invoice_provider.dart
import 'package:flutter/material.dart';
import '../models/proforma_invoice.dart';
import 'storage_provider.dart';
import 'dart:convert';

class ProformaInvoiceProvider with ChangeNotifier {
  List<ProformaInvoice> _piList = [];
  static const String _piKey = 'proforma_invoice_list';

  ProformaInvoiceProvider() {
    _loadProformaInvoices();
  }

  List<ProformaInvoice> get piList => _piList;

  Future<void> addProformaInvoice(ProformaInvoice pi) async {
    _piList.add(pi);
    await _saveProformaInvoices();
    notifyListeners();
  }

  Future<void> updateProformaInvoice(String id, ProformaInvoice newPI) async {
    final index = _piList.indexWhere((pi) => pi.id == id);
    if (index != -1) {
      _piList[index] = newPI;
      await _saveProformaInvoices();
      notifyListeners();
    }
  }

  Future<void> deleteProformaInvoice(String id) async {
    _piList.removeWhere((pi) => pi.id == id);
    await _saveProformaInvoices();
    notifyListeners();
  }

  Future<void> _saveProformaInvoices() async {
    try {
      List<String> piJsonList = _piList.map((pi) {
        return jsonEncode(pi.toJson());
      }).toList();
      await StorageProvider.saveStringList(_piKey, piJsonList);
    } catch (e) {
      print("Error saving proforma invoices: $e");
    }
  }

  Future<void> _loadProformaInvoices() async {
    try {
      List<String> piJsonList = StorageProvider.loadStringList(_piKey);
      _piList = piJsonList.map((piString) {
        Map<String, dynamic> jsonMap = jsonDecode(piString);
        return ProformaInvoice.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading proforma invoices (corrupt data): $e");
      _piList = [];
      await StorageProvider.saveStringList(_piKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _piList = jsonData.map((data) => ProformaInvoice.fromJson(data)).toList();
      await _saveProformaInvoices();
      notifyListeners();
    } catch (e) {
      print("Error restoring proforma invoices: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _piList = []; // Khali list
    await _saveProformaInvoices();
    notifyListeners();
  }
}
