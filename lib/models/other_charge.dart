// lib/models/other_charge.dart
class OtherCharge {
  final String description;
  final double amount;

  OtherCharge({required this.description, required this.amount});

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'amount': amount,
    };
  }

  factory OtherCharge.fromJson(Map<String, dynamic> json) {
    return OtherCharge(
      description: json['description'] ?? '',
      amount: (json['amount'] ?? 0.0).toDouble(),
    );
  }
}
