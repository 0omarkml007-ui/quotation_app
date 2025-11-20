// lib/screens/manage/date_currency_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/document_settings_provider.dart';
import '../../models/document_settings.dart';

class DateCurrencySettingsScreen extends StatefulWidget {
  const DateCurrencySettingsScreen({super.key});

  @override
  State<DateCurrencySettingsScreen> createState() =>
      _DateCurrencySettingsScreenState();
}

class _DateCurrencySettingsScreenState
    extends State<DateCurrencySettingsScreen> {
  late TextEditingController _currencyController;
  late String _selectedDateFormat;

  final List<String> _dateFormats = [
    'dd/MM/yyyy', // 09/11/2025
    'MM/dd/yyyy', // 11/09/2025
    'dd-MMM-yyyy', // 09-Nov-2025
    'dd MMM, yyyy', // 09 Nov, 2025
  ];

  @override
  void initState() {
    super.initState();
    final settings =
        Provider.of<DocumentSettingsProvider>(context, listen: false).settings;
    _currencyController = TextEditingController(text: settings.currencySymbol);
    _selectedDateFormat = settings.dateFormat;

    // Agar saved format list mein nahi hai, to usay add kar dein
    if (!_dateFormats.contains(_selectedDateFormat)) {
      _dateFormats.add(_selectedDateFormat);
    }
  }

  @override
  void dispose() {
    _currencyController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final newSymbol = _currencyController.text.trim();
    if (newSymbol.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Currency Symbol cannot be empty.')),
      );
      return;
    }

    final newSettings = DocumentSettings(
      currencySymbol: newSymbol,
      dateFormat: _selectedDateFormat,
    );

    Provider.of<DocumentSettingsProvider>(context, listen: false)
        .updateSettings(newSettings);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Settings Updated!'),
        backgroundColor: Colors.black,
      ),
    );
    Navigator.pop(context); // Screen band karein
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Date & Currency'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _saveSettings,
            child: const Text(
              'SAVE',
              style: TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Section 1: Currency ---
          _buildSectionHeader('Currency'),
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: TextFormField(
              controller: _currencyController,
              decoration: const InputDecoration(
                labelText: 'Currency Symbol',
                hintText: 'e.g. Rs. or \$',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // --- Section 2: Date Format ---
          _buildSectionHeader('Date Format'),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              // Har format ke liye Radio button banayein
              children: _dateFormats.map((format) {
                return RadioListTile<String>(
                  title: Text(format),
                  value: format,
                  groupValue: _selectedDateFormat,
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() {
                        _selectedDateFormat = value;
                      });
                    }
                  },
                  activeColor: Colors.black,
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }
}
