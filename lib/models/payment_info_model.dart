// File: lib/models/payment_info_model.dart

class PaymentInfoModel {
  final String paymentMode;
  final String referenceNo;
  final String totalPaid;
  final String paymentFor;

  PaymentInfoModel({
    required this.paymentMode,
    required this.referenceNo,
    required this.totalPaid,
    required this.paymentFor,
  });
}
