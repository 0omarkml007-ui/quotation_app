import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// --- Imports ---
import '../../../providers/receipt_provider.dart';
import '../../../models/receipt.dart';
import 'receipt_view_screen.dart'; // Humari nayi, PDF jaisi screen
import 'make_receipt_screen.dart';
// ---

class ReceiptListScreen extends StatelessWidget {
  const ReceiptListScreen({super.key});

  // Edit ka function
  void _editReceipt(BuildContext context, Receipt receipt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakeReceiptScreen(receiptToEdit: receipt),
      ),
    );
  }

  // Delete ka function
  void _deleteReceipt(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Are you sure?'),
        content: const Text('Do you want to delete this receipt?'),
        actions: [
          TextButton(
            child: const Text('No'),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text('Yes'),
            onPressed: () {
              Provider.of<ReceiptProvider>(context, listen: false)
                  .deleteReceipt(id);
              Navigator.of(ctx).pop(true);
            },
          ),
        ],
      ),
    );
  }

  // View ka function (Yeh ab sahi screen khole ga)
  void _viewReceipt(BuildContext context, Receipt receipt) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ReceiptViewScreen(receipt: receipt),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final receiptProvider = Provider.of<ReceiptProvider>(context);
    // Sahi list ka naam (jo humne pehle confirm kiya tha)
    final List<Receipt> receiptList = receiptProvider.receiptList;

    // Agar receipts khali hon to text dikhayein
    if (receiptList.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Receipt List'),
          actions: [
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        const MakeReceiptScreen(), // Khali form
                  ),
                );
              },
            )
          ],
        ),
        body: Center(
          child: Text(
            'No receipts found.\nClick the "+" icon to add a new one.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: Colors.grey[600]),
          ),
        ),
      );
    }

    // Agar receipts mojood hon
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt List'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              // Nayi receipt banane ke liye (Baghair data ke)
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const MakeReceiptScreen(), // Khali form
                ),
              );
            },
          )
        ],
      ),
      body: ListView.builder(
        itemCount: receiptList.length,
        itemBuilder: (ctx, index) {
          final receipt = receiptList[index];

          // --- YEH HAI 'RangeError' KA FIX ---
          // ID ko safely shorten karein
          final String shortId = receipt.id.length <= 8
              ? receipt.id // Agar 8 se choti hai to poori dikhayein
              : receipt.id.substring(0, 8); // Warna 8 characters kaat lein
          // ---

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            child: ListTile(
              title: Text(
                  '${receipt.client.name} (#$shortId)'), // Yahan 'shortId' istemal kiya
              subtitle: Text(DateFormat('dd/MM/yyyy').format(receipt.date)),
              trailing: SizedBox(
                width: 150, // PoputMenu ke liye width
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Text(
                      'Rs ${receipt.amount.toStringAsFixed(0)}', // Amount format
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(width: 10),
                    PopupMenuButton(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _editReceipt(context, receipt);
                        } else if (value == 'delete') {
                          _deleteReceipt(context, receipt.id);
                        } else if (value == 'view') {
                          _viewReceipt(context, receipt);
                        }
                      },
                      itemBuilder: (ctx) => [
                        const PopupMenuItem(
                          value: 'view',
                          child: Text('View'),
                        ),
                        const PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit'),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
