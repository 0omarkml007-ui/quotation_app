import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:number_to_words_english/number_to_words_english.dart';
import 'package:printing/printing.dart';
import 'dart:io'; // <-- Signature ke liye zaroori hai
import 'dart:typed_data';
import 'package:provider/provider.dart';

// --- IMPORTS (Aapke project ke mutabiq) ---
import 'package:quotation_app1/models/receipt.dart';
import 'package:quotation_app1/models/business_details.dart';
import 'package:quotation_app1/utils/pdf_generator_receipt.dart';
import 'package:quotation_app1/screens/discover/receipt/make_receipt_screen.dart'; // Edit ke liye
import 'package:quotation_app1/providers/receipt_provider.dart'; // Delete ke liye
import 'package:quotation_app1/providers/document_settings_provider.dart'; // Duplicate ke liye
// ---
import 'package:pdf/pdf.dart'; // A4 size ke liye

class ReceiptViewScreen extends StatefulWidget {
  // <-- STATEFUL MEIN BADAL GAYA
  final Receipt receipt;

  const ReceiptViewScreen({super.key, required this.receipt});

  @override
  State<ReceiptViewScreen> createState() => _ReceiptViewScreenState();
}

class _ReceiptViewScreenState extends State<ReceiptViewScreen> {
  // PDF Share Function
  Future<void> _sharePdf(BuildContext context) async {
    try {
      final Uint8List pdfBytes =
          await PdfGeneratorReceipt.generate(widget.receipt); // widget.receipt

      final String safeFileName = widget.receipt.id.length <= 8
          ? widget.receipt.id
          : widget.receipt.id.substring(0, 8);

      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'receipt_$safeFileName.pdf',
      );
    } catch (e) {
      print("PDF Share Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing PDF: $e')),
      );
    }
  }

  // --- NAYE FUNCTIONS (INVOICE SE LIYE GAYE) ---

  // 1. Edit
  void _editReceipt(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakeReceiptScreen(
            receiptToEdit: widget.receipt), // MakeReceiptScreen
      ),
    );
  }

  // 2. Duplicate
  Future<void> _duplicateReceipt(BuildContext context) async {
    final settingsProv =
        Provider.of<DocumentSettingsProvider>(context, listen: false);
    final settings = settingsProv.settings;

    // Naya ID banayein
    final prefix = settings.receipt.prefix;
    final nextNumber = settings.receipt.startNumber;
    final String formattedNumber = nextNumber.toString().padLeft(3, '0');
    final newId = '$prefix$formattedNumber';

    final newReceipt = Receipt(
      id: newId,
      client: widget.receipt.client,
      business: widget.receipt.business,
      date: DateTime.now(),
      amount: widget.receipt.amount,
      paymentMethod: widget.receipt.paymentMethod,
      notes: widget.receipt.notes,
    );

    await Provider.of<ReceiptProvider>(context, listen: false)
        .addReceipt(newReceipt);

    settings.receipt.startNumber = nextNumber + 1;
    await settingsProv.updateSettings(settings);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Receipt duplicated as $newId')),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ReceiptViewScreen(receipt: newReceipt),
      ),
    );
  }

  // 3. Delete
  Future<void> _deleteReceipt(BuildContext context) async {
    final bool confirmed = await _showConfirmationDialog(
      'Confirm Delete',
      'Are you sure you want to delete this receipt?',
    );
    if (!confirmed) return;

    try {
      await Provider.of<ReceiptProvider>(context, listen: false)
          .deleteReceipt(widget.receipt.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Receipt Deleted')),
      );

      if (mounted) {
        Navigator.pop(context); // Screen band kar dein
      }
    } catch (e) {
      _showErrorDialog('Error deleting: $e');
    }
  }

  // 4. More Options
  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title:
                    const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteReceipt(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }
  // ---

  @override
  Widget build(BuildContext context) {
    // A4 page ki width
    final double a4Width = PdfPageFormat.a4.width;
    // Screen ki width
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      // Background ko dark gray karein (PDF viewer jaisa)
      backgroundColor: Colors.grey[400],

      appBar: AppBar(
        title: const Text("Receipt Detail"),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined), // Icon badal diya
            onPressed: () => _sharePdf(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        // Page ko center main rakhne ke liye padding
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        child: Center(
          child: Container(
            // --- YEH HAI AAPKA A4 PAGE (FIXED WIDE CANVAS) ---
            width: screenWidth > (a4Width + 40) ? a4Width : screenWidth * 0.95,
            decoration: BoxDecoration(color: Colors.white, boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ]),
            // ---
            child: Padding(
              padding: const EdgeInsets.all(32.0), // PDF jaisa margin
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header (Neno Tech) aur (Receipt Title)
                  _buildHeader(widget.receipt.business),

                  const Divider(thickness: 1, color: Colors.black),
                  const SizedBox(height: 8),

                  // 2. TO: (Left) aur Receipt Info (Right)
                  _buildToAndInfo(widget.receipt),

                  const SizedBox(height: 20),

                  // 3. Payment Details Table
                  _buildPaymentDetailsTable(widget.receipt),

                  const SizedBox(height: 20),

                  // 4. Amount (Left) aur Signature (Right)
                  _buildFooter(widget.receipt),
                ],
              ),
            ),
          ),
        ),
      ),
      // --- Niche wala Bottom Bar (Aapki image jaisa) ---
      bottomNavigationBar: _buildBottomBar(context),
    );
  }

  // --- Helper Widgets (PDF jaisay Font Size) ---

  // 1. Header (Fixed)
  Widget _buildHeader(BusinessDetails business) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              business.businessName.isNotEmpty
                  ? business.businessName
                  : "Neno Tech",
              style: const TextStyle(
                fontSize: 22, // PDF size
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              business.contactName.isNotEmpty
                  ? business.contactName
                  : "Omar Mughal",
              style: const TextStyle(fontSize: 12), // PDF size
            ),
            const SizedBox(height: 4),
            Text(
              business.mobile.isNotEmpty
                  ? "${business.mobile} | ${business.email}"
                  : "03316921884 | mughal884@gmail.com",
              style:
                  TextStyle(fontSize: 12, color: Colors.grey[700]), // PDF size
            ),
          ],
        ),
        Text(
          "Receipt",
          style: TextStyle(
            fontSize: 26, // PDF size
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  // 2. TO: aur Receipt Info (Fixed)
  Widget _buildToAndInfo(Receipt receipt) {
    final String shortId = receipt.id.length <= 8
        ? receipt.id.toUpperCase()
        : receipt.id.substring(0, 8).toUpperCase();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "TO:",
                style: TextStyle(
                    color: Colors.grey[600], fontSize: 11), // PDF size
              ),
              Text(
                receipt.client.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14, // PDF size
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Column(
            children: [
              _buildInfoRow("Receipt#:", shortId),
              const SizedBox(height: 4),
              _buildInfoRow("Receipt Date:",
                  DateFormat('dd/MM/yyyy').format(receipt.date)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title,
            style: const TextStyle(
                fontWeight: FontWeight.bold, fontSize: 12)), // PDF size
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(fontSize: 12), // PDF size
            textAlign: TextAlign.right,
            softWrap: true,
          ),
        ),
      ],
    );
  }

  // 3. Payment Details Table
  Widget _buildPaymentDetailsTable(Receipt receipt) {
    final String shortId = receipt.id.length <= 8
        ? receipt.id.toUpperCase()
        : receipt.id.substring(0, 8).toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          "Payment Details",
          style:
              TextStyle(fontSize: 14, fontWeight: FontWeight.bold), // PDF size
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: Colors.black, width: 1.5),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Table(
            border: TableBorder(
              horizontalInside:
                  BorderSide(color: Colors.grey.shade400, width: 1),
            ),
            columnWidths: const {
              0: FlexColumnWidth(1),
              1: FlexColumnWidth(2),
            },
            children: [
              _buildTableRow("Payment For",
                  receipt.notes.isNotEmpty ? receipt.notes : "N/A"),
              _buildTableRow("Payment Method", receipt.paymentMethod),
              _buildTableRow("Reference #", shortId),
            ],
          ),
        ),
      ],
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(label,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 12)), // PDF size
        ),
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: Text(value, style: const TextStyle(fontSize: 12)), // PDF size
        ),
      ],
    );
  }

  // --- YEH FUNCTION MUKAMMAL THEEK HO GAYA HAI (Signature Fix) ---
  Widget _buildFooter(Receipt receipt) {
    // Signature ka path business info se lein
    final signaturePath = receipt.business.signaturePath;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Left: Amount
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                color: Colors.grey[200],
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween, // Overflow fix
                  children: [
                    const Text(
                      "Paid Amount",
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold), // PDF size
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        "Rs ${receipt.amount.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontSize: 16, // PDF size
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Amount in Words",
                style: TextStyle(
                    color: Colors.grey[600], fontSize: 11), // PDF size
              ),
              Text(
                _getAmountInWords(receipt.amount), // Sahi package
                style: const TextStyle(
                  fontSize: 13, // PDF size
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 20),
        // Right: Signature
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center, // Center main
            children: [
              const SizedBox(height: 40),
              Text(
                "For, ${receipt.business.businessName.isNotEmpty ? receipt.business.businessName : "NENO TECH"}",
                style: const TextStyle(fontSize: 12), // PDF size
              ),
              const SizedBox(height: 8),

              // --- YEH NAYI LOGIC HAI ---
              // Agar signature mojood hai, to image dikhao
              (signaturePath != null &&
                      signaturePath.isNotEmpty &&
                      File(signaturePath).existsSync())
                  ? Image.file(
                      File(signaturePath),
                      height: 32, // Choti height
                      fit: BoxFit.contain,
                    )
                  : const SizedBox(height: 32), // Agar image nahi to khali jagah
              // ---

              Container(height: 1, width: 130, color: Colors.black), // Line
              const SizedBox(height: 4),
              const Text(
                "AUTHORIZED SIGNATURE",
                style: TextStyle(fontSize: 11), // PDF size
              ),
            ],
          ),
        ),
      ],
    );
  }
  // ---

  // --- YEH FUNCTIONS WAPIS ADD KIYE HAIN ---
  // --- Bottom Bar ---
  Widget _buildBottomBar(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      elevation: 4,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildBottomBarButton(context, Icons.copy_outlined, "Duplicate", () {
            _duplicateReceipt(context);
          }),
          _buildBottomBarButton(context, Icons.edit_outlined, "Edit", () {
            _editReceipt(context);
          }),
          _buildBottomBarButton(context, Icons.share_outlined, "Share", () {
            _sharePdf(context);
          }),
          _buildBottomBarButton(context, Icons.more_horiz_outlined, "More", () {
            _showMoreOptions(context);
          }),
        ],
      ),
    );
  }

  Widget _buildBottomBarButton(BuildContext context, IconData icon,
      String label, VoidCallback onPressed) {
    final color = Theme.of(context).primaryColor;
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 10.0),
        child: Column(
          mainAxisSize: MainAxisSize.min, // Overflow fix
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 2),
            Text(label, style: TextStyle(color: color, fontSize: 12)),
          ],
        ),
      ),
    );
  }
  // ---

  // Sahi Amount in Words function
  String _getAmountInWords(double amount) {
    try {
      int amountInt = amount.toInt();
      String words = NumberToWordsEnglish.convert(amountInt);
      String capitalizedWords =
          "${words[0].toUpperCase()}${words.substring(1)}";
      return "$capitalizedWords Rupees Only";
    } catch (e) {
      return "In Words: ${amount.toInt()} Rupees Only";
    }
  }

  // --- NAYE HELPER DIALOGS (QUOTATION SE LIYE GAYE) ---
  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
              child: const Text('OK'), onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  Future<bool> _showConfirmationDialog(String title, String message) async {
    if (!mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          TextButton(
            child: const Text('Confirm', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
