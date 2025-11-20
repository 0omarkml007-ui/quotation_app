class PaymentReceiptModel {
  final String companyName;
  final String companyDetails; // Jaise 'Umar Mughal\n+92 320...'
  final String recipientName; // Jaise 'Dr Atique sab'
  final String receiptId; // Jaise 'RECEIPT-1'
  final String receiptDate; // Jaise '20/10/2025'

  final String paymentFor;
  final String paymentMethod;
  final String referenceNo;

  final String paidAmount; // Jaise 'Rs 5,000.00'
  final String amountInWords;
  final String authorizedFor; // Jaise 'For, NENO TECH'

  PaymentReceiptModel({
    required this.companyName,
    required this.companyDetails,
    required this.recipientName,
    required this.receiptId,
    required this.receiptDate,
    required this.paymentFor,
    required this.paymentMethod,
    required this.referenceNo,
    required this.paidAmount,
    required this.amountInWords,
    required this.authorizedFor,
  });
}
