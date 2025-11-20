// lib/utils/pdf_generator_delivery_note.dart
import 'dart:io'; // <-- YEH LINE AB THEEK HO GAYI HAI
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

// Models ko import karein
import '../models/business_details.dart';
import '../models/client.dart';
import '../models/delivery_note.dart';
import '../models/document_settings.dart';

class PdfGeneratorDeliveryNote {
  // --- YEH FUNCTION UPDATE HO GAYA HAI ---
  static Future<Uint8List> generate(
      DeliveryNote dn, DocumentSettings settings) async {
    final pdf = pw.Document();
    final business = dn.business;
    final client = dn.client;

    // --- NAYI SETTINGS ---
    final dateFormat = settings.dateFormat;
    final dnSettings = settings.deliveryNote; // Sirf DN ki settings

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
            // 1. Header (Logo, Business Info, "Delivery Note")
            _buildHeader(business, logoImage),
            pw.Divider(color: PdfColors.black, thickness: 2),
            pw.SizedBox(height: 8),

            // 2. NAYA: Top Message
            if (dnSettings.topMessage.isNotEmpty)
              _buildMessage(dnSettings.topMessage),

            // 3. Sub-Header (To Customer, DN No/Date)
            _buildSubHeader(client, dn.id, dn.date, dateFormat),
            pw.SizedBox(height: 16),

            // 4. Items Table
            _buildItemsTable(
                dn.items, dnSettings.showHsn), // <-- HSN setting pass ki
            pw.SizedBox(height: 16),

            // 5. Other Info (Vehicle No, etc)
            _buildOtherInfo(dn.otherInfo),
            pw.SizedBox(height: 24),

            // 6. NAYA: Bank Details (D.N. mein zaroori nahi, lekin option hai)
            if (settings.showPaymentDetails &&
                business.paymentDetails.isNotEmpty)
              _buildPaymentDetails(business),

            // 7. Signature
            if (dnSettings.showSignature) _buildSignature(signatureImage),
            pw.SizedBox(height: 24),

            // 8. Terms & Conditions
            _buildTerms(dn),

            // 9. NAYA: Bottom Message
            if (dnSettings.bottomMessage.isNotEmpty)
              _buildMessage(dnSettings.bottomMessage),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // --- PDF Helper Widgets ---

  // 1. Header
  static pw.Widget _buildHeader(
      BusinessDetails business, pw.MemoryImage? logoImage) {
    return pw.Padding(
      padding: const pw.EdgeInsets.all(16.0),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            flex: 2,
            child: (logoImage != null)
                ? pw.Container(
                    height: 50,
                    child: pw.Image(logoImage,
                        fit: pw.BoxFit.contain,
                        alignment: pw.Alignment.centerLeft),
                  )
                : pw.Container(
                    height: 50,
                    width: 80,
                    color: PdfColors.grey200,
                  ),
          ),
          pw.SizedBox(width: 8),
          pw.Expanded(
            flex: 3,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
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
          pw.Expanded(
            flex: 2,
            child: pw.Text(
              'Delivery Note', // <-- BADAL GAYA
              textAlign: pw.TextAlign.right,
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
      Client client, String dnId, DateTime date, String dateFormat) {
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
              pw.Text('D.N. no', // <-- BADAL GAYA
                  style:
                      const pw.TextStyle(color: PdfColors.grey, fontSize: 11)),
              pw.Text(
                dnId, // <-- Poora ID
                style:
                    pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 14),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Date',
                  style:
                      const pw.TextStyle(color: PdfColors.grey, fontSize: 11)),
              pw.Text(
                DateFormat(dateFormat).format(date), // <-- NAYI SETTING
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
  static pw.Widget _buildItemsTable(
      List<DeliveryNoteItem> items, bool showHsn) {
    final List<String> headers = ['#', 'DESCRIPTION'];
    if (showHsn) headers.add('HSN');
    headers.addAll(['Qty', 'Unit']);

    final data = items.asMap().entries.map((entry) {
      int index = entry.key;
      DeliveryNoteItem item = entry.value;

      final List<String> row = [(index + 1).toString(), item.product.name];
      if (showHsn) row.add(item.product.hsn);
      row.addAll([
        item.quantity.toString(),
        item.product.uom,
      ]);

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

  // 5. Other Info
  static pw.Widget _buildOtherInfo(String otherInfo) {
    if (otherInfo.isEmpty) return pw.Container();
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 16.0),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('Other Info (e.g. Vehicle No):',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text(otherInfo),
        ],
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
  static pw.Widget _buildTerms(DeliveryNote dn) {
    if (dn.terms.isEmpty) {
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
          ...dn.terms.asMap().entries.map((entry) {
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
