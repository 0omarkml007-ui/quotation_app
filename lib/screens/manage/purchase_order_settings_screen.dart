// lib/screens/manage/purchase_order_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/document_settings_provider.dart';
import '../../models/document_settings.dart';

class PurchaseOrderSettingsScreen extends StatefulWidget {
  const PurchaseOrderSettingsScreen({super.key});

  @override
  State<PurchaseOrderSettingsScreen> createState() =>
      _PurchaseOrderSettingsScreenState();
}

class _PurchaseOrderSettingsScreenState
    extends State<PurchaseOrderSettingsScreen> {
  // Yeh poori app ki settings ko hold karega
  late DocumentSettings _allSettings;

  // Yeh sirf Purchase Order ki settings ko hold karega
  late DocumentTypeSettings _poSettings;

  // Controllers
  late TextEditingController _prefixController;
  late TextEditingController _startNumberController;
  late TextEditingController _topMessageController;
  late TextEditingController _bottomMessageController;

  @override
  void initState() {
    super.initState();
    // Provider se current settings load karein
    _allSettings =
        Provider.of<DocumentSettingsProvider>(context, listen: false).settings;

    // Purchase Order settings ki ek copy banayein
    _poSettings = DocumentTypeSettings.fromJson(_allSettings.purchaseOrder
        .toJson()); // <-- Sirf yeh line tabdeel hui hai

    // Controllers ko initial values dein
    _prefixController = TextEditingController(text: _poSettings.prefix);
    _startNumberController =
        TextEditingController(text: _poSettings.startNumber.toString());
    _topMessageController = TextEditingController(text: _poSettings.topMessage);
    _bottomMessageController =
        TextEditingController(text: _poSettings.bottomMessage);
  }

  @override
  void dispose() {
    // Controllers ko dispose karein
    _prefixController.dispose();
    _startNumberController.dispose();
    _topMessageController.dispose();
    _bottomMessageController.dispose();
    super.dispose();
  }

  // Settings ko save karne ka function
  void _saveSettings() {
    // Controllers se values wapas lein
    int startNumber = int.tryParse(_startNumberController.text) ?? 1;
    if (startNumber < 1) startNumber = 1;

    _poSettings.prefix = _prefixController.text;
    _poSettings.startNumber = startNumber;
    _poSettings.topMessage = _topMessageController.text;
    _poSettings.bottomMessage = _bottomMessageController.text;

    // Ab poori app settings mein Purchase Order ki settings ko update karein
    _allSettings.purchaseOrder =
        _poSettings; // <-- Sirf yeh line tabdeel hui hai

    // Provider ko call kar ke save karein
    Provider.of<DocumentSettingsProvider>(context, listen: false)
        .updateSettings(_allSettings);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
            'Purchase Order Settings Updated!'), // <-- Text tabdeel hua hai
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
        title:
            const Text('Purchase Order Settings'), // <-- Title tabdeel hua hai
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: _saveSettings,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: const Text(
            'Update',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- Number Prefix ---
          _buildTextField(
            controller: _prefixController,
            label: 'Number Prefix',
            icon: Icons.notes,
          ),
          const SizedBox(height: 16),

          // --- Serial Number ---
          _buildTextField(
            controller: _startNumberController,
            label: 'Start Serial Number',
            icon: Icons.format_list_numbered,
            keyboard: TextInputType.number,
          ),
          const SizedBox(height: 16),

          // --- TAX Display ---
          _buildDropdownField(
            label: 'TAX Display',
            icon: Icons.percent,
            value: _poSettings.taxDisplay,
            items: ['Per Item', 'Total', 'No'], // Options
            onChanged: (newValue) {
              setState(() {
                _poSettings.taxDisplay = newValue ?? 'Per Item';
              });
            },
          ),
          const SizedBox(height: 16),

          // --- Product HSN Display ---
          _buildSwitchField(
            label: 'Product HSN Display',
            icon: Icons.qr_code_scanner,
            value: _poSettings.showHsn,
            onChanged: (newValue) {
              setState(() {
                _poSettings.showHsn = newValue;
              });
            },
          ),
          const SizedBox(height: 16),

          // --- Top Message ---
          _buildTextField(
            controller: _topMessageController,
            label: 'P.O. Top Message', // <-- Text tabdeel hua hai
            icon: Icons.markunread_mailbox_outlined,
            maxLines: 4,
          ),
          const SizedBox(height: 16),

          // --- Bottom Message ---
          _buildTextField(
            controller: _bottomMessageController,
            label: 'P.O. Bottom Message', // <-- Text tabdeel hua hai
            icon: Icons.markunread_mailbox_outlined,
            maxLines: 4,
          ),
          const SizedBox(height: 16),

          // --- Bank Information Display ---
          _buildSwitchField(
            label: 'Bank Information Display',
            icon: Icons.account_balance,
            value: _allSettings.showPaymentDetails, // Yeh global setting hai
            onChanged: (newValue) {
              setState(() {
                _allSettings.showPaymentDetails = newValue;
              });
            },
          ),
          const SizedBox(height: 16),

          // --- Signature Display ---
          _buildSwitchField(
            label: 'Signature Display',
            icon: Icons.draw,
            value: _poSettings.showSignature,
            onChanged: (newValue) {
              setState(() {
                _poSettings.showSignature = newValue;
              });
            },
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets (UI ke liye) ---

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    TextInputType keyboard = TextInputType.text,
  }) {
    return Container(
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              maxLines: maxLines,
              keyboardType: keyboard,
              decoration: InputDecoration(
                labelText: label,
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdownField({
    required String label,
    required IconData icon,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(fontSize: 12, color: Colors.grey)),
                DropdownButton<String>(
                  value: value,
                  isExpanded: true,
                  underline: const SizedBox(), // Line hatane ke liye
                  onChanged: onChanged,
                  items: items.map<DropdownMenuItem<String>>((String val) {
                    return DropdownMenuItem<String>(
                      value: val,
                      child: Text(val, style: const TextStyle(fontSize: 16)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSwitchField({
    required String label,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey.shade600, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: Colors.black,
          ),
        ],
      ),
    );
  }
}
