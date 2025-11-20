// lib/models/delivery_note.dart
import 'client.dart';
import 'product.dart';
import 'term.dart';
import 'business_details.dart';

// 1. Item (Sirf product aur quantity, price nahi)
class DeliveryNoteItem {
  final Product product;
  final int quantity;

  DeliveryNoteItem({
    required this.product,
    required this.quantity,
  });

  Map<String, dynamic> toJson() {
    return {
      'product': product.toJson(),
      'quantity': quantity,
    };
  }

  factory DeliveryNoteItem.fromJson(Map<String, dynamic> json) {
    return DeliveryNoteItem(
      product: Product.fromJson(json['product']),
      quantity: json['quantity'] ?? 1,
    );
  }
}

// 2. Mukammal Delivery Note (Is mein totals nahi hain)
class DeliveryNote {
  final String id;
  final Client client;
  final BusinessDetails business;
  final List<DeliveryNoteItem> items;
  final List<Term> terms;
  final DateTime date;
  final String otherInfo; // e.g., "Received by", "Vehicle No."

  DeliveryNote({
    required this.id,
    required this.client,
    required this.business,
    required this.items,
    required this.terms,
    required this.date,
    this.otherInfo = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client.toJson(),
      'business': business.toJson(),
      'items': items.map((item) => item.toJson()).toList(),
      'terms': terms.map((term) => term.toJson()).toList(),
      'date': date.toIso8601String(),
      'otherInfo': otherInfo,
    };
  }

  factory DeliveryNote.fromJson(Map<String, dynamic> json) {
    return DeliveryNote(
      id: json['id'] ?? '',
      client: Client.fromJson(json['client']),
      business: BusinessDetails.fromJson(json['business']),
      items: (json['items'] as List<dynamic>)
          .map((item) => DeliveryNoteItem.fromJson(item))
          .toList(),
      terms: (json['terms'] as List<dynamic>)
          .map((term) => Term.fromJson(term))
          .toList(),
      date: DateTime.parse(json['date']),
      otherInfo: json['otherInfo'] ?? '',
    );
  }
}
