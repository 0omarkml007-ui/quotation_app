// lib/providers/quotation_provider.dart
import 'package:flutter/material.dart';
import '../models/quotation.dart';
import 'storage_provider.dart';
import 'dart:convert';

class QuotationProvider with ChangeNotifier {
  List<Quotation> _quotationList = [];
  static const String _quotationKey = 'quotation_list';

  QuotationProvider() {
    _loadQuotations();
  }

  List<Quotation> get quotationList => _quotationList;

  Future<void> addQuotation(Quotation quotation) async {
    _quotationList.add(quotation);
    await _saveQuotations();
    notifyListeners();
  }

  Future<void> updateQuotation(String id, Quotation newQuotation) async {
    final index = _quotationList.indexWhere((q) => q.id == id);
    if (index != -1) {
      _quotationList[index] = newQuotation;
      await _saveQuotations();
      notifyListeners();
    }
  }

  Future<void> deleteQuotation(String id) async {
    _quotationList.removeWhere((q) => q.id == id);
    await _saveQuotations();
    notifyListeners();
  }

  Future<void> _saveQuotations() async {
    try {
      List<String> quotationsJsonList = _quotationList.map((quotation) {
        return jsonEncode(quotation.toJson());
      }).toList();
      await StorageProvider.saveStringList(_quotationKey, quotationsJsonList);
    } catch (e) {
      print("Error saving quotations: $e");
    }
  }

  Future<void> _loadQuotations() async {
    try {
      List<String> quotationsJsonList =
          StorageProvider.loadStringList(_quotationKey);
      _quotationList = quotationsJsonList.map((quotationString) {
        Map<String, dynamic> jsonMap = jsonDecode(quotationString);
        return Quotation.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading quotations (corrupt data): $e");
      _quotationList = [];
      await StorageProvider.saveStringList(_quotationKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _quotationList =
          jsonData.map((data) => Quotation.fromJson(data)).toList();
      await _saveQuotations();
      notifyListeners();
    } catch (e) {
      print("Error restoring quotations: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _quotationList = []; // Khali list
    await _saveQuotations();
    notifyListeners();
  }
}
