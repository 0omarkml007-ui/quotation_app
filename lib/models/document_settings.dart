// lib/models/document_settings.dart

// Har document ki settings ke liye ek common class
class DocumentTypeSettings {
  String prefix;
  int startNumber;
  String taxDisplay; // "Per Item", "Total", "No"
  bool showHsn;
  bool showSignature;
  String topMessage;
  String bottomMessage;

  DocumentTypeSettings({
    required this.prefix,
    required this.startNumber,
    this.taxDisplay = "Per Item",
    this.showHsn = true,
    this.showSignature = true,
    this.topMessage = "",
    this.bottomMessage = "",
  });

  Map<String, dynamic> toJson() => {
        'prefix': prefix,
        'startNumber': startNumber,
        'taxDisplay': taxDisplay,
        'showHsn': showHsn,
        'showSignature': showSignature,
        'topMessage': topMessage,
        'bottomMessage': bottomMessage,
      };

  factory DocumentTypeSettings.fromJson(Map<String, dynamic> json) =>
      DocumentTypeSettings(
        prefix: json['prefix'],
        startNumber: json['startNumber'],
        taxDisplay: json['taxDisplay'] ?? "Per Item",
        showHsn: json['showHsn'] ?? true,
        showSignature: json['showSignature'] ?? true,
        topMessage: json['topMessage'] ?? "",
        bottomMessage: json['bottomMessage'] ?? "",
      );
}

// Mukammal Settings
class DocumentSettings {
  // --- 1. Date & Currency ---
  String currencySymbol;
  String dateFormat;

  // --- 2. Global Settings ---
  bool showPaymentDetails; // Bank Info Display

  // --- 3. Har Document Type ki Settings ---
  DocumentTypeSettings quotation;
  DocumentTypeSettings invoice;
  DocumentTypeSettings purchaseOrder;
  DocumentTypeSettings proformaInvoice;
  DocumentTypeSettings deliveryNote;
  DocumentTypeSettings receipt;

  DocumentSettings({
    this.currencySymbol = 'Rs.',
    this.dateFormat = 'dd/MM/yyyy',
    this.showPaymentDetails = true,

    // Har document ke liye default values
    DocumentTypeSettings? quotation,
    DocumentTypeSettings? invoice,
    DocumentTypeSettings? purchaseOrder,
    DocumentTypeSettings? proformaInvoice,
    DocumentTypeSettings? deliveryNote,
    DocumentTypeSettings? receipt,
  })  : quotation = quotation ??
            DocumentTypeSettings(
                prefix: 'Quote-',
                startNumber: 1,
                topMessage:
                    'Dear Sir/Mam,\nThank you for your valuable inquiry. We are pleased to quote as below:',
                bottomMessage:
                    'We hope you find our offer to suit your requirement.'),
        invoice =
            invoice ?? DocumentTypeSettings(prefix: 'INV-', startNumber: 1),
        purchaseOrder = purchaseOrder ??
            DocumentTypeSettings(prefix: 'PO-', startNumber: 1),
        proformaInvoice = proformaInvoice ??
            DocumentTypeSettings(prefix: 'PI-', startNumber: 1),
        deliveryNote = deliveryNote ??
            DocumentTypeSettings(
                prefix: 'DN-',
                startNumber: 1,
                showHsn: false,
                taxDisplay: 'No'),
        receipt = receipt ??
            DocumentTypeSettings(
                prefix: 'RPT-',
                startNumber: 1,
                showHsn: false,
                taxDisplay: 'No');

  // Data ko Map (JSON jaisa) mein convert karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'currencySymbol': currencySymbol,
      'dateFormat': dateFormat,
      'showPaymentDetails': showPaymentDetails,
      'quotation': quotation.toJson(),
      'invoice': invoice.toJson(),
      'purchaseOrder': purchaseOrder.toJson(),
      'proformaInvoice': proformaInvoice.toJson(),
      'deliveryNote': deliveryNote.toJson(),
      'receipt': receipt.toJson(),
    };
  }

  // Map (JSON jaisa) se wapas object bananay ke liye
  factory DocumentSettings.fromJson(Map<String, dynamic> json) {
    return DocumentSettings(
      currencySymbol: json['currencySymbol'] ?? 'Rs.',
      dateFormat: json['dateFormat'] ?? 'dd/MM/yyyy',
      showPaymentDetails: json['showPaymentDetails'] ?? true,
      quotation: json['quotation'] != null
          ? DocumentTypeSettings.fromJson(json['quotation'])
          : DocumentTypeSettings(
              prefix: 'Quote-',
              startNumber: 1,
              topMessage:
                  'Dear Sir/Mam,\nThank you for your valuable inquiry. We are pleased to quote as below:',
              bottomMessage:
                  'We hope you find our offer to suit your requirement.'),
      invoice: json['invoice'] != null
          ? DocumentTypeSettings.fromJson(json['invoice'])
          : DocumentTypeSettings(prefix: 'INV-', startNumber: 1),
      purchaseOrder: json['purchaseOrder'] != null
          ? DocumentTypeSettings.fromJson(json['purchaseOrder'])
          : DocumentTypeSettings(prefix: 'PO-', startNumber: 1),
      proformaInvoice: json['proformaInvoice'] != null
          ? DocumentTypeSettings.fromJson(json['proformaInvoice'])
          : DocumentTypeSettings(prefix: 'PI-', startNumber: 1),
      deliveryNote: json['deliveryNote'] != null
          ? DocumentTypeSettings.fromJson(json['deliveryNote'])
          : DocumentTypeSettings(
              prefix: 'DN-', startNumber: 1, showHsn: false, taxDisplay: 'No'),
      receipt: json['receipt'] != null
          ? DocumentTypeSettings.fromJson(json['receipt'])
          : DocumentTypeSettings(
              prefix: 'RPT-', startNumber: 1, showHsn: false, taxDisplay: 'No'),
    );
  }
}
