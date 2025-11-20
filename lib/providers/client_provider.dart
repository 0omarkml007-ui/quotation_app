// lib/providers/client_provider.dart
import 'package:flutter/material.dart';
import '../models/client.dart';
import 'storage_provider.dart';
import 'dart:convert';

class ClientProvider with ChangeNotifier {
  List<Client> _clientList = [];
  static const String _clientKey = 'client_list';

  ClientProvider() {
    _loadClients();
  }

  List<Client> get customerList => _clientList;

  void addClient(Client client) {
    _clientList.add(client);
    _saveClients();
    notifyListeners();
  }

  void updateClient(int index, Client newClient) {
    if (index >= 0 && index < _clientList.length) {
      _clientList[index] = newClient;
      _saveClients();
      notifyListeners();
    }
  }

  void deleteClient(int index) {
    if (index >= 0 && index < _clientList.length) {
      _clientList.removeAt(index);
      _saveClients();
      notifyListeners();
    }
  }

  Future<void> _saveClients() async {
    try {
      List<String> clientsJsonList = _clientList.map((client) {
        return jsonEncode(client.toJson());
      }).toList();
      await StorageProvider.saveStringList(_clientKey, clientsJsonList);
    } catch (e) {
      print("Error saving clients: $e");
    }
  }

  Future<void> _loadClients() async {
    try {
      List<String> clientsJsonList = StorageProvider.loadStringList(_clientKey);
      _clientList = clientsJsonList.map((clientString) {
        Map<String, dynamic> jsonMap = jsonDecode(clientString);
        return Client.fromJson(jsonMap);
      }).toList();
    } catch (e) {
      print("Error loading clients (corrupt data): $e");
      _clientList = [];
      await StorageProvider.saveStringList(_clientKey, []);
    }
    notifyListeners();
  }

  Future<void> restoreData(List<dynamic> jsonData) async {
    try {
      _clientList = jsonData.map((data) => Client.fromJson(data)).toList();
      await _saveClients();
      notifyListeners();
    } catch (e) {
      print("Error restoring clients: $e");
    }
  }

  // --- YEH NAYA FUNCTION HAI ---
  Future<void> clearAllData() async {
    _clientList = []; // Khali list
    await _saveClients();
    notifyListeners();
  }
}
