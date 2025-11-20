import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../models/quotation.dart';
import '../../../providers/quotation_provider.dart';
import 'make_quotation.dart';
import 'quotation_view_screen.dart';

class QuotationListScreen extends StatefulWidget {
  const QuotationListScreen({super.key});

  @override
  State<QuotationListScreen> createState() => _QuotationListScreenState();
}

class _QuotationListScreenState extends State<QuotationListScreen> {
  // Search ke liye controller aur list
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _editQuotation(BuildContext context, Quotation quotation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MakeQuotationScreen(quotationToEdit: quotation),
      ),
    );
  }

  Future<void> _deleteQuotation(BuildContext context, String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Quotation?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await Provider.of<QuotationProvider>(context, listen: false)
          .deleteQuotation(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quotation deleted')),
      );
    }
  }

  void _viewQuotation(BuildContext context, Quotation quotation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => QuotationViewScreen(quotation: quotation),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100], // Light background
      appBar: AppBar(
        title: const Text('Quotation'),
        backgroundColor: const Color(0xFF212121), // Dark app bar like image
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list), // Filter icon
            onPressed: () {
              // TODO: Filter logic
            },
          ),
        ],
      ),
      body: Consumer<QuotationProvider>(
        builder: (context, quotationData, child) {
          var allQuotations = quotationData.quotationList;

          // --- Search Logic ---
          if (_searchQuery.isNotEmpty) {
            allQuotations = allQuotations.where((q) {
              final name = q.client.name.toLowerCase();
              final company = q.client.companyName.toLowerCase();
              final query = _searchQuery.toLowerCase();
              return name.contains(query) || company.contains(query);
            }).toList();
          }
          // --------------------

          // Latest oopar
          final reversedList = allQuotations.reversed.toList();

          return Column(
            children: [
              // --- Search Bar ---
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search by Name OR Company Name',
                      prefixIcon: Icon(Icons.search, color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 15),
                    ),
                  ),
                ),
              ),

              // --- List ---
              Expanded(
                child: reversedList.isEmpty
                    ? Center(
                        child: Text('No quotations found',
                            style: TextStyle(color: Colors.grey[600])))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: reversedList.length,
                        itemBuilder: (context, index) {
                          final quotation = reversedList[index];
                          return _buildSearchStyleCard(context, quotation);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (context) => const MakeQuotationScreen()),
          );
        },
        backgroundColor: const Color(0xFFE91E63), // Pink color like image
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("MAKE\nQUOTATION",
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildSearchStyleCard(BuildContext context, Quotation quotation) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _viewQuotation(context, quotation),
          onLongPress: () =>
              _showOptionsDialog(context, quotation), // Long press for options
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Side (Name)
                Expanded(
                  child: Text(
                    quotation.client.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),

                // Right Side (Details)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      quotation.id, // Quote-44
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy')
                          .format(quotation.date), // 17/11/2025
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Rs${quotation.grandTotal.toStringAsFixed(0)}', // Rs17,348
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Options Dialog (Edit/Delete ke liye - kyunki image main 3-dots nahi hain)
  void _showOptionsDialog(BuildContext context, Quotation quotation) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                _editQuotation(context, quotation);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete'),
              onTap: () {
                Navigator.pop(context);
                _deleteQuotation(context, quotation.id);
              },
            ),
          ],
        ),
      ),
    );
  }
}
