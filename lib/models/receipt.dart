// lib/models/receipt.dart
import 'client.dart';
import 'business_details.dart';

// Receipt model (bohot simple)
class Receipt {
  final String id;
  final Client client;
  final BusinessDetails business;
  final DateTime date;
  final double amount;
  final String paymentMethod; // e.g., "Cash", "Bank Transfer"
  final String notes; // e.g., "Payment against Invoice #123"

  Receipt({
    required this.id,
    required this.client,
    required this.business,
    required this.date,
    required this.amount,
    this.paymentMethod = 'Cash',
    this.notes = '',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'client': client.toJson(),
      'business': business.toJson(),
      'date': date.toIso8601String(),
      'amount': amount,
      'paymentMethod': paymentMethod,
      'notes': notes,
    };
  }

  factory Receipt.fromJson(Map<String, dynamic> json) {
    return Receipt(
      id: json['id'] ?? '',
      client: Client.fromJson(json['client']),
      business: BusinessDetails.fromJson(json['business']),
      date: DateTime.parse(json['date']),
      amount: (json['amount'] ?? 0.0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'Cash',
      notes: json['notes'] ?? '',
    );
  }
}
