import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/quotation.dart';
import '../../../models/business_details.dart';
import '../../../models/client.dart';
import 'dart:io';

import 'package:printing/printing.dart';
import '../../../utils/pdf_generator.dart';
import 'dart:typed_data';

import '../../../providers/document_settings_provider.dart';
import '../../../models/document_settings.dart';

import '../../../models/invoice.dart';
import '../../../providers/invoice_provider.dart';
import '../../../providers/quotation_provider.dart';
import 'make_quotation.dart';
import '../invoice/invoice_list.dart';
import 'package:quotation_app1/screens/discover/receipt/make_receipt_screen.dart';

class QuotationViewScreen extends StatefulWidget {
  final Quotation quotation;

  const QuotationViewScreen({super.key, required this.quotation});

  @override
  State<QuotationViewScreen> createState() => _QuotationViewScreenState();
}

class _QuotationViewScreenState extends State<QuotationViewScreen> {
  Future<void> _sharePdf(BuildContext context) async {
    try {
      final DocumentSettings settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;
      final Uint8List pdfBytes =
          await PdfGenerator.generate(widget.quotation, settings);
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: '${widget.quotation.id}.pdf',
      );
    } catch (e) {
      print("PDF Share Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing PDF: $e')),
      );
    }
  }

  void _editQuotation(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            MakeQuotationScreen(quotationToEdit: widget.quotation),
      ),
    );
  }

  Future<void> _duplicateQuotation(BuildContext context) async {
    final settingsProv =
        Provider.of<DocumentSettingsProvider>(context, listen: false);
    final settings = settingsProv.settings;

    final prefix = settings.quotation.prefix;
    final nextNumber = settings.quotation.startNumber;
    final String formattedNumber = nextNumber.toString().padLeft(3, '0');
    final newId = '$prefix$formattedNumber';

    final newQuotation = Quotation(
      id: newId,
      client: widget.quotation.client,
      business: widget.quotation.business,
      items: widget.quotation.items,
      otherCharges: widget.quotation.otherCharges,
      terms: widget.quotation.terms,
      date: DateTime.now(),
      subtotal: widget.quotation.subtotal,
      totalTax: widget.quotation.totalTax,
      grandTotal: widget.quotation.grandTotal,
      otherInfo: widget.quotation.otherInfo,
    );

    await Provider.of<QuotationProvider>(context, listen: false)
        .addQuotation(newQuotation);

    settings.quotation.startNumber = nextNumber + 1;
    await settingsProv.updateSettings(settings);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Quotation duplicated as $newId')),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => QuotationViewScreen(quotation: newQuotation),
      ),
    );
  }

  Future<void> _convertToInvoice(BuildContext context) async {
    final settingsProv =
        Provider.of<DocumentSettingsProvider>(context, listen: false);
    final settings = settingsProv.settings;

    final prefix = settings.invoice.prefix;
    final nextNumber = settings.invoice.startNumber;
    final String formattedNumber = nextNumber.toString().padLeft(3, '0');
    final newId = '$prefix$formattedNumber';

    final List<InvoiceItem> invoiceItems = widget.quotation.items.map((item) {
      return InvoiceItem(
        product: item.product,
        quantity: item.quantity,
        price: item.price,
        tax: item.tax,
      );
    }).toList();

    final newInvoice = Invoice(
      id: newId,
      client: widget.quotation.client,
      business: widget.quotation.business,
      items: invoiceItems,
      otherCharges: widget.quotation.otherCharges,
      terms: widget.quotation.terms,
      date: DateTime.now(),
      subtotal: widget.quotation.subtotal,
      totalTax: widget.quotation.totalTax,
      grandTotal: widget.quotation.grandTotal,
      otherInfo: widget.quotation.otherInfo,
    );

    await Provider.of<InvoiceProvider>(context, listen: false)
        .addInvoice(newInvoice);

    settings.invoice.startNumber = nextNumber + 1;
    await settingsProv.updateSettings(settings);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Converted to Invoice $newId')),
    );

    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const InvoiceListScreen()),
    );
  }

  Future<void> _deleteQuotation(BuildContext context) async {
    final bool confirmed = await _showConfirmationDialog(
      'Confirm Delete',
      'Are you sure you want to delete this quotation?',
    );
    if (!confirmed) return;

    try {
      await Provider.of<QuotationProvider>(context, listen: false)
          .deleteQuotation(widget.quotation.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quotation Deleted')),
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _showErrorDialog('Error deleting: $e');
    }
  }

  void _showMoreOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Container(
          child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.bookmark_border_outlined),
                title: const Text('Set Status'),
                onTap: () {
                  Navigator.pop(ctx);
                  _showErrorDialog("Yeh feature abhi tayar nahi hai.");
                },
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: Colors.red),
                title:
                    const Text('Delete', style: TextStyle(color: Colors.red)),
                onTap: () {
                  Navigator.pop(ctx);
                  _deleteQuotation(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<DocumentSettingsProvider>(context).settings;
    final currency = settings.currencySymbol;
    final dateFormat = settings.dateFormat;
    final quotSettings = settings.quotation;

    final business = widget.quotation.business;
    final String? headerPath = business.headerImagePath;
    final String? footerPath = business.footerImagePath;

    final bool hasCustomHeader = (headerPath != null &&
        headerPath.isNotEmpty &&
        File(headerPath).existsSync());
    final bool hasCustomFooter = (footerPath != null &&
        footerPath.isNotEmpty &&
        File(footerPath).existsSync());

    return Scaffold(
      backgroundColor: Colors.grey[300],
      appBar: AppBar(
        title: Text('Quotation: ${widget.quotation.id}'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: const [
          SizedBox(width: 10),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey[700],
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          if (index == 0) {
            _duplicateQuotation(context);
          } else if (index == 1) {
            _editQuotation(context);
          } else if (index == 2) {
            _convertToInvoice(context);
          } else if (index == 3) {
            _sharePdf(context);
          } else if (index == 4) {
            _showMoreOptions(context);
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.copy_outlined),
            label: 'Duplicate',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.edit_outlined),
            label: 'Edit',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            label: 'Invoice',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.share_outlined),
            label: 'Share',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.more_horiz_outlined),
            label: 'More',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 5,
          shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          child: AspectRatio(
            aspectRatio: (21.0 / 29.7),
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.all(12.0),
              child: InteractiveViewer(
                minScale: 1.0,
                maxScale: 4.0,
                child: FittedBox(
                  fit: BoxFit.contain,
                  alignment: Alignment.topCenter,
                  child: SizedBox(
                    width: 595,
                    height: 842,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasCustomHeader)
                          _buildCustomHeader(headerPath!)
                        else
                          _buildHeader(business),

                        const Divider(color: Colors.black, thickness: 2),

                        if (quotSettings.topMessage.isNotEmpty)
                          _buildMessage(quotSettings.topMessage),

                        _buildSubHeader(
                            widget.quotation.client,
                            widget.quotation.id,
                            widget.quotation.date,
                            dateFormat),
                        const SizedBox(height: 16),

                        // --- TABLE WITH DESCRIPTION ---
                        _buildItemsTable(widget.quotation.items, currency,
                            quotSettings.taxDisplay, quotSettings.showHsn),
                        // ------------------------------

                        const SizedBox(height: 16),

                        _buildTotals(widget.quotation, currency,
                            quotSettings.taxDisplay),
                        const SizedBox(height: 20),

                        if (settings.showPaymentDetails &&
                            business.paymentDetails.isNotEmpty)
                          _buildPaymentDetails(business),

                        _buildTerms(widget.quotation),

                        if (quotSettings.bottomMessage.isNotEmpty)
                          _buildMessage(quotSettings.bottomMessage),

                        const Spacer(),

                        if (quotSettings.showSignature)
                          _buildSignature(
                              widget.quotation.business.signaturePath),

                        if (hasCustomFooter) _buildCustomFooter(footerPath!),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildCustomHeader(String path) {
    return Image.file(
      File(path),
      width: double.infinity,
      fit: BoxFit.contain,
    );
  }

  Widget _buildCustomFooter(String path) {
    return Padding(
      padding: const EdgeInsets.only(top: 20.0),
      child: Image.file(
        File(path),
        width: double.infinity,
        fit: BoxFit.contain,
      ),
    );
  }

  Widget _buildHeader(BusinessDetails business) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: (business.logoPath != null &&
                    business.logoPath!.isNotEmpty &&
                    File(business.logoPath!).existsSync())
                ? Container(
                    height: 50,
                    width: 80,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      image: DecorationImage(
                        image: FileImage(File(business.logoPath!)),
                        fit: BoxFit.contain,
                        alignment: Alignment.centerLeft,
                      ),
                    ),
                  )
                : Container(
                    height: 50,
                    width: 80,
                    color: Colors.grey[200],
                    child: Center(
                        child: Text(
                            business.businessName.isNotEmpty
                                ? business.businessName.substring(0, 1)
                                : 'B',
                            style: const TextStyle(
                                fontSize: 24, fontWeight: FontWeight.bold))),
                  ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  business.businessName.isNotEmpty
                      ? business.businessName
                      : '(Your Business Name)',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
                if (business.contactName.isNotEmpty)
                  Text(business.contactName,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                if (business.mobile.isNotEmpty)
                  Text(business.mobile,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                if (business.email.isNotEmpty)
                  Text(business.email,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
          const Text(
            'Quotation',
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeader(
      Client client, String quotationId, DateTime date, String dateFormat) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('To',
                    style: TextStyle(color: Colors.grey, fontSize: 11)),
                Text(
                  client.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14),
                ),
                if (client.companyName.isNotEmpty)
                  Text(client.companyName,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                if (client.mobile.isNotEmpty)
                  Text(client.mobile,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
                if (client.billingAddress.isNotEmpty)
                  Text(client.billingAddress,
                      style:
                          const TextStyle(color: Colors.black54, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text('Quotation no',
                  style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(
                quotationId,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              const Text('Date',
                  style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(
                DateFormat(dateFormat).format(date),
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMessage(String message) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Text(
        message,
        style: const TextStyle(
            color: Colors.black87, fontSize: 12, fontStyle: FontStyle.italic),
      ),
    );
  }

  // --- YEH FUNCTION UPDATE HUA HAI (DESCRIPTION DIKHANE KE LIYE) ---
  Widget _buildItemsTable(List<QuotationItem> items, String currency,
      String taxDisplay, bool showHsn) {
    final headers = [
      '#',
      'DESCRIPTION',
      if (showHsn) 'HSN',
      'Qty',
      'PRICE',
      if (taxDisplay == 'Per Item') 'TAX',
      'TOTAL',
    ];

    final columnWidths = {
      0: const FlexColumnWidth(0.6),
      1: const FlexColumnWidth(3.0), // Description Column wide hai
      if (showHsn) 2: const FlexColumnWidth(1.0),
      if (showHsn) 3: const FlexColumnWidth(0.8),
      if (showHsn) 4: const FlexColumnWidth(1.2),
      if (showHsn && taxDisplay == 'Per Item') 5: const FlexColumnWidth(0.8),
      if (showHsn && taxDisplay == 'Per Item') 6: const FlexColumnWidth(1.5),

      if (!showHsn) 2: const FlexColumnWidth(0.8),
      if (!showHsn) 3: const FlexColumnWidth(1.2),
      if (!showHsn && taxDisplay == 'Per Item') 4: const FlexColumnWidth(0.8),
      if (!showHsn && taxDisplay == 'Per Item') 5: const FlexColumnWidth(1.5),

      if (!showHsn && taxDisplay != 'Per Item') 4: const FlexColumnWidth(1.5),
    };

    TextStyle boldStyle =
        const TextStyle(fontWeight: FontWeight.bold, fontSize: 10);
    TextStyle normalStyle = const TextStyle(fontSize: 10);
    EdgeInsets cellPadding =
        const EdgeInsets.symmetric(horizontal: 4, vertical: 6);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Table(
        columnWidths: columnWidths,
        border: TableBorder.all(color: Colors.grey[300]!, width: 1),
        children: [
          TableRow(
            decoration: BoxDecoration(color: Colors.grey[100]),
            children: headers.map((header) {
              return Padding(
                padding: cellPadding,
                child: Text(
                  header,
                  style: boldStyle,
                  textAlign: (header == 'DESCRIPTION' || header == '#')
                      ? TextAlign.left
                      : TextAlign.right,
                ),
              );
            }).toList(),
          ),
          ...items.asMap().entries.map((entry) {
            int index = entry.key;
            QuotationItem item = entry.value;
            final itemTotal = item.price *
                item.quantity *
                (1 + (taxDisplay == 'Per Item' ? (item.tax / 100) : 0));

            final List<Widget> cells = [
              // #
              Padding(
                  padding: cellPadding,
                  child: Text((index + 1).toString(), style: normalStyle)),

              // --- DESCRIPTION / NAME CELL (UPDATED) ---
              Padding(
                  padding: cellPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.product.name,
                          style: boldStyle), // Product Name Bold
                      if (item.product.description
                          .isNotEmpty) // Agar description hai
                        Padding(
                          padding: const EdgeInsets.only(top: 2.0),
                          child: Text(
                            item.product.description,
                            style: normalStyle.copyWith(
                                color: Colors.grey[700],
                                fontSize: 9), // Halka aur chota font
                          ),
                        ),
                    ],
                  )),
              // ----------------------------------------

              if (showHsn)
                Padding(
                    padding: cellPadding,
                    child: Text(item.product.hsn,
                        style: normalStyle, textAlign: TextAlign.right)),
              Padding(
                  padding: cellPadding,
                  child: Text(item.quantity.toString(),
                      style: normalStyle, textAlign: TextAlign.right)),
              Padding(
                  padding: cellPadding,
                  child: Text('$currency ${item.price.toStringAsFixed(2)}',
                      style: normalStyle, textAlign: TextAlign.right)),
              if (taxDisplay == 'Per Item')
                Padding(
                    padding: cellPadding,
                    child: Text('${item.tax.toStringAsFixed(1)}%',
                        style: normalStyle, textAlign: TextAlign.right)),
              Padding(
                  padding: cellPadding,
                  child: Text('$currency ${itemTotal.toStringAsFixed(2)}',
                      style: boldStyle.copyWith(fontSize: 10),
                      textAlign: TextAlign.right)),
            ];

            return TableRow(children: cells);
          }).toList(),
        ],
      ),
    );
  }
  // ---

  Widget _buildTotals(Quotation quotation, String currency, String taxDisplay) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Align(
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Subtotal:  ',
                    style: TextStyle(color: Colors.grey[700], fontSize: 13)),
                Text('$currency ${quotation.subtotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
              ],
            ),
            if (taxDisplay == 'Total')
              Column(
                children: [
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Total Tax:  ',
                          style:
                              TextStyle(color: Colors.grey[700], fontSize: 13)),
                      Text('$currency ${quotation.totalTax.toStringAsFixed(2)}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 14)),
                    ],
                  ),
                ],
              ),
            const Divider(height: 16),
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Text('AMOUNT DUE:  ',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('$currency ${quotation.grandTotal.toStringAsFixed(2)}',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentDetails(BusinessDetails business) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Payment Details',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const Divider(height: 16),
          Text(
            business.paymentDetails,
            style: const TextStyle(color: Colors.black87, fontSize: 12),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSignature(String? signaturePath) {
    bool hasImage = signaturePath != null &&
        signaturePath.isNotEmpty &&
        File(signaturePath).existsSync();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (hasImage)
                Image.file(
                  File(signaturePath!),
                  height: 40,
                  fit: BoxFit.contain,
                )
              else
                SizedBox(height: 40),
              Container(
                width: 130,
                height: 1,
                color: Colors.black,
              ),
              const Text('Signature', style: TextStyle(fontSize: 11)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTerms(Quotation quotation) {
    if (quotation.terms.isEmpty) {
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Terms & Conditions',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const Divider(height: 16),
          ...quotation.terms.asMap().entries.map((entry) {
            int index = entry.key;
            String text = entry.value.text;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${index + 1}. ',
                      style: TextStyle(color: Colors.grey[700], fontSize: 11)),
                  Expanded(
                      child: Text(text,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 11))),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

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
