import 'package:flutter/material.dart';
import '../../../models/product.dart';
import '../../../models/quotation.dart'; // QuotationItem ke liye

class AddItemScreen extends StatefulWidget {
  // --- YAHAN TABDEELI KI GAI HAI ---
  final Product? product; // Naya product add karne ke liye
  final QuotationItem? itemToEdit; // Purana item edit karne ke liye

  const AddItemScreen({
    super.key,
    this.product,
    this.itemToEdit,
  }) : assert(product != null ||
            itemToEdit != null); // Dono mein se ek zaroori hai
  // --- YAHAN TAK ---

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _qtyController;
  late TextEditingController _priceController;
  late TextEditingController _taxController;
  late TextEditingController _descController;

  // --- NAYI LINE ---
  bool get isEditing =>
      widget.itemToEdit != null; // Check if we are in edit mode

  @override
  void initState() {
    super.initState();

    // --- YAHAN TABDEELI KI GAI HAI ---
    if (isEditing) {
      // Edit mode: Purana data load karein
      final item = widget.itemToEdit!;
      _qtyController = TextEditingController(text: item.quantity.toString());
      _priceController = TextEditingController(text: item.price.toString());
      _taxController = TextEditingController(text: item.tax.toString());
      _descController = TextEditingController(text: item.product.description);
    } else {
      // Add mode: Naya data load karein
      final product = widget.product!;
      _qtyController = TextEditingController(text: '1');
      _priceController = TextEditingController(text: product.price.toString());
      _taxController = TextEditingController(text: product.tax.toString());
      _descController = TextEditingController(text: product.description);
    }
    // --- YAHAN TAK ---
  }

  @override
  void dispose() {
    _qtyController.dispose();
    _priceController.dispose();
    _taxController.dispose();
    _descController.dispose();
    super.dispose();
  }

  // Jab "Add To Quotation" button dabayein
  void _saveItem() {
    if (_formKey.currentState!.validate()) {
      final int qty = int.tryParse(_qtyController.text) ?? 1;
      final double price = double.tryParse(_priceController.text) ?? 0.0;
      final double tax = double.tryParse(_taxController.text) ?? 0.0;
      final String desc = _descController.text;

      // Product object ko hasil karein (chahe naya ho ya purana)
      final Product baseProduct =
          isEditing ? widget.itemToEdit!.product : widget.product!;

      // Naya product object banayein (updated description ke sath)
      final updatedProduct = Product(
        name: baseProduct.name,
        price: baseProduct.price, // Base price wahi rakhein
        uom: baseProduct.uom,
        tax: baseProduct.tax, // Base tax wahi rakhein
        hsn: baseProduct.hsn,
        description: desc, // Description update karein
      );

      // Naya QuotationItem banayein
      final newItem = QuotationItem(
        product: updatedProduct,
        quantity: qty,
        price: price, // Yeh price quotation item ke liye hai
        tax: tax, // Yeh tax quotation item ke liye hai
      );

      // Item ko wapas 'Make Quotation' screen par bhejein
      Navigator.pop(context, newItem);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Product ka naam hasil karein
    final String productName =
        isEditing ? widget.itemToEdit!.product.name : widget.product!.name;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        // --- YAHAN TABDEELI KI GAI HAI ---
        title: Text(
            isEditing ? 'Edit Quotation Product' : 'Add Quotation Product'),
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
                  _buildProductField(productName), // Naam yahan se pass karein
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

                  // --- Price Field ---
                  TextFormField(
                    controller: _priceController,
                    decoration: _buildInputDecoration(
                        labelText: 'Price', hintText: '0.00'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Price is required';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid number';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // --- Tax Field ---
                  TextFormField(
                    controller: _taxController,
                    decoration: _buildInputDecoration(
                        labelText: 'TAX (IN %)',
                        hintText: '0.0',
                        suffixText: '%'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Tax is required (use 0)';
                      }
                      if (double.tryParse(value) == null) {
                        return 'Invalid number';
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

  // Helper: Input field ka design
  InputDecoration _buildInputDecoration(
      {required String labelText, String hintText = '', String? suffixText}) {
    return InputDecoration(
      labelText: labelText,
      hintText: hintText,
      suffixText: suffixText,
      filled: true,
      fillColor: Colors.grey.shade100,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );
  }

  // Helper: Product field ka design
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

  // Helper: Neechay wala button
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
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        // --- YAHAN TABDEELI KI GAI HAI ---
        child: Text(
          isEditing
              ? 'Update Quotation Item'
              : 'Add To Quotation', // Text badlay ga
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
