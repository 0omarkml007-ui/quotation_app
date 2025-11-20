import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/product_provider.dart';
// Manage Products screen ko import karne ki bajaye, Add Product screen ko import karein
import '../../manage/add_product_screen.dart'; // <-- YEH ZAROORI TABDEELI HAI

class ProductSelectorScreen extends StatelessWidget {
  const ProductSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Product'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      // Floating Action Button for adding new product
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Manage Products screen ko kholain
          // Ab yeh direct Add Product screen khole ga
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) =>
                    const AddProductScreen()), // <-- YEH TABDEELI HAI
          );
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: Consumer<ProductProvider>(
        builder: (context, productProvider, child) {
          final productList = productProvider.productList;

          if (productList.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No products found.'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      // Manage Products screen par wapas bhejein
                      // Ab yeh direct Add Product screen khole ga
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const AddProductScreen()), // <-- YEH TABDEELI HAI
                      );
                    },
                    child:
                        const Text('Click + or Go to Manage Products to add'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: productList.length,
            itemBuilder: (context, index) {
              final product = productList[index];
              return Container(
                decoration: BoxDecoration(
                  border:
                      Border(bottom: BorderSide(color: Colors.grey.shade200)),
                ),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Colors.grey.shade100,
                    child: const Icon(Icons.inventory_2_outlined,
                        color: Colors.black, size: 20),
                  ),
                  title: Text(product.name,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(
                      'Price: ${product.price} | UoM: ${product.uom}',
                      style: TextStyle(color: Colors.grey.shade600)),
                  trailing: const Icon(Icons.check_circle_outline,
                      color: Colors.black),
                  onTap: () {
                    // Product ko select kar ke pichli screen par wapas bhejein
                    Navigator.pop(context, product);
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
