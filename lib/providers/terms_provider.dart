// lib/providers/terms_provider.dart
import 'package:flutter/material.dart';
import '../models/term.dart';
import 'storage_provider.dart';
import 'dart:convert';

class TermsProvider with ChangeNotifier {
  List<Term> _termsList = [];
  static const String _termsKey = 'terms_list';

  TermsProvider() {
    _loadTerms();
  }

  List<Term> get termsList => _termsList;

  void addTerm(String text) {
    _termsList.add(Term(text: text, isSelected: true));
    _saveTerms();
    notifyListeners();
  }

  void toggleTerm(Term term) {
    final index = _termsList.indexWhere((t) => t.text == term.text);
    if (index != -1) {
      _termsList[index].isSelected = !_termsList[index].isSelected;
      _saveTerms();
      notifyListeners();
    }
  }

  Future<void> _saveTerms() async {
    try {
      List<String> termsJsonList = _termsList.map((term) {
        return jsonEncode(term.toJson());
      }).toList();
      await StorageProvider.saveStringList(_termsKey, termsJsonList);
    } catch (e) {
      print("Error saving terms: $e");
    }
  }

  Future<void> _loadTerms() async {
    try {
      List<String> termsJsonList = StorageProvider.loadStringList(_termsKey);
      _termsList = termsJsonList.map((termString) {
        Map<String, dynamic> jsonMap = jsonDecode(termString);
        return Term.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading terms (corrupt data): $e");
      _termsList = [];
      await StorageProvider.saveStringList(_termsKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _termsList = jsonData.map((data) => Term.fromJson(data)).toList();
      await _saveTerms();
      notifyListeners();
    } catch (e) {
      print("Error restoring terms: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _termsList = []; // Khali list
    await _saveTerms();
    notifyListeners();
  }
}
