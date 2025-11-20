// lib/screens/discover/proforma_invoice/proforma_invoice_list.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers
import '../../../providers/proforma_invoice_provider.dart';
import '../../../models/proforma_invoice.dart';
// Nayi screens
import 'proforma_invoice_view_screen.dart'; // <-- YEH NAYI LINE ADD HUI HAI
import 'make_proforma_invoice.dart'; // Edit ke liye

class ProformaInvoiceListScreen extends StatelessWidget {
  const ProformaInvoiceListScreen({super.key});

  void _editProformaInvoice(BuildContext context, ProformaInvoice pi) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakeProformaInvoiceScreen(piToEdit: pi),
      ),
    );
  }

  void _deleteProformaInvoice(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: const Text(
            'Are you sure you want to delete this proforma invoice?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Provider.of<ProformaInvoiceProvider>(context, listen: false)
                  .deleteProformaInvoice(id);
              Navigator.pop(ctx);
            },
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Proforma Invoice List'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Consumer<ProformaInvoiceProvider>(
        builder: (context, piProvider, child) {
          final List<ProformaInvoice> piList = piProvider.piList;

          if (piList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.description_outlined,
                      size: 60, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'No Proforma Invoices saved yet',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Generate a new Proforma Invoice to see it here.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: piList.length,
            itemBuilder: (context, index) {
              final pi = piList[index];

              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12.0),
                  leading: CircleAvatar(
                    backgroundColor: Colors.green.shade800,
                    child: Text(
                      'PI-${index + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  title: Text(
                    pi.client.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Ref: ${pi.id.toUpperCase()}',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 12),
                      ),
                      Text(
                        pi.client.companyName.isNotEmpty
                            ? pi.client.companyName
                            : pi.client.mobile,
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 13),
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: Colors.grey.shade700),
                    onSelected: (String value) {
                      // --- ONSELECTED UPDATE HO GAYA HAI ---
                      if (value == 'view') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ProformaInvoiceViewScreen(
                                pi: pi), // <-- BADAL GAYA
                          ),
                        );
                      } else if (value == 'edit') {
                        _editProformaInvoice(context, pi);
                      } else if (value == 'delete') {
                        _deleteProformaInvoice(context, pi.id);
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                      // --- VIEW BUTTON WAPAS ADD HO GAYA HAI ---
                      const PopupMenuItem<String>(
                        value: 'view',
                        child: Row(
                          children: [
                            Icon(Icons.visibility_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('View'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(
                          children: [
                            Icon(Icons.edit_outlined, size: 20),
                            SizedBox(width: 8),
                            Text('Edit'),
                          ],
                        ),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(
                          children: [
                            Icon(Icons.delete_outline,
                                color: Colors.red, size: 20),
                            SizedBox(width: 8),
                            Text('Delete', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
