// lib/utils/pdf_generator.dart
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

// Models ko import karein
import '../models/business_details.dart';
import '../models/client.dart';
import '../models/quotation.dart';
import '../models/document_settings.dart';

class PdfGenerator {
  static Future<Uint8List> generate(
      Quotation quotation, DocumentSettings settings) async {
    final pdf = pw.Document();
    final business = quotation.business;
    final client = quotation.client;

    final currency = settings.currencySymbol;
    final dateFormat = settings.dateFormat;
    final quotSettings = settings.quotation;

    pw.MemoryImage? logoImage;
    if (business.logoPath != null && business.logoPath!.isNotEmpty) {
      final file = File(business.logoPath!);
      if (await file.exists()) {
        final logoBytes = await file.readAsBytes();
        logoImage = pw.MemoryImage(logoBytes);
      }
    }

    pw.MemoryImage? signatureImage;
    if (business.signaturePath != null && business.signaturePath!.isNotEmpty) {
      final file = File(business.signaturePath!);
      if (await file.exists()) {
        final signatureBytes = await file.readAsBytes();
        signatureImage = pw.MemoryImage(signatureBytes);
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        build: (pw.Context context) {
          return [
            // 1. Header (Logo, Business Info, "Quotation")
            _buildHeader(business, logoImage), // <-- YEH UPDATE HO GAYA HAI
            pw.Divider(color: PdfColors.black, thickness: 2),
            pw.SizedBox(height: 8),

            // 2. NAYA: Top Message
            if (quotSettings.topMessage.isNotEmpty)
              _buildMessage(quotSettings.topMessage),

            // 3. Sub-Header (To Customer, Quotation No/Date)
            _buildSubHeader(client, quotation.id, quotation.date, dateFormat),
            pw.SizedBox(height: 16),

            // 4. Items Table
            _buildItemsTable(quotation.items, currency, quotSettings.taxDisplay,
                quotSettings.showHsn),
            pw.SizedBox(height: 16),

            // 5. Totals (Subtotal, Tax, Grand Total)
            _buildTotals(quotation, currency, quotSettings.taxDisplay),
            pw.SizedBox(height: 24),

            // 6. NAYA: Bank Details
            if (settings.showPaymentDetails &&
                business.paymentDetails.isNotEmpty)
              _buildPaymentDetails(business),

            // 7. Signature
            if (quotSettings.showSignature) _buildSignature(signatureImage),
            pw.SizedBox(height: 24),

            // 8. Terms & Conditions
            _buildTerms(quotation),

            // 9. NAYA: Bottom Message
            if (quotSettings.bottomMessage.isNotEmpty)
              _buildMessage(quotSettings.bottomMessage),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // --- PDF Helper Widgets ---

  // 1. Header (UPDATE HO GAYA HAI)
  static pw.Widget _buildHeader(
      BusinessDetails business, pw.MemoryImage? logoImage) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(16.0),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          // --- LOGO ---
          pw.Expanded(
            flex: 2,
            child: (logoImage != null)
                ? pw.Container(
                    height: 50,
                    // Width hata diya hai taake aspect ratio kharab na ho
                    child: pw.Image(logoImage,
                        fit: pw.BoxFit.contain, // <-- Contain par set hai
                        alignment: pw.Alignment.centerLeft),
                  )
                : pw.Container(
                    height: 50,
                    width: 80,
                    color: PdfColors.grey200,
                    child: pw.Center(
                      child: pw.Text(
                        business.businessName.isNotEmpty
                            ? business.businessName.substring(0, 1)
                            : 'B',
                        style: pw.TextStyle(
                            fontSize: 24, fontWeight: pw.FontWeight.bold),
                      ),
                    ),
                  ),
          ),
          pw.SizedBox(width: 8),

          // --- BUSINESS INFO (CENTER ALIGNED) ---
          pw.Expanded(
            flex: 3,
            child: pw.Column(
              // --- YEH TABDEELI HAI ---
              crossAxisAlignment:
                  pw.CrossAxisAlignment.center, // Start se Center
              children: [
                pw.Text(
                  business.businessName.isNotEmpty
                      ? business.businessName
                      : '(Your Business Name)',
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 15),
                ),
                if (business.contactName.isNotEmpty)
                  pw.Text(business.contactName,
                      style: const pw.TextStyle(
                          color: PdfColors.black, fontSize: 12)),
                if (business.mobile.isNotEmpty)
                  pw.Text(business.mobile,
                      style: const pw.TextStyle(
                          color: PdfColors.black, fontSize: 12)),
                if (business.email.isNotEmpty)
                  pw.Text(business.email,
                      style: const pw.TextStyle(
                          color: PdfColors.black, fontSize: 12)),
              ],
            ),
          ),

          // --- QUOTATION TITLE ---
          pw.Expanded(
            // Isko bhi Expanded kar diya taake alignment theek rahe
            flex: 2,
            child: pw.Text(
              'Quotation',
              textAlign: pw.TextAlign.right, // Isay right par rakha
              style: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                  fontSize: 22,
                  color: PdfColors.black),
            ),
          ),
        ],
      ),
    );
  }

  // 2. NAYA: Message Widget
  static pw.Widget _buildMessage(String message) {
    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: pw.Text(
        message,
        style: pw.TextStyle(
          color: PdfColors.black,
          fontSize: 11,
          fontStyle: pw.FontStyle.italic,
        ),
      ),
    );
  }

  // 3. Sub-Header
  static pw.Widget _buildSubHeader(
      Client client, String quotationId, DateTime date, String dateFormat) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('To',
                    style: const pw.TextStyle(
                        color: PdfColors.grey, fontSize: 11)),
                pw.Text(
                  client.name,
                  style: pw.TextStyle(
                      fontWeight: pw.FontWeight.bold, fontSize: 14),
                ),
                if (client.companyName.isNotEmpty)
                  pw.Text(client.companyName,
                      style: const pw.TextStyle(
                          color: PdfColors.black, fontSize: 12)),
                if (client.mobile.isNotEmpty)
                  pw.Text(client.mobile,
                      style: const pw.TextStyle(
                          color: PdfColors.black, fontSize: 12)),
                if (client.billingAddress.isNotEmpty)
                  pw.Text(client.billingAddress,
                      style: const pw.TextStyle(
                          color: PdfColors.black, fontSize: 12)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              pw.Text('Quotation no',
                  style:
                      const pw.TextStyle(color: PdfColors.grey, fontSize: 11)),
              pw.Text(
                quotationId,
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Date',
                  style:
                      const pw.TextStyle(color: PdfColors.grey, fontSize: 11)),
              pw.Text(
                DateFormat(dateFormat).format(date),
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // 4. Items Table
  static pw.Widget _buildItemsTable(List<QuotationItem> items, String currency,
      String taxDisplay, bool showHsn) {
    final List<String> headers = ['#', 'DESCRIPTION'];
    if (showHsn) headers.add('HSN');
    headers.addAll(['Qty', 'PRICE']);
    if (taxDisplay == 'Per Item') headers.add('TAX');
    headers.add('TOTAL');

    final data = items.asMap().entries.map((entry) {
      int index = entry.key;
      QuotationItem item = entry.value;

      final double itemTotal;
      if (taxDisplay == 'Per Item') {
        itemTotal = item.price * item.quantity * (1 + (item.tax / 100));
      } else {
        itemTotal = item.price * item.quantity;
      }

      final List<String> row = [(index + 1).toString(), item.product.name];
      if (showHsn) row.add(item.product.hsn);
      row.addAll([
        item.quantity.toString(),
        '$currency ${item.price.toStringAsFixed(2)}',
      ]);
      if (taxDisplay == 'Per Item') row.add('${item.tax.toStringAsFixed(1)}%');
      row.add('$currency ${itemTotal.toStringAsFixed(2)}');

      return row;
    }).toList();

    return pw.Table.fromTextArray(
      headers: headers,
      data: data,
      headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
      cellStyle: const pw.TextStyle(fontSize: 10),
      headerDecoration: const pw.BoxDecoration(color: PdfColors.grey100),
      cellAlignments: {
        0: pw.Alignment.centerLeft,
        1: pw.Alignment.centerLeft,
        for (int i = 2; i < headers.length; i++) i: pw.Alignment.centerRight,
      },
    );
  }

  // 5. Totals
  static pw.Widget _buildTotals(
      Quotation quotation, String currency, String taxDisplay) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16.0),
      child: pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.end,
          children: [
            pw.Row(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Text('Subtotal:  ',
                    style: const pw.TextStyle(
                        color: PdfColors.grey700, fontSize: 13)),
                pw.Text('$currency ${quotation.subtotal.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 14)),
              ],
            ),
            if (taxDisplay == 'Total')
              pw.Column(children: [
                pw.SizedBox(height: 4),
                pw.Row(
                  mainAxisSize: pw.MainAxisSize.min,
                  children: [
                    pw.Text('Total Tax:  ',
                        style: const pw.TextStyle(
                            color: PdfColors.grey700, fontSize: 13)),
                    pw.Text(
                        '$currency ${quotation.totalTax.toStringAsFixed(2)}',
                        style: pw.TextStyle(
                            fontWeight: pw.FontWeight.bold, fontSize: 14)),
                  ],
                ),
              ]),
            pw.Divider(height: 16),
            pw.Row(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                pw.Text('AMOUNT DUE:  ',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 16)),
                pw.Text('$currency ${quotation.grandTotal.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 6. NAYA: Payment Details
  static pw.Widget _buildPaymentDetails(BusinessDetails business) {
    return pw.Padding(
      padding: const pw.EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Payment Details',
              style:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.Divider(height: 12),
          pw.Text(
            business.paymentDetails,
            style: const pw.TextStyle(color: PdfColors.black, fontSize: 11),
          ),
          pw.SizedBox(height: 20),
        ],
      ),
    );
  }

  // 7. Signature
  static pw.Widget _buildSignature(pw.MemoryImage? signatureImage) {
    if (signatureImage == null) {
      return pw.Container();
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16.0),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.center,
            children: [
              pw.Image(signatureImage, height: 40, fit: pw.BoxFit.contain),
              pw.Container(width: 130, height: 1, color: PdfColors.black),
              pw.Text('Signature', style: const pw.TextStyle(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  // 8. Terms
  static pw.Widget _buildTerms(Quotation quotation) {
    if (quotation.terms.isEmpty) {
      return pw.Container();
    }
    return pw.Padding(
      padding: const pw.EdgeInsets.all(16.0),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Terms & Conditions',
              style:
                  pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14)),
          pw.Divider(height: 12),
          ...quotation.terms.asMap().entries.map((entry) {
            int index = entry.key;
            String text = entry.value.text;
            return pw.Padding(
              padding: const pw.EdgeInsets.only(bottom: 3.0),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('${index + 1}. ',
                      style: const pw.TextStyle(
                          color: PdfColors.grey700, fontSize: 11)),
                  pw.Expanded(
                      child: pw.Text(text,
                          style: const pw.TextStyle(
                              color: PdfColors.black, fontSize: 11))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}
