// File: lib/utils/pdf_generator_receipt.dart (SAHI CODE)
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

// Models ko import karein
import '../models/business_details.dart';
import '../models/receipt.dart';

// Naya package
import 'package:number_to_words_english/number_to_words_english.dart';

class PdfGeneratorReceipt {
  static Future<Uint8List> generate(Receipt receipt) async {
    final pdf = pw.Document();
    final business = receipt.business; // Zaroori

    // --- YEH NAYI LOGIC HAI (Signature Load Karna) ---
    pw.MemoryImage? signatureImage;
    if (business.signaturePath != null && business.signaturePath!.isNotEmpty) {
      final file = File(business.signaturePath!);
      if (await file.exists()) {
        // Check karein file mojood hai
        final signatureBytes = await file.readAsBytes();
        signatureImage = pw.MemoryImage(signatureBytes);
      }
    }
    // ---

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              _buildHeader(receipt.business),
              pw.Divider(thickness: 1, color: PdfColors.black),
              pw.SizedBox(height: 8),
              _buildToAndInfo(receipt),
              pw.SizedBox(height: 20),
              _buildPaymentDetailsTable(receipt),
              pw.SizedBox(height: 20),

              // --- YEH FOOTER UPDATE HO GAYA HAI ---
              _buildFooter(
                  receipt, signatureImage), // Signature image pass karein
              // ---

              pw.Spacer(),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  // --- Naye Helper Widgets ---

  // 1. Header
  static pw.Widget _buildHeader(BusinessDetails business) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              business.businessName.isNotEmpty
                  ? business.businessName
                  : "Neno Tech",
              style: pw.TextStyle(
                fontSize: 22,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              business.contactName.isNotEmpty
                  ? business.contactName
                  : "Omar Mughal",
              style: const pw.TextStyle(fontSize: 12),
            ),
            pw.SizedBox(height: 4),
            pw.Text(
              business.mobile.isNotEmpty
                  ? "${business.mobile} | ${business.email}"
                  : "03316921884 | mughal884@gmail.com",
              style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700),
            ),
          ],
        ),
        pw.Text(
          "Receipt",
          style: pw.TextStyle(
            fontSize: 26,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.grey800,
          ),
        ),
      ],
    );
  }

  // 2. TO: aur Receipt Info
  static pw.Widget _buildToAndInfo(Receipt receipt) {
    final String shortId = receipt.id.length <= 8
        ? receipt.id.toUpperCase()
        : receipt.id.substring(0, 8).toUpperCase();

    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Expanded(
          flex: 2,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "TO:",
                style:
                    const pw.TextStyle(color: PdfColors.grey600, fontSize: 11),
              ),
              pw.Text(
                receipt.client.name,
                style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(width: 10),
        pw.Expanded(
          flex: 3,
          child: pw.Column(
            children: [
              _buildInfoRow("Receipt#:", shortId),
              pw.SizedBox(height: 4),
              _buildInfoRow("Receipt Date:",
                  DateFormat('dd/MM/yyyy').format(receipt.date)),
            ],
          ),
        ),
      ],
    );
  }

  static pw.Widget _buildInfoRow(String title, String value) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(title,
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12)),
        pw.SizedBox(width: 8),
        pw.Text(value, style: const pw.TextStyle(fontSize: 12)),
      ],
    );
  }

  // 3. Payment Details Table
  static pw.Widget _buildPaymentDetailsTable(Receipt receipt) {
    final String shortId = receipt.id.length <= 8
        ? receipt.id.toUpperCase()
        : receipt.id.substring(0, 8).toUpperCase();

    final headers = ['Payment For', 'Payment Method', 'Reference #'];
    final data = [
      [
        receipt.notes.isNotEmpty ? receipt.notes : "N/A",
        receipt.paymentMethod,
        shortId
      ]
    ];

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          "Payment Details",
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 8),
        pw.Table.fromTextArray(
          headers: headers,
          data: data,
          border: pw.TableBorder.all(color: PdfColors.black, width: 1.5),
          headerStyle:
              pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 11),
          cellStyle: const pw.TextStyle(fontSize: 11),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey200),
          cellHeight: 30,
          cellPadding: const pw.EdgeInsets.all(8),
          columnWidths: {
            0: const pw.FlexColumnWidth(2),
            1: const pw.FlexColumnWidth(1),
            2: const pw.FlexColumnWidth(1),
          },
        ),
      ],
    );
  }

  // --- YEH FUNCTION MUKAMMAL THEEK HO GAYA HAI (Signature Fix) ---
  static pw.Widget _buildFooter(
      Receipt receipt, pw.MemoryImage? signatureImage) {
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Left: Amount
        pw.Expanded(
          flex: 3,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                color: PdfColors.grey200,
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Text(
                      "Paid Amount",
                      style: pw.TextStyle(
                          fontSize: 13, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text(
                      "Rs ${receipt.amount.toStringAsFixed(2)}",
                      style: pw.TextStyle(
                        fontSize: 16,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              pw.Text(
                "Amount in Words",
                style:
                    const pw.TextStyle(color: PdfColors.grey600, fontSize: 11),
              ),
              pw.Text(
                _getAmountInWords(receipt.amount), // Sahi package
                style: pw.TextStyle(
                  fontSize: 13,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        pw.SizedBox(width: 20),
        // Right: Signature
        pw.Expanded(
          flex: 2,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center, // Center main
            children: [
              pw.SizedBox(height: 40),
              pw.Text(
                "For, ${receipt.business.businessName.isNotEmpty ? receipt.business.businessName : "NENO TECH"}",
                style: const pw.TextStyle(fontSize: 12),
              ),
              pw.SizedBox(height: 8),

              // --- YEH NAYI LOGIC HAI ---
              (signatureImage != null)
                  ? pw.Image(signatureImage, height: 32, fit: pw.BoxFit.contain)
                  : pw.SizedBox(height: 32),
              // ---

              pw.Container(height: 1, width: 130, color: PdfColors.black),
              pw.SizedBox(height: 4),
              pw.Text(
                "AUTHORIZED SIGNATURE",
                style: const pw.TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
  // ---

  // Sahi Amount in Words function
  static String _getAmountInWords(double amount) {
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
}
