import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// Data Models
import '../../../models/client.dart';
import '../../../models/product.dart';
import '../../../models/invoice.dart';
import '../../../models/quotation.dart' hide OtherCharge; // Items reuse ke liye
import '../../../models/term.dart';
import '../../../models/other_charge.dart';

// Providers
import '../../../providers/client_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/terms_provider.dart';
import '../../../providers/business_provider.dart';
import '../../../providers/invoice_provider.dart';
import '../../../providers/document_settings_provider.dart';

// Screens
import '../quotation/product_selector_screen.dart';
import '../quotation/customer_selector_screen.dart';
import '../quotation/terms_selector_screen.dart';
import 'invoice_list.dart';
import '../quotation/add_item_screen.dart';
import '../../../utils/common_widgets.dart';
import 'invoice_view_screen.dart';

// Imports
import 'package:quotation_app1/screens/manage/add_customer_screen.dart';
import 'package:quotation_app1/screens/manage/add_product_screen.dart';
import 'package:quotation_app1/screens/manage/terms_screen.dart';

class MakeInvoiceScreen extends StatefulWidget {
  final Invoice? invoiceToEdit;

  const MakeInvoiceScreen({
    super.key,
    this.invoiceToEdit,
  });

  @override
  State<MakeInvoiceScreen> createState() => _MakeInvoiceScreenState();
}

class _MakeInvoiceScreenState extends State<MakeInvoiceScreen> {
  // Data
  Client? _selectedClient;
  final List<InvoiceItem> _items = [];
  final List<OtherCharge> _otherCharges = [];
  List<Term> _selectedTerms = [];
  final _otherInfoController = TextEditingController();
  String _invoiceNumber = '';
  DateTime _invoiceDate = DateTime.now();

  // Totals
  double _subtotal = 0.0;
  double _totalTax = 0.0;
  double _otherChargesTotal = 0.0;
  double _grandTotal = 0.0;

  bool get isEditing => widget.invoiceToEdit != null;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final inv = widget.invoiceToEdit!;
      _selectedClient = inv.client;
      _items.addAll(inv.items);
      _otherCharges.addAll(inv.otherCharges);
      _selectedTerms = inv.terms;
      // _otherInfoController.text = inv.otherInfo; // Hata diya
      _invoiceNumber = inv.id;
      _invoiceDate = inv.date;
      _calculateTotals();
    } else {
      final settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;
      final prefix = settings.invoice.prefix;
      final nextNumber = settings.invoice.startNumber;
      final String formattedNumber = nextNumber.toString().padLeft(3, '0');
      _invoiceNumber = '$prefix$formattedNumber';
      _loadSelectedTerms();
    }
  }

  void _loadSelectedTerms() {
    final termsProvider = Provider.of<TermsProvider>(context, listen: false);
    setState(() {
      _selectedTerms =
          termsProvider.termsList.where((term) => term.isSelected).toList();
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _invoiceDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF212121),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _invoiceDate) {
      setState(() {
        _invoiceDate = picked;
      });
    }
  }

  Future<void> _selectCustomer(BuildContext context) async {
    final clientProvider = Provider.of<ClientProvider>(context, listen: false);
    Client? chosenClient;

    if (clientProvider.customerList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('No customers found. Opening Add Customer screen...')),
      );
      chosenClient = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddCustomerScreen()),
      );
    } else {
      chosenClient = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CustomerSelectorScreen()),
      );
    }

    if (chosenClient != null) {
      setState(() => _selectedClient = chosenClient);
    }
  }

  Future<void> _selectProduct(BuildContext context) async {
    final productProvider =
        Provider.of<ProductProvider>(context, listen: false);
    Product? chosenProduct;

    if (productProvider.productList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No products found. Opening Add Product screen...')),
      );
      chosenProduct = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const AddProductScreen()),
      );
    } else {
      chosenProduct = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ProductSelectorScreen()),
      );
    }

    if (chosenProduct != null) {
      _navigateToAddItemScreen(context, chosenProduct);
    }
  }

  Future<void> _navigateToAddItemScreen(
      BuildContext context, Product product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddItemScreen(product: product),
      ),
    );

    if (result != null && result is QuotationItem) {
      setState(() {
        final existingIndex = _items
            .indexWhere((item) => item.product.name == result.product.name);

        if (existingIndex != -1) {
          final existingItem = _items[existingIndex];
          final newQuantity = existingItem.quantity + result.quantity;

          _items[existingIndex] = InvoiceItem(
            product: existingItem.product,
            quantity: newQuantity,
            price: existingItem.price,
            tax: existingItem.tax,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Updated quantity for ${result.product.name}')),
          );
        } else {
          _items.add(InvoiceItem(
            product: result.product,
            quantity: result.quantity,
            price: result.price,
            tax: result.tax,
          ));
        }
        _calculateTotals();
      });
    }
  }

  Future<void> _navigateToEditItemScreen(
      BuildContext context, InvoiceItem item, int index) async {
    final itemToEdit = QuotationItem(
        product: item.product,
        quantity: item.quantity,
        price: item.price,
        tax: item.tax);

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddItemScreen(itemToEdit: itemToEdit),
      ),
    );
    if (result != null && result is QuotationItem) {
      setState(() {
        _items[index] = InvoiceItem(
          product: result.product,
          quantity: result.quantity,
          price: result.price,
          tax: result.tax,
        );
        _calculateTotals();
      });
    }
  }

  Future<void> _selectOtherCharge(BuildContext context) async {
    final descController = TextEditingController();
    final amountController = TextEditingController();
    final result = await showDialog<OtherCharge>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Other Charge'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descController,
              decoration: const InputDecoration(
                  labelText: 'Description', hintText: 'e.g. Delivery'),
            ),
            TextField(
              controller: amountController,
              decoration: const InputDecoration(
                  labelText: 'Amount', hintText: 'e.g. 500'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(
              child: const Text('Cancel'), onPressed: () => Navigator.pop(ctx)),
          TextButton(
            child: const Text('Add'),
            onPressed: () {
              final double amount =
                  double.tryParse(amountController.text) ?? 0.0;
              final String desc = descController.text.isNotEmpty
                  ? descController.text
                  : 'Other Charge';
              if (amount > 0) {
                final newCharge = OtherCharge(
                  description: desc,
                  amount: amount,
                );
                Navigator.pop(ctx, newCharge);
              }
            },
          ),
        ],
      ),
    );
    if (result != null) {
      setState(() {
        _otherCharges.add(result);
        _calculateTotals();
      });
    }
  }

  Future<void> _selectTerms(BuildContext context) async {
    final termsProvider = Provider.of<TermsProvider>(context, listen: false);
    if (termsProvider.termsList.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('No terms found. Opening Add Term screen...')),
      );
      final Term? newTerm = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const TermsScreen()),
      );
      if (newTerm != null) {
        setState(() {
          _selectedTerms.add(newTerm);
        });
      }
    } else {
      final List<Term>? selectedList = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const TermsSelectorScreen()),
      );
      if (selectedList != null) {
        setState(() => _selectedTerms = selectedList);
      }
    }
  }

  void _calculateTotals() {
    double sub = 0.0, tax = 0.0, other = 0.0;
    for (var item in _items) {
      final itemSubtotal = item.price * item.quantity;
      sub += itemSubtotal;
      tax += itemSubtotal * (item.tax / 100);
    }
    for (var charge in _otherCharges) {
      other += charge.amount;
    }
    setState(() {
      _subtotal = sub;
      _totalTax = tax;
      _otherChargesTotal = other;
      _grandTotal = sub + tax + other;
    });
  }

  void _removeItem(int index) {
    setState(() {
      _items.removeAt(index);
      _calculateTotals();
    });
  }

  void _removeOtherCharge(int index) {
    setState(() {
      _otherCharges.removeAt(index);
      _calculateTotals();
    });
  }

  void _generateInvoice() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a customer.')),
      );
      return;
    }
    if (_items.isEmpty && _otherCharges.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please add at least one item or charge.')),
      );
      return;
    }
    final businessDetails =
        Provider.of<BusinessProvider>(context, listen: false).details;
    final newInvoice = Invoice(
      id: _invoiceNumber,
      client: _selectedClient!,
      business: businessDetails,
      items: _items,
      otherCharges: _otherCharges,
      terms: _selectedTerms,
      date: _invoiceDate,
      subtotal: _subtotal,
      totalTax: _totalTax,
      grandTotal: _grandTotal,
      otherInfo: "",
    );
    if (isEditing) {
      await Provider.of<InvoiceProvider>(context, listen: false)
          .updateInvoice(_invoiceNumber, newInvoice);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice updated successfully!'),
          backgroundColor: Colors.black,
        ),
      );
      Navigator.of(context).popUntil((route) => route.isFirst);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const InvoiceListScreen()),
      );
    } else {
      await Provider.of<InvoiceProvider>(context, listen: false)
          .addInvoice(newInvoice);

      try {
        final settingsProv =
            Provider.of<DocumentSettingsProvider>(context, listen: false);
        final settings = settingsProv.settings;
        settings.invoice.startNumber = settings.invoice.startNumber + 1;
        await settingsProv.updateSettings(settings);
      } catch (e) {
        print("Error updating serial number: $e");
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invoice generated and saved!'),
          backgroundColor: Colors.black,
        ),
      );
      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => InvoiceViewScreen(invoice: newInvoice),
        ),
      );
    }
  }

  // --- UI ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Invoice' : 'Make Invoice'),
        backgroundColor: const Color(0xFF212121),
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        actions: const [SizedBox(width: 10)],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16.0),
              children: [
                _buildHeaderSection(),
                const SizedBox(height: 20),

                // --- CUSTOMER SECTION ---
                // 1. Header Row (Always visible)
                _buildSectionHeader(
                    title: 'TO (CUSTOMER)',
                    onAdd: () => _selectCustomer(context)),

                // 2. Data Card (Only visible if data exists)
                if (_selectedClient != null)
                  _buildInfoCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _selectedClient!.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.black),
                          onPressed: () {
                            setState(() => _selectedClient = null);
                          },
                        )
                      ],
                    ),
                  ),

                const SizedBox(height: 16),

                // --- PRODUCTS SECTION ---
                // 1. Header Row
                _buildSectionHeader(
                  title: 'PRODUCTS',
                  onAdd: () => _selectProduct(context),
                ),

                // 2. Data List
                if (_items.isNotEmpty)
                  ..._items.map((item) => _buildProductCard(item)).toList(),

                const SizedBox(height: 16),

                // --- OTHER CHARGES SECTION ---
                _buildSectionHeader(
                  title: 'OTHER CHARGE',
                  onAdd: () => _selectOtherCharge(context),
                ),

                if (_otherCharges.isNotEmpty)
                  ..._otherCharges
                      .map((charge) => _buildChargeCard(charge))
                      .toList(),

                const SizedBox(height: 16),

                // --- TERMS SECTION ---
                _buildSectionHeader(
                  title: 'TERMS & CONDITIONS',
                  onAdd: () => _selectTerms(context),
                ),

                if (_selectedTerms.isNotEmpty)
                  _buildInfoCard(
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _selectedTerms
                        .map((term) => Padding(
                              padding: const EdgeInsets.only(bottom: 4.0),
                              child: Text("• ${term.text}"),
                            ))
                        .toList(),
                  )),
              ],
            ),
          ),
          // --- Black Bottom Bar ---
          _buildBottomGenerateBar(),
        ],
      ),
    );
  }

  // --- Helper Widgets ---

  // 1. Header (Date/No)
  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkWell(
                onTap: () => _selectDate(context),
                borderRadius: BorderRadius.circular(4),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Invoice Date',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            DateFormat('dd/MM/yyyy').format(_invoiceDate),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(width: 5),
                          Icon(Icons.calendar_today_outlined,
                              size: 16, color: Colors.grey.shade700),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Invoice No',
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    _invoiceNumber,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
          // Other Info Removed
        ],
      ),
    );
  }

  // 2. Section Header (White Pill with + Button)
  Widget _buildSectionHeader(
      {required String title, required VoidCallback onAdd}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          ),
          InkWell(
            onTap: onAdd,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: Color(0xFF212121),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }

  // 3. Info Card (For displaying added data)
  Widget _buildInfoCard({required Widget child}) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2))
          ]),
      child: child,
    );
  }

  // 4. Product Card (Specific Design)
  Widget _buildProductCard(InvoiceItem item) {
    final index = _items.indexOf(item);
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 5,
                offset: const Offset(0, 2))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.product.name,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.black),
                onPressed: () => _removeItem(index),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Amount",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  Text("TAX (${item.tax}%):",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  Text("Total amount",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                      "${item.quantity} * Rs${item.price.toStringAsFixed(0)} = Rs${(item.price * item.quantity).toStringAsFixed(0)}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  Text(
                      "Rs${(item.price * item.quantity * item.tax / 100).toStringAsFixed(0)}",
                      style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                  Text(
                    "Rs${(item.price * item.quantity * (1 + item.tax / 100)).toStringAsFixed(0)}",
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ],
              )
            ],
          )
        ],
      ),
    );
  }

  // 5. Charge Card (Specific Design)
  Widget _buildChargeCard(OtherCharge charge) {
    final index = _otherCharges.indexOf(charge);
    return _buildInfoCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(charge.description,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              Text("Rs ${charge.amount}",
                  style: TextStyle(color: Colors.grey[600])),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.black),
            onPressed: () => _removeOtherCharge(index),
          ),
        ],
      ),
    );
  }

  // Black Bottom Bar
  Widget _buildBottomGenerateBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Total TAX Included",
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                "Rs ${_grandTotal.toStringAsFixed(0)}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _generateInvoice,
            child: Text(
              isEditing ? 'Update' : 'Generate',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
