// lib/providers/invoice_provider.dart
import 'package:flutter/material.dart';
import '../models/invoice.dart';
import 'storage_provider.dart';
import 'dart:convert';

class InvoiceProvider with ChangeNotifier {
  List<Invoice> _invoiceList = [];
  static const String _invoiceKey = 'invoice_list';

  InvoiceProvider() {
    _loadInvoices();
  }

  List<Invoice> get invoiceList => _invoiceList;

  Future<void> addInvoice(Invoice invoice) async {
    _invoiceList.add(invoice);
    await _saveInvoices();
    notifyListeners();
  }

  Future<void> updateInvoice(String id, Invoice newInvoice) async {
    final index = _invoiceList.indexWhere((inv) => inv.id == id);
    if (index != -1) {
      _invoiceList[index] = newInvoice;
      await _saveInvoices();
      notifyListeners();
    }
  }

  Future<void> deleteInvoice(String id) async {
    _invoiceList.removeWhere((inv) => inv.id == id);
    await _saveInvoices();
    notifyListeners();
  }

  Future<void> _saveInvoices() async {
    try {
      List<String> invoicesJsonList = _invoiceList.map((invoice) {
        return jsonEncode(invoice.toJson());
      }).toList();
      await StorageProvider.saveStringList(_invoiceKey, invoicesJsonList);
    } catch (e) {
      print("Error saving invoices: $e");
    }
  }

  Future<void> _loadInvoices() async {
    try {
      List<String> invoicesJsonList =
          StorageProvider.loadStringList(_invoiceKey);
      _invoiceList = invoicesJsonList.map((invoiceString) {
        Map<String, dynamic> jsonMap = jsonDecode(invoiceString);
        return Invoice.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading invoices (corrupt data): $e");
      _invoiceList = [];
      await StorageProvider.saveStringList(_invoiceKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _invoiceList = jsonData.map((data) => Invoice.fromJson(data)).toList();
      await _saveInvoices();
      notifyListeners();
    } catch (e) {
      print("Error restoring invoices: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _invoiceList = []; // Khali list
    await _saveInvoices();
    notifyListeners();
  }
}
