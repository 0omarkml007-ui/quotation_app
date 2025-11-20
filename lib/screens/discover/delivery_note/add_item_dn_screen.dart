// lib/screens/discover/delivery_note/add_item_dn_screen.dart
import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/delivery_note.dart'; // DeliveryNoteItem ke liye

class AddItemDNScreen extends StatefulWidget {
  final Product? product;
  final DeliveryNoteItem? itemToEdit;

  const AddItemDNScreen({
    super.key,
    this.product,
    this.itemToEdit,
  }) : assert(product != null || itemToEdit != null);

  @override
  State<AddItemDNScreen> createState() => _AddItemDNScreenState();
}

class _AddItemDNScreenState extends State<AddItemDNScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _qtyController;
  late TextEditingController _descController;

  bool get isEditing => widget.itemToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      // Edit mode
      final item = widget.itemToEdit!;
      _qtyController = TextEditingController(text: item.quantity.toString());
      _descController = TextEditingController(text: item.product.description);
    } else {
      // Add mode
      final product = widget.product!;
      _qtyController = TextEditingController(text: '1');
      _descController = TextEditingController(text: product.description);
    }
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _descController.dispose();
    super.dispose();
  }

  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final int qty = int.tryParse(_qtyController.text) ?? 1;
      final String desc = _descController.text;

      final Product baseProduct =
          isEditing ? widget.itemToEdit!.product : widget.product!;

      // Naya product object banayein (updated description ke sath)
      final updatedProduct = Product(
        name: baseProduct.name,
        price: baseProduct.price, uom: baseProduct.uom,
        tax: baseProduct.tax, hsn: baseProduct.hsn,
        description: desc, // Description update karein
      );

      // Naya DeliveryNoteItem banayein
      final newItem = DeliveryNoteItem(
        product: updatedProduct,
        quantity: qty,
      );

      Navigator.pop(context, newItem);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String productName =
        isEditing ? widget.itemToEdit!.product.name : widget.product!.name;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Item' : 'Add Item'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16.0),
                children: [
                  // --- Product Field (Disabled) ---
                  _buildProductField(productName),
                  const SizedBox(height: 16),

                  // --- Quantity Field ---
                  TextFormField(
                    controller: _qtyController,
                    decoration: _buildInputDecoration(
                        labelText: 'Quantity', hintText: '1'),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Quantity is required';
                      }
                      if (int.tryParse(value) == null ||
                          int.parse(value) <= 0) {
                        return 'Must be > 0';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Description Field ---
                  TextFormField(
                    controller: _descController,
                    decoration: _buildInputDecoration(
                        labelText: 'Description', hintText: 'Add details...'),
                    maxLines: 4,
                  ),
                ],
              ),
            ),
          ),
          // --- Bottom Button ---
          _buildBottomButton(),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration(
      {required String labelText, String hintText = ''}) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  Widget _buildProductField(String productName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Product',
                  style: TextStyle(color: Colors.black54, fontSize: 12)),
              const SizedBox(height: 2),
              Text(productName,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w500)),
            ],
          ),
          Icon(Icons.arrow_forward_ios, color: Colors.grey.shade600, size: 18),
        ],
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: const EdgeInsets.all(16.0),
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _saveItem,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(
          isEditing ? 'Update Item' : 'Add To Delivery Note',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
