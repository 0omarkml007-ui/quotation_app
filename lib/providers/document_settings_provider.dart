// lib/providers/document_settings_provider.dart
import 'package:flutter/material.dart';
import '../models/document_settings.dart'; // Naya updated model
import 'storage_provider.dart';
import 'dart:convert';

class DocumentSettingsProvider with ChangeNotifier {
  DocumentSettings _settings = DocumentSettings();

  // Storage key
  static const String _settingsKey = 'document_settings';

  DocumentSettingsProvider() {
    // Shuru hotay hi purana data load karein
    _loadSettings();
  }

  DocumentSettings get settings => _settings;

  // Nayi settings ko save ya update karne ke liye
  Future<void> updateSettings(DocumentSettings newSettings) async {
    _settings = newSettings;
    await _saveSettings();
    notifyListeners();
  }

  Future<void> _saveSettings() async {
    try {
      // Naya model (jis mein sab kuch hai) save hojaye ga
      String settingsString = jsonEncode(_settings.toJson());
      await StorageProvider.saveString(_settingsKey, settingsString);
    } catch (e) {
      print("Error saving document settings: $e");
    }
  }

  Future<void> _loadSettings() async {
    try {
      String settingsString = StorageProvider.loadString(_settingsKey);
      if (settingsString.isNotEmpty) {
        // Naya model load hojaye ga
        _settings = DocumentSettings.fromJson(jsonDecode(settingsString));
      } else {
        _settings = DocumentSettings(); // Default
      }
    } catch (e) {
      print("Error loading document settings (corrupt data): $e");
      _settings = DocumentSettings();
      await StorageProvider.saveString(_settingsKey, "");
    }
    notifyListeners();
  }

  // Backup/Restore ke liye function
  Future<void> restoreData(Map<String, dynamic> json) async {
    try {
      // Naya model restore hojaye ga
      _settings = DocumentSettings.fromJson(json);
      await _saveSettings();
      notifyListeners();
    } catch (e) {
      print("Error restoring document settings: $e");
    }
  }

  // Clear data ke liye function
  Future<void> clearAllData() async {
    // Naye model ki default values par reset karein
    _settings = DocumentSettings();
    await _saveSettings();
    notifyListeners();
  }
}
