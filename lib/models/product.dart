// lib/models/product.dart

class Product {
  final String name;
  final double price;
  final String uom; // Unit of Measure (e.g., kg, set, pcs)
  final double tax; // Tax percentage (e.g., 18 for 18%)
  final String hsn; // HSN Code
  final String description;

  Product({
    required this.name,
    required this.price,
    this.uom = 'pcs',
    this.tax = 0.0,
    this.hsn = '',
    this.description = '',
  });

  // Data ko Map (JSON jaisa) mein convert karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'uom': uom,
      'tax': tax,
      'hsn': hsn,
      'description': description,
    };
  }

  // Map (JSON jaisa) se wapas Product object bananay ke liye
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      name: json['name'] ?? '',
      price: (json['price'] ?? 0.0).toDouble(),
      uom: json['uom'] ?? 'pcs',
      tax: (json['tax'] ?? 0.0).toDouble(),
      hsn: json['hsn'] ?? '',
      description: json['description'] ?? '',
    );
  }
}
