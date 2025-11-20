// lib/providers/delivery_note_provider.dart
import 'package:flutter/material.dart';
import '../models/delivery_note.dart';
import 'storage_provider.dart';
import 'dart:convert';

class DeliveryNoteProvider with ChangeNotifier {
  List<DeliveryNote> _dnList = [];
  static const String _dnKey = 'delivery_note_list';

  DeliveryNoteProvider() {
    _loadDeliveryNotes();
  }

  List<DeliveryNote> get dnList => _dnList;

  Future<void> addDeliveryNote(DeliveryNote dn) async {
    _dnList.add(dn);
    await _saveDeliveryNotes();
    notifyListeners();
  }

  Future<void> updateDeliveryNote(String id, DeliveryNote newDN) async {
    final index = _dnList.indexWhere((dn) => dn.id == id);
    if (index != -1) {
      _dnList[index] = newDN;
      await _saveDeliveryNotes();
      notifyListeners();
    }
  }

  Future<void> deleteDeliveryNote(String id) async {
    _dnList.removeWhere((dn) => dn.id == id);
    await _saveDeliveryNotes();
    notifyListeners();
  }

  Future<void> _saveDeliveryNotes() async {
    try {
      List<String> dnJsonList = _dnList.map((dn) {
        return jsonEncode(dn.toJson());
      }).toList();
      await StorageProvider.saveStringList(_dnKey, dnJsonList);
    } catch (e) {
      print("Error saving delivery notes: $e");
    }
  }

  Future<void> _loadDeliveryNotes() async {
    try {
      List<String> dnJsonList = StorageProvider.loadStringList(_dnKey);
      _dnList = dnJsonList.map((dnString) {
        Map<String, dynamic> jsonMap = jsonDecode(dnString);
        return DeliveryNote.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading delivery notes (corrupt data): $e");
      _dnList = [];
      await StorageProvider.saveStringList(_dnKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _dnList = jsonData.map((data) => DeliveryNote.fromJson(data)).toList();
      await _saveDeliveryNotes();
      notifyListeners();
    } catch (e) {
      print("Error restoring delivery notes: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _dnList = []; // Khali list
    await _saveDeliveryNotes();
    notifyListeners();
  }
}
