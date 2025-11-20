// lib/screens/discover/delivery_note/delivery_note_view_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../models/delivery_note.dart';
import '../../../models/business_details.dart';
import '../../../models/client.dart';
import 'dart:io';

import 'package:printing/printing.dart';
import '../../../utils/pdf_generator_delivery_note.dart';
import 'dart:typed_data';

import '../../../providers/document_settings_provider.dart';
import '../../../models/document_settings.dart';

// --- NAYE IMPORTS ---
import '../../../providers/delivery_note_provider.dart';
import 'make_delivery_note.dart';

class DeliveryNoteViewScreen extends StatefulWidget {
  // <-- STATEFUL MEIN BADAL GAYA
  final DeliveryNote dn;

  const DeliveryNoteViewScreen({super.key, required this.dn});

  @override
  State<DeliveryNoteViewScreen> createState() => _DeliveryNoteViewScreenState();
}

class _DeliveryNoteViewScreenState extends State<DeliveryNoteViewScreen> {
  // --- NAYE FUNCTIONS ---

  Future<void> _sharePdf(BuildContext context) async {
    try {
      final DocumentSettings settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;
      final Uint8List pdfBytes =
          await PdfGeneratorDeliveryNote.generate(widget.dn, settings);
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: '${widget.dn.id}.pdf',
      );
    } catch (e) {
      print("PDF Share Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error sharing PDF: $e')),
      );
    }
  }

  // --- 1. Edit ---
  void _editDeliveryNote(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakeDeliveryNoteScreen(dnToEdit: widget.dn),
      ),
    );
  }

  // --- 2. Duplicate ---
  Future<void> _duplicateDeliveryNote(BuildContext context) async {
    final settingsProv =
        Provider.of<DocumentSettingsProvider>(context, listen: false);
    final settings = settingsProv.settings;

    // Naya ID banayein
    final prefix = settings.deliveryNote.prefix;
    final nextNumber = settings.deliveryNote.startNumber;
    final String formattedNumber = nextNumber.toString().padLeft(3, '0');
    final newId = '$prefix$formattedNumber';

    // Purane DN se naya object banayein
    final newDN = DeliveryNote(
      id: newId,
      client: widget.dn.client,
      business: widget.dn.business,
      items: widget.dn.items,
      terms: widget.dn.terms,
      date: DateTime.now(), // Aaj ki date
      otherInfo: widget.dn.otherInfo,
    );

    // Naya DN add karein
    await Provider.of<DeliveryNoteProvider>(context, listen: false)
        .addDeliveryNote(newDN);

    // Serial number update karein
    settings.deliveryNote.startNumber = nextNumber + 1;
    await settingsProv.updateSettings(settings);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('D.N. duplicated as $newId')),
    );

    // Naye (duplicate) DN ke view screen par jayein
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => DeliveryNoteViewScreen(dn: newDN),
      ),
    );
  }

  // --- 3. Delete ---
  Future<void> _deleteDeliveryNote(BuildContext context) async {
    final bool confirmed = await _showConfirmationDialog(
      'Confirm Delete',
      'Are you sure you want to delete this delivery note?',
    );
    if (!confirmed) return;

    try {
      await Provider.of<DeliveryNoteProvider>(context, listen: false)
          .deleteDeliveryNote(widget.dn.id);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Delivery Note Deleted')),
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
                  _deleteDeliveryNote(context);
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
    final dateFormat = settings.dateFormat;
    final dnSettings = settings.deliveryNote; // <-- BADAL GAYA

    return Scaffold(
      backgroundColor: Colors.grey.shade300,
      appBar: AppBar(
        title: Text('D.N.: ${widget.dn.id}'), // <-- BADAL GAYA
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
            _duplicateDeliveryNote(context);
          } else if (index == 1) {
            _editDeliveryNote(context);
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
                        _buildHeader(widget.dn.business),
                        const Divider(color: Colors.black, thickness: 2),

                        if (dnSettings.topMessage.isNotEmpty)
                          _buildMessage(dnSettings.topMessage),

                        _buildSubHeader(widget.dn.client, widget.dn.id,
                            widget.dn.date, dateFormat),
                        const SizedBox(height: 16),

                        _buildItemsTable(widget.dn.items, dnSettings.showHsn),
                        const SizedBox(height: 16),

                        _buildOtherInfo(
                            widget.dn.otherInfo), // Totals ki jagah Other Info
                        const SizedBox(height: 40),

                        if (settings.showPaymentDetails &&
                            widget.dn.business.paymentDetails.isNotEmpty)
                          _buildPaymentDetails(widget.dn.business),

                        if (dnSettings.showSignature)
                          _buildSignature(widget.dn.business.signaturePath),

                        _buildTerms(widget.dn),

                        if (dnSettings.bottomMessage.isNotEmpty)
                          _buildMessage(dnSettings.bottomMessage),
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
            'Delivery Note', // <-- BADAL GAYA
            style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black),
          ),
        ],
      ),
    );
  }

  Widget _buildSubHeader(
      Client client, String dnId, DateTime date, String dateFormat) {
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
              const Text('D.N. no', // <-- BADAL GAYA
                  style: TextStyle(color: Colors.grey, fontSize: 11)),
              Text(
                dnId,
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

  // --- YEH NAYA TABLE WIDGET (D.N. KE LIYE) ---
  Widget _buildItemsTable(List<DeliveryNoteItem> items, bool showHsn) {
    final headers = [
      '#',
      'DESCRIPTION',
      if (showHsn) 'HSN',
      'Qty',
      'Unit',
    ];

    final columnWidths = {
      0: const FlexColumnWidth(0.6), // #
      1: const FlexColumnWidth(4.0), // Description
      if (showHsn) 2: const FlexColumnWidth(1.5), // HSN
      if (showHsn) 3: const FlexColumnWidth(1.0), // Qty
      if (showHsn) 4: const FlexColumnWidth(1.0), // Unit

      if (!showHsn) 2: const FlexColumnWidth(1.0), // Qty
      if (!showHsn) 3: const FlexColumnWidth(1.0), // Unit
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
            DeliveryNoteItem item = entry.value;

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
                  child: Text(item.product.uom,
                      style: normalStyle, textAlign: TextAlign.right)),
            ];

            return TableRow(children: cells);
          }),
        ],
      ),
    );
  }

  Widget _buildOtherInfo(String otherInfo) {
    if (otherInfo.isEmpty) return Container();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Other Info (e.g. Vehicle No):',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 4),
          Text(otherInfo, style: const TextStyle(fontSize: 11)),
        ],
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

  Widget _buildTerms(DeliveryNote dn) {
    if (dn.terms.isEmpty) {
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
          ...dn.terms.asMap().entries.map((entry) {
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
