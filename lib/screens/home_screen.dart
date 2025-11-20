import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// Providers
import '../providers/business_provider.dart';

// Manage Screens
import 'manage/business_screen.dart';
import 'manage/customer_screen.dart';
import 'manage/product_screen.dart';
import 'manage/terms_screen.dart';
import 'manage/settings_screen.dart';
import 'manage/contact_us.dart';

// Discover Screens
import 'discover/quotation/make_quotation.dart';
import 'discover/quotation/quotation_list.dart';
import 'discover/invoice/make_invoice.dart';
import 'discover/invoice/invoice_list.dart';
import 'discover/purchase_order/make_purchase_order.dart';
import 'discover/purchase_order/purchase_order_list.dart';
import 'discover/proforma_invoice/make_proforma_invoice.dart';
import 'discover/proforma_invoice/proforma_invoice_list.dart';
import 'discover/delivery_note/make_delivery_note.dart';
import 'discover/delivery_note/delivery_note_list.dart';
import 'package:quotation_app1/screens/discover/receipt/make_receipt_screen.dart';
import 'discover/receipt/receipt_list.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Welcome Header
            Consumer<BusinessProvider>(
              builder: (context, businessProvider, child) {
                final businessName = businessProvider.details.businessName;
                return _buildWelcomeHeader(context, businessName);
              },
            ),

            const SizedBox(height: 24),

            // Manage Section
            _buildSectionHeader('Manage'),
            _buildManageSection(context),

            const SizedBox(height: 24),
            const Divider(color: Colors.black12, height: 1),
            const SizedBox(height: 24),

            // Discover Section
            _buildSectionHeader('Discover'),
            _buildDiscoverSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader(BuildContext context, String businessName) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome',
                style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    color: Colors.black),
              ),
              if (businessName.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    businessName,
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700]),
                  ),
                ),
            ],
          ),
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.play_circle_fill,
                    color: Colors.red, size: 32),
                onPressed: () {},
              ),
              IconButton(
                icon: Icon(Icons.settings, color: Colors.grey[800], size: 28),
                onPressed: () {
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SettingsScreen()));
                },
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, left: 8.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w700,
          color: Colors.grey[700],
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  // --- MANAGE SECTION ---
  Widget _buildManageSection(BuildContext context) {
    final List<Map<String, dynamic>> manageItems = [
      {
        'title': 'Business',
        'icon': Icons.business_rounded,
        'screen': const BusinessScreen()
      },
      {
        'title': 'Customers',
        'icon': Icons.people_alt_rounded,
        'screen': const CustomerScreen()
      },
      {
        'title': 'Products',
        'icon': Icons.inventory_2_rounded,
        'screen': const ProductScreen()
      },
      {
        'title': 'Terms',
        'icon': Icons.gavel_rounded,
        'screen': const TermsScreen()
      },
    ];

    return GridView.builder(
      itemCount: manageItems.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.9,
      ),
      itemBuilder: (context, index) {
        var item = manageItems[index];
        return _buildManageCard(
          context: context,
          title: item['title'],
          icon: item['icon'],
          screen: item['screen'],
        );
      },
    );
  }

  // --- DISCOVER SECTION (Overflow Fix) ---
  Widget _buildDiscoverSection(BuildContext context) {
    final List<Map<String, dynamic>> allDiscoverItems = [
      // 1. Quotation
      {
        'title': 'Make Quotation',
        'subtitle': 'Create New',
        'icon': Icons.note_add,
        'screen': const MakeQuotationScreen()
      },
      {
        'title': 'Quotation List',
        'subtitle': 'View All',
        'icon': Icons.description,
        'screen': const QuotationListScreen()
      },
      // 2. Invoice
      {
        'title': 'Make Invoice',
        'subtitle': 'Create New',
        'icon': Icons.post_add,
        'screen': const MakeInvoiceScreen()
      },
      {
        'title': 'Invoice List',
        'subtitle': 'View All',
        'icon': Icons.receipt_long,
        'screen': const InvoiceListScreen()
      },
      // 3. Purchase Order
      {
        'title': 'Purchase Order',
        'subtitle': 'Create New',
        'icon': Icons.shopping_cart,
        'screen': const MakePurchaseOrderScreen()
      },
      {
        'title': 'P.O. List',
        'subtitle': 'View All',
        'icon': Icons.shopping_bag,
        'screen': const PurchaseOrderListScreen()
      },
      // 4. Proforma Invoice
      {
        'title': 'Proforma Inv',
        'subtitle': 'Create New',
        'icon': Icons.file_copy,
        'screen': const MakeProformaInvoiceScreen()
      },
      {
        'title': 'P.I. List',
        'subtitle': 'View All',
        'icon': Icons.folder_copy,
        'screen': const ProformaInvoiceListScreen()
      },
      // 5. Delivery Note
      {
        'title': 'Delivery Note',
        'subtitle': 'Create New',
        'icon': Icons.local_shipping,
        'screen': const MakeDeliveryNoteScreen()
      },
      {
        'title': 'D.N. List',
        'subtitle': 'View All',
        'icon': Icons.inventory,
        'screen': const DeliveryNoteListScreen()
      },
      // 6. Receipt
      {
        'title': 'Make Receipt',
        'subtitle': 'Create New',
        'icon': Icons.receipt,
        'screen': const MakeReceiptScreen()
      },
      {
        'title': 'Receipt List',
        'subtitle': 'View All',
        'icon': Icons.list_alt,
        'screen': const ReceiptListScreen()
      },
      // 7. Extras
      {
        'title': 'Settings',
        'subtitle': 'App Config',
        'icon': Icons.settings,
        'screen': const SettingsScreen()
      },
      {
        'title': 'Contact Us',
        'subtitle': 'Support',
        'icon': Icons.mail,
        'screen': const ContactUsScreen()
      }
    ];

    return GridView.builder(
      itemCount: allDiscoverItems.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        // childAspectRatio ko adjust kiya gaya hai
        childAspectRatio: 1.2, // Value ko kam kiya (e.g., 1.3 se 1.2)
      ),
      itemBuilder: (context, index) {
        var item = allDiscoverItems[index];
        return _buildDiscoverCard(
          context: context,
          title: item['title'],
          subtitle: item['subtitle'],
          icon: item['icon'],
          screen: item['screen'],
        );
      },
    );
  }

  // --- CARDS ---

  Widget _buildManageCard(
      {required BuildContext context,
      required String title,
      required IconData icon,
      required Widget screen}) {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (context) => screen)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(8.0),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ]),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(icon, size: 32, color: Colors.black87),
          const SizedBox(height: 8),
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                  color: Colors.black87),
              overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }

  Widget _buildDiscoverCard(
      {required BuildContext context,
      required String title,
      required String subtitle,
      required IconData icon,
      required Widget screen}) {
    return InkWell(
      onTap: () => Navigator.push(
          context, MaterialPageRoute(builder: (context) => screen)),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 8,
                offset: const Offset(0, 4),
              )
            ]),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, size: 30, color: Colors.black),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black)),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    maxLines: 1, // Ensure subtitle doesn't wrap
                    overflow: TextOverflow.ellipsis, // Add ellipsis if too long
                  ),
                ],
              ),
            ]),
      ),
    );
  }
}
