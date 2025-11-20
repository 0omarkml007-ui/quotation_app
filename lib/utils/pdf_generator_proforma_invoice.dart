// lib/utils/pdf_generator_proforma_invoice.dart
import 'dart:io';
import 'package:flutter/services.dart'; // <-- YEH LINE AB THEEK HAI
import 'dart:typed_data'; // <-- YEH NAYI LINE (Uint8List KE LIYE)
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:intl/intl.dart';

// Models ko import karein
import '../models/business_details.dart';
import '../models/client.dart';
import '../models/proforma_invoice.dart';
import '../models/document_settings.dart';

class PdfGeneratorProformaInvoice {
  static Future<Uint8List> generate(
      ProformaInvoice pi, DocumentSettings settings) async {
    final pdf = pw.Document();
    final business = pi.business;
    final client = pi.client;

    final currency = settings.currencySymbol;
    final dateFormat = settings.dateFormat;
    final piSettings = settings.proformaInvoice;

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
            _buildHeader(business, logoImage),
            pw.Divider(color: PdfColors.black, thickness: 2),
            pw.SizedBox(height: 8),
            if (piSettings.topMessage.isNotEmpty)
              _buildMessage(piSettings.topMessage),
            _buildSubHeader(client, pi.id, pi.date, dateFormat),
            pw.SizedBox(height: 16),
            _buildItemsTable(
                pi.items, currency, piSettings.taxDisplay, piSettings.showHsn),
            pw.SizedBox(height: 16),
            _buildTotals(pi, currency, piSettings.taxDisplay),
            pw.SizedBox(height: 24),
            if (settings.showPaymentDetails &&
                business.paymentDetails.isNotEmpty)
              _buildPaymentDetails(business),
            if (piSettings.showSignature) _buildSignature(signatureImage),
            pw.SizedBox(height: 24),
            _buildTerms(pi),
            if (piSettings.bottomMessage.isNotEmpty)
              _buildMessage(piSettings.bottomMessage),
          ];
        },
      ),
    );

    return pdf.save();
  }

  // --- PDF Helper Widgets ---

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
              'Proforma Invoice',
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

  static pw.Widget _buildSubHeader(
      Client client, String piId, DateTime date, String dateFormat) {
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
              pw.Text('P.I. no',
                  style:
                      const pw.TextStyle(color: PdfColors.grey, fontSize: 11)),
              pw.Text(
                piId,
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

  static pw.Widget _buildItemsTable(List<ProformaInvoiceItem> items,
      String currency, String taxDisplay, bool showHsn) {
    final List<String> headers = ['#', 'DESCRIPTION'];
    if (showHsn) headers.add('HSN');
    headers.addAll(['Qty', 'PRICE']);
    if (taxDisplay == 'Per Item') headers.add('TAX');
    headers.add('TOTAL');

    final data = items.asMap().entries.map((entry) {
      int index = entry.key;
      ProformaInvoiceItem item = entry.value;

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

  static pw.Widget _buildTotals(
      ProformaInvoice pi, String currency, String taxDisplay) {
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
                pw.Text('$currency ${pi.subtotal.toStringAsFixed(2)}',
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
                    pw.Text('$currency ${pi.totalTax.toStringAsFixed(2)}',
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
                pw.Text('$currency ${pi.grandTotal.toStringAsFixed(2)}',
                    style: pw.TextStyle(
                        fontWeight: pw.FontWeight.bold, fontSize: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }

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

  static pw.Widget _buildTerms(ProformaInvoice pi) {
    if (pi.terms.isEmpty) {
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
          ...pi.terms.asMap().entries.map((entry) {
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
