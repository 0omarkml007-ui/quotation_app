// lib/screens/discover/purchase_order/purchase_order_view_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/purchase_order.dart';
import '../../../models/business_details.dart';
import '../../../models/client.dart';
import 'dart:io';

import 'package:printing/printing.dart';
import '../../../utils/pdf_generator_purchase_order.dart';
import 'dart:typed_data';

import '../../../providers/document_settings_provider.dart';
import '../../../models/document_settings.dart';

// --- NAYE IMPORTS ---
import '../../../providers/purchase_order_provider.dart';
import 'make_purchase_order.dart';

class PurchaseOrderViewScreen extends StatefulWidget {
  // <-- STATEFUL MEIN BADAL GAYA
  final PurchaseOrder po;

  const PurchaseOrderViewScreen({super.key, required this.po});

  @override
  State<PurchaseOrderViewScreen> createState() =>
      _PurchaseOrderViewScreenState();
}

class _PurchaseOrderViewScreenState extends State<PurchaseOrderViewScreen> {
  // --- NAYE FUNCTIONS ---

  Future<void> _sharePdf(BuildContext context) async {
    try {
      final DocumentSettings settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;
      final Uint8List pdfBytes =
          await PdfGeneratorPurchaseOrder.generate(widget.po, settings);
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: '${widget.po.id}.pdf',
      );
    } catch (e) {
      print("PDF Share Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing PDF: $e')),
      );
    }
  }

  // --- 1. Edit ---
  void _editPurchaseOrder(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakePurchaseOrderScreen(poToEdit: widget.po),
      ),
    );
  }

  // --- 2. Duplicate ---
  Future<void> _duplicatePurchaseOrder(BuildContext context) async {
    final settingsProv =
        Provider.of<DocumentSettingsProvider>(context, listen: false);
    final settings = settingsProv.settings;

    // Naya ID banayein
    final prefix = settings.purchaseOrder.prefix;
    final nextNumber = settings.purchaseOrder.startNumber;
    final String formattedNumber = nextNumber.toString().padLeft(3, '0');
    final newId = '$prefix$formattedNumber';

    // Purane PO se naya object banayein
    final newPO = PurchaseOrder(
      id: newId,
      client: widget.po.client,
      business: widget.po.business,
      items: widget.po.items,
      otherCharges: widget.po.otherCharges,
      terms: widget.po.terms,
      date: DateTime.now(), // Aaj ki date
      subtotal: widget.po.subtotal,
      totalTax: widget.po.totalTax,
      grandTotal: widget.po.grandTotal,
      otherInfo: widget.po.otherInfo,
    );

    // Naya PO add karein
    await Provider.of<PurchaseOrderProvider>(context, listen: false)
        .addPurchaseOrder(newPO);

    // Serial number update karein
    settings.purchaseOrder.startNumber = nextNumber + 1;
    await settingsProv.updateSettings(settings);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('P.O. duplicated as $newId')),
    );

    // Naye (duplicate) PO ke view screen par jayein
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => PurchaseOrderViewScreen(po: newPO),
      ),
    );
  }

  // --- 3. Delete ---
  Future<void> _deletePurchaseOrder(BuildContext context) async {
    final bool confirmed = await _showConfirmationDialog(
      'Confirm Delete',
      'Are you sure you want to delete this purchase order?',
    );
    if (!confirmed) return;

    try {
      await Provider.of<PurchaseOrderProvider>(context, listen: false)
          .deletePurchaseOrder(widget.po.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Purchase Order Deleted')),
      );

      if (mounted) {
        Navigator.pop(context);
      }
    } catch (e) {
      _showErrorDialog('Error deleting: $e');
    }
  }

  // --- 4. More Options ---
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
                  _deletePurchaseOrder(context);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- YAHAN SE BUILD FUNCTION SHURU HO RAHA HAI ---
  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<DocumentSettingsProvider>(context).settings;
    final currency = settings.currencySymbol;
    final dateFormat = settings.dateFormat;
    final poSettings = settings.purchaseOrder; // <-- BADAL GAYA

    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(
        title: Text('P.O.: ${widget.po.id}'), // <-- BADAL GAYA
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: const [
          SizedBox(width: 10),
        ],
      ),
      // --- YEH NAYA FOOTER MENU HAI (4 items) ---
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey.shade700,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          if (index == 0) {
            _duplicatePurchaseOrder(context);
          } else if (index == 1) {
            _editPurchaseOrder(context);
          } else if (index == 2) {
            _sharePdf(context);
          } else if (index == 3) {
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
                        _buildHeader(widget.po.business),
                        const Divider(color: Colors.black, thickness: 2),
                        if (poSettings.topMessage.isNotEmpty)
                          _buildMessage(poSettings.topMessage),
                        _buildSubHeader(widget.po.client, widget.po.id,
                            widget.po.date, dateFormat),
                        const SizedBox(height: 16),
                        _buildItemsTable(widget.po.items, currency,
                            poSettings.taxDisplay, poSettings.showHsn),
                        const SizedBox(height: 16),
                        _buildTotals(
                            widget.po, currency, poSettings.taxDisplay),
                        const SizedBox(height: 40),
                        if (settings.showPaymentDetails &&
                            widget.po.business.paymentDetails.isNotEmpty)
                          _buildPaymentDetails(widget.po.business),
                        if (poSettings.showSignature)
                          _buildSignature(widget.po.business.signaturePath),
                        _buildTerms(widget.po),
                        if (poSettings.bottomMessage.isNotEmpty)
                          _buildMessage(poSettings.bottomMessage),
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

  Widget _buildHeader(BusinessDetails business) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: (business.logoPath != null && business.logoPath!.isNotEmpty)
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
                    color: Colors.grey.shade200,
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
            'Purchase Order', // <-- BADAL GAYA
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeader(
      Client client, String poId, DateTime date, String dateFormat) {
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
              const Text('P.O. no', // <-- BADAL GAYA
                  style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(
                poId,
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

  Widget _buildItemsTable(List<PurchaseOrderItem> items, String currency,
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
      1: const FlexColumnWidth(3.0),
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
        border: TableBorder.all(color: Colors.grey.shade300, width: 1),
        children: [
          TableRow(
            decoration: BoxDecoration(color: Colors.grey.shade100),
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
            PurchaseOrderItem item = entry.value; // <-- BADAL GAYA
            final itemTotal = item.price *
                item.quantity *
                (1 + (taxDisplay == 'Per Item' ? (item.tax / 100) : 0));

            final List<Widget> cells = [
              Padding(
                  padding: cellPadding,
                  child: Text((index + 1).toString(), style: normalStyle)),
              Padding(
                  padding: cellPadding,
                  child: Text(item.product.name, style: boldStyle)),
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
          }),
        ],
      ),
    );
  }

  Widget _buildTotals(PurchaseOrder po, String currency, String taxDisplay) {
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
                Text('Subtotal:  ',
                    style:
                        TextStyle(color: Colors.grey.shade700, fontSize: 13)),
                Text('$currency ${po.subtotal.toStringAsFixed(2)}',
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
                      Text('Total Tax:  ',
                          style: TextStyle(
                              color: Colors.grey.shade700, fontSize: 13)),
                      Text('$currency ${po.totalTax.toStringAsFixed(2)}',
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
                const Text('AMOUNT DUE:  ',
                    style:
                        TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text('$currency ${po.grandTotal.toStringAsFixed(2)}',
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
    if (signaturePath == null || signaturePath.isEmpty) {
      return Container();
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.file(
                File(signaturePath),
                height: 40,
                fit: BoxFit.contain,
              ),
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

  Widget _buildTerms(PurchaseOrder po) {
    if (po.terms.isEmpty) {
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
          ...po.terms.asMap().entries.map((entry) {
            int index = entry.key;
            String text = entry.value.text;
            return Padding(
              padding: const EdgeInsets.only(bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${index + 1}. ',
                      style:
                          TextStyle(color: Colors.grey.shade700, fontSize: 11)),
                  Expanded(
                      child: Text(text,
                          style: const TextStyle(
                              color: Colors.black87, fontSize: 11))),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // --- NAYE HELPER DIALOGS ---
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
