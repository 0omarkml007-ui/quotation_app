import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';

class AddProductScreen extends StatefulWidget {
  final Product? productToEdit;
  final int? editIndex;

  const AddProductScreen({
    super.key,
    this.productToEdit,
    this.editIndex,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  // Controllers
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _uomController =
      TextEditingController(); // Default empty to match placeholder
  final _taxController = TextEditingController();
  final _hsnController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool get isEditing => widget.productToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final product = widget.productToEdit!;
      _nameController.text = product.name;
      _priceController.text = product.price.toString();
      _uomController.text = product.uom;
      _taxController.text = product.tax.toString();
      _hsnController.text = product.hsn;
      _descriptionController.text = product.description;
    }
  }

  // Save/Update function
  void _saveOrUpdateProduct() {
    if (_formKey.currentState!.validate()) {
      final double price = double.tryParse(_priceController.text) ?? 0.0;
      final double tax = double.tryParse(_taxController.text) ?? 0.0;
      final String uom =
          _uomController.text.isEmpty ? 'pcs' : _uomController.text;

      final newProduct = Product(
        name: _nameController.text,
        price: price,
        uom: uom,
        tax: tax,
        hsn: _hsnController.text,
        description: _descriptionController.text,
      );

      if (isEditing) {
        Provider.of<ProductProvider>(context, listen: false)
            .updateProduct(widget.editIndex!, newProduct);
      } else {
        Provider.of<ProductProvider>(context, listen: false)
            .addProduct(newProduct);
      }

      Navigator.pop(context, newProduct); // Product wapis bhejein
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _uomController.dispose();
    _taxController.dispose();
    _hsnController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Background White

      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product'),
        backgroundColor: const Color(0xFF212121), // Black Header
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: Container(
        color: Colors.white,
        height: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                // Product Name
                _buildTextField(
                  controller: _nameController,
                  labelText: 'Product Name',
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Price
                _buildTextField(
                  controller: _priceController,
                  labelText: 'Price',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a price';
                    }
                    if (double.tryParse(value) == null) {
                      return 'Invalid number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Unit of Measure
                _buildTextField(
                  controller: _uomController,
                  labelText: 'Unit Of Measure(SET, KG etc.)',
                ),
                const SizedBox(height: 16),

                // TAX
                _buildTextField(
                  controller: _taxController,
                  labelText: 'TAX',
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  suffixText: '%', // Right side pe % sign
                ),
                const SizedBox(height: 16),

                // Description (Bara Box)
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5F5F5), // Light Grey
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextFormField(
                    controller: _descriptionController,
                    maxLines: 4, // Bara box
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      contentPadding: EdgeInsets.all(16),
                      border: InputBorder.none, // No border lines
                      labelStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // HSN
                _buildTextField(
                  controller: _hsnController,
                  labelText: 'HSN',
                  keyboardType: TextInputType.number,
                ),

                const SizedBox(height: 100), // Bottom padding
              ],
            ),
          ),
        ),
      ),

      // Bottom Black Button
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: _saveOrUpdateProduct,
          child: Text(isEditing ? 'Update' : 'Add'),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF212121), // Black Button
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  // --- Helper Widget for Text Fields (Pic Jaisa Design) ---
  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    String? suffixText,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF5F5F5), // Light Grey Fill (Image jaisa)
        borderRadius: BorderRadius.circular(12), // Rounded corners
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none, // Remove underline
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixText: suffixText,
          suffixStyle: const TextStyle(fontSize: 16, color: Colors.black),
        ),
      ),
    );
  }
}
