import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/client_provider.dart';
// Add Customer screen ko import karein
import '../../manage/add_customer_screen.dart';

class CustomerSelectorScreen extends StatelessWidget {
  const CustomerSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Customer'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      // Floating Action Button for adding new customer
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Direct Add Customer screen khole ga
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
          );
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer<ClientProvider>(
        builder: (context, clientProvider, child) {
          final clientList = clientProvider.customerList;

          if (clientList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No customers found.'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      // Direct Add Customer screen khole ga
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AddCustomerScreen()),
                      );
                    },
                    child: const Text('Click + to add your first customer'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: clientList.length,
            itemBuilder: (context, index) {
              final client = clientList[index];
              return Container(
                decoration: BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: Colors.grey.shade200)),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey.shade100,
                    child: Text(client.name.substring(0, 1).toUpperCase(),
                        style: const TextStyle(
                            color: Colors.black, fontWeight: FontWeight.w600)),
                  ),
                  title: Text(client.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      client.companyName.isNotEmpty
                          ? client.companyName
                          : client.mobile,
                      style: TextStyle(color: Colors.grey.shade600)),
                  trailing: const Icon(Icons.check_circle_outline,
                      color: Colors.black),
                  onTap: () {
                    // Client ko select kar ke pichli screen par wapas bhejein
                    Navigator.pop(context, client);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
