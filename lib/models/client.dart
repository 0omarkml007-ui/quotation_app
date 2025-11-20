// lib/models/client.dart

class Client {
  final String name;
  final String mobile;
  final String companyName;
  final String email;
  final String billingAddress;
  final String shippingAddress;
  final String otherInfo;

  Client({
    required this.name,
    required this.mobile,
    this.companyName = '',
    this.email = '',
    this.billingAddress = '',
    this.shippingAddress = '',
    this.otherInfo = '',
  });

  // Data ko Map (JSON jaisa) mein convert karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'mobile': mobile,
      'companyName': companyName,
      'email': email,
      'billingAddress': billingAddress,
      'shippingAddress': shippingAddress,
      'otherInfo': otherInfo,
    };
  }

  // Map (JSON jaisa) se wapas Client object bananay ke liye
  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      name: json['name'] ?? '',
      mobile: json['mobile'] ?? '',
      companyName: json['companyName'] ?? '',
      email: json['email'] ?? '',
      billingAddress: json['billingAddress'] ?? '',
      shippingAddress: json['shippingAddress'] ?? '',
      otherInfo: json['otherInfo'] ?? '',
    );
  }
}
