class BusinessDetails {
  final String businessName;
  final String contactName;
  final String email;
  final String mobile;
  final String address1;
  final String address2;

  // --- NAYA FIELD (UI ke mutabiq) ---
  final String address3;
  // ----------------------------------

  final String otherInfo;
  final String taxLabel;
  final String taxNumber;
  final String businessCategory;

  // --- NAYE BANK FIELDS (UI ke mutabiq) ---
  final String bankAccountName;
  final String bankAccountNumber;
  final String bankName;
  // ----------------------------------------

  final String paymentDetails; // Yeh purani compatibility ke liye rakha hai

  final String? logoPath;
  final String? signaturePath;
  final String? headerImagePath;
  final String? footerImagePath;

  BusinessDetails({
    this.businessName = '',
    this.contactName = '',
    this.email = '',
    this.mobile = '',
    this.address1 = '',
    this.address2 = '',
    this.address3 = '', // Initialize
    this.otherInfo = '',
    this.taxLabel = '',
    this.taxNumber = '',
    this.businessCategory = '',
    this.bankAccountName = '', // Initialize
    this.bankAccountNumber = '', // Initialize
    this.bankName = '', // Initialize
    this.paymentDetails = '',
    this.logoPath,
    this.signaturePath,
    this.headerImagePath,
    this.footerImagePath,
  });

  // Data ko Map (JSON jaisa) mein convert karne ke liye
  Map<String, dynamic> toJson() {
    return {
      'businessName': businessName,
      'contactName': contactName,
      'email': email,
      'mobile': mobile,
      'address1': address1,
      'address2': address2,
      'address3': address3, // Save
      'otherInfo': otherInfo,
      'taxLabel': taxLabel,
      'taxNumber': taxNumber,
      'businessCategory': businessCategory,
      'bankAccountName': bankAccountName, // Save
      'bankAccountNumber': bankAccountNumber, // Save
      'bankName': bankName, // Save
      'paymentDetails': paymentDetails,
      'logoPath': logoPath,
      'signaturePath': signaturePath,
      'headerImagePath': headerImagePath,
      'footerImagePath': footerImagePath,
    };
  }

  // Map (JSON jaisa) se wapas BusinessDetails object bananay ke liye
  factory BusinessDetails.fromJson(Map<String, dynamic> json) {
    return BusinessDetails(
      businessName: json['businessName'] ?? '',
      contactName: json['contactName'] ?? '',
      email: json['email'] ?? '',
      mobile: json['mobile'] ?? '',
      address1: json['address1'] ?? '',
      address2: json['address2'] ?? '',
      address3: json['address3'] ?? '', // Load
      otherInfo: json['otherInfo'] ?? '',
      taxLabel: json['taxLabel'] ?? '',
      taxNumber: json['taxNumber'] ?? '',
      businessCategory: json['businessCategory'] ?? '',
      bankAccountName: json['bankAccountName'] ?? '', // Load
      bankAccountNumber: json['bankAccountNumber'] ?? '', // Load
      bankName: json['bankName'] ?? '', // Load
      paymentDetails: json['paymentDetails'] ?? '',
      logoPath: json['logoPath'],
      signaturePath: json['signaturePath'],
      headerImagePath: json['headerImagePath'],
      footerImagePath: json['footerImagePath'],
    );
  }
}
