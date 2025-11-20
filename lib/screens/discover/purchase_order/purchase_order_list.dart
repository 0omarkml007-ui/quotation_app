// lib/screens/discover/purchase_order/purchase_order_list.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers
import '../../../providers/purchase_order_provider.dart';
import '../../../models/purchase_order.dart';
// Nayi screens
import 'purchase_order_view_screen.dart'; // <-- YEH NAYI LINE ADD HUI HAI
import 'make_purchase_order.dart'; // Edit ke liye

class PurchaseOrderListScreen extends StatelessWidget {
  const PurchaseOrderListScreen({super.key});

  void _editPurchaseOrder(BuildContext context, PurchaseOrder po) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakePurchaseOrderScreen(poToEdit: po),
      ),
    );
  }

  void _deletePurchaseOrder(BuildContext context, String id) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirm Delete'),
        content:
            const Text('Are you sure you want to delete this purchase order?'),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx),
          ),
          TextButton(
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
            onPressed: () {
              Provider.of<PurchaseOrderProvider>(context, listen: false)
                  .deletePurchaseOrder(id);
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
        title: const Text('Purchase Order List'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Consumer<PurchaseOrderProvider>(
        builder: (context, poProvider, child) {
          final List<PurchaseOrder> poList = poProvider.poList;

          if (poList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shopping_cart_outlined,
                      size: 60, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  const Text(
                    'No Purchase Orders saved yet',
                    style: TextStyle(fontSize: 18, color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Generate a new PO to see it here.',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            itemCount: poList.length,
            itemBuilder: (context, index) {
              final po = poList[index];

              return Card(
                elevation: 1,
                margin: const EdgeInsets.only(bottom: 12.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12.0),
                  leading: CircleAvatar(
                    backgroundColor: Colors.orange.shade800,
                    child: Text(
                      'PO-${index + 1}',
                      style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12),
                    ),
                  ),
                  title: Text(
                    po.client.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Ref: ${po.id.toUpperCase()}',
                        style: TextStyle(
                            color: Colors.grey.shade600, fontSize: 12),
                      ),
                      Text(
                        po.client.companyName.isNotEmpty
                            ? po.client.companyName
                            : po.client.mobile,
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
                            builder: (context) => PurchaseOrderViewScreen(
                                po: po), // <-- BADAL GAYA
                          ),
                        );
                      } else if (value == 'edit') {
                        _editPurchaseOrder(context, po);
                      } else if (value == 'delete') {
                        _deletePurchaseOrder(context, po.id);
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
