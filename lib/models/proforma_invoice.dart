// lib/models/proforma_invoice.dart
import 'client.dart';
import 'product.dart';
import 'term.dart';
import 'business_details.dart';
import 'other_charge.dart'; // <-- SIRF YEH LINE ADD HUI HAI

// 1. Item
class ProformaInvoiceItem {
  final Product product;
  final int quantity;
  final double price;
  final double tax;

  ProformaInvoiceItem({
    required this.product,
    required this.quantity,
    required this.price,
    required this.tax,
  });

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
      'price': price,
      'tax': tax,
    };
  }

  factory ProformaInvoiceItem.fromJson(Map<String, dynamic> json) {
    return ProformaInvoiceItem(
      product: Product.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
      price: (json['price'] ?? 0.0).toDouble(),
      tax: (json['tax'] ?? 0.0).toDouble(),
    );
  }
}

// 2. OtherCharge ki class yahan se hata di gayi hai

// 3. Mukammal Proforma Invoice
class ProformaInvoice {
  final String id;
  final Client client;
  final BusinessDetails business;
  final List<ProformaInvoiceItem> items;
  final List<OtherCharge> otherCharges;
  final List<Term> terms;
  final DateTime date;
  final double subtotal;
  final double totalTax;
  final double grandTotal;
  final String otherInfo;

  ProformaInvoice({
    required this.id,
    required this.client,
    required this.business,
    required this.items,
    required this.otherCharges,
    required this.terms,
    required this.date,
    required this.subtotal,
    required this.totalTax,
    required this.grandTotal,
    this.otherInfo = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client.toJson(),
      'business': business.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'otherCharges': otherCharges.map((charge) => charge.toJson()).toList(),
      'terms': terms.map((term) => term.toJson()).toList(),
      'date': date.toIso8601String(),
      'subtotal': subtotal,
      'totalTax': totalTax,
      'grandTotal': grandTotal,
      'otherInfo': otherInfo,
    };
  }

  factory ProformaInvoice.fromJson(Map<String, dynamic> json) {
    return ProformaInvoice(
      id: json['id'] ?? '',
      client: Client.fromJson(json['client']),
      business: BusinessDetails.fromJson(json['business']),
      items: (json['items'] as List<dynamic>)
          .map((item) => ProformaInvoiceItem.fromJson(item))
          .toList(),
      otherCharges: (json['otherCharges'] as List<dynamic>?)
              ?.map((charge) => OtherCharge.fromJson(charge))
              .toList() ??
          [],
      terms: (json['terms'] as List<dynamic>)
          .map((term) => Term.fromJson(term))
          .toList(),
      date: DateTime.parse(json['date']),
      subtotal: (json['subtotal'] ?? 0.0).toDouble(),
      totalTax: (json['totalTax'] ?? 0.0).toDouble(),
      grandTotal: (json['grandTotal'] ?? 0.0).toDouble(),
      otherInfo: json['otherInfo'] ?? '',
    );
  }
}
