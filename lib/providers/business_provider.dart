// lib/providers/business_provider.dart
import 'package:flutter/material.dart';
import '../models/business_details.dart';
import 'storage_provider.dart';
import 'dart:convert';

class BusinessProvider with ChangeNotifier {
  BusinessDetails _details = BusinessDetails();
  static const String _businessKey = 'business_details';

  BusinessProvider() {
    _loadDetails();
  }

  BusinessDetails get details => _details;

  void updateDetails(BusinessDetails newDetails) {
    _details = newDetails;
    _saveDetails();
    notifyListeners();
  }

  Future<void> _saveDetails() async {
    try {
      String detailsString = jsonEncode(_details.toJson());
      await StorageProvider.saveString(_businessKey, detailsString);
    } catch (e) {
      print("Error saving business details: $e");
    }
  }

  Future<void> _loadDetails() async {
    try {
      String detailsString = StorageProvider.loadString(_businessKey);
      if (detailsString.isNotEmpty) {
        _details = BusinessDetails.fromJson(jsonDecode(detailsString));
      } else {
        _details = BusinessDetails();
      }
    } catch (e) {
      print("Error loading business details (corrupt data): $e");
      _details = BusinessDetails();
      await StorageProvider.saveString(_businessKey, "");
    }
    notifyListeners();
  }

  Future<void> restoreData(Map<String, dynamic> json) async {
    try {
      _details = BusinessDetails.fromJson(json);
      await _saveDetails();
      notifyListeners();
    } catch (e) {
      print("Error restoring business details: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _details = BusinessDetails(); // Default khali object
    await _saveDetails();
    notifyListeners();
  }
}
