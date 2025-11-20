import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// Data Models
import '../../../models/client.dart';
import '../../../models/product.dart';
import '../../../models/proforma_invoice.dart';
import '../../../models/quotation.dart' hide OtherCharge;
import '../../../models/term.dart';
import '../../../models/other_charge.dart';

// Providers
import '../../../providers/client_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/terms_provider.dart';
import '../../../providers/business_provider.dart';
import '../../../providers/proforma_invoice_provider.dart';
import '../../../providers/document_settings_provider.dart';

// Screens
import '../quotation/product_selector_screen.dart';
import '../quotation/customer_selector_screen.dart';
import '../quotation/terms_selector_screen.dart';
import 'proforma_invoice_list.dart';
import '../quotation/add_item_screen.dart';
import '../../../utils/common_widgets.dart';
import 'proforma_invoice_view_screen.dart';

// Imports
import 'package:quotation_app1/screens/manage/add_customer_screen.dart';
import 'package:quotation_app1/screens/manage/add_product_screen.dart';
import 'package:quotation_app1/screens/manage/terms_screen.dart';

class MakeProformaInvoiceScreen extends StatefulWidget {
  final ProformaInvoice? piToEdit;

  const MakeProformaInvoiceScreen({
    super.key,
    this.piToEdit,
  });

  @override
  State<MakeProformaInvoiceScreen> createState() =>
      _MakeProformaInvoiceScreenState();
}

class _MakeProformaInvoiceScreenState extends State<MakeProformaInvoiceScreen> {
  // Data
  Client? _selectedClient;
  final List<ProformaInvoiceItem> _items = [];
  final List<OtherCharge> _otherCharges = [];
  List<Term> _selectedTerms = [];
  String _piNumber = '';
  DateTime _piDate = DateTime.now();

  // Totals
  double _subtotal = 0.0,
      _totalTax = 0.0,
      _otherChargesTotal = 0.0,
      _grandTotal = 0.0;

  bool get isEditing => widget.piToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final pi = widget.piToEdit!;
      _selectedClient = pi.client;
      _items.addAll(pi.items);
      _otherCharges.addAll(pi.otherCharges);
      _selectedTerms = pi.terms;
      _piNumber = pi.id;
      _piDate = pi.date;
      _calculateTotals();
    } else {
      final settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;

      final prefix = settings.proformaInvoice.prefix;
      final nextNumber = settings.proformaInvoice.startNumber;
      final String formattedNumber = nextNumber.toString().padLeft(3, '0');

      _piNumber = '$prefix$formattedNumber';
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
      initialDate: _piDate,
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
    if (picked != null && picked != _piDate) setState(() => _piDate = picked);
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
      MaterialPageRoute(builder: (context) => AddItemScreen(product: product)),
    );
    if (result != null && result is QuotationItem) {
      setState(() {
        // Check duplicate
        final existingIndex = _items
            .indexWhere((item) => item.product.name == result.product.name);

        if (existingIndex != -1) {
          // Update Quantity
          final existingItem = _items[existingIndex];
          final newQuantity = existingItem.quantity + result.quantity;

          _items[existingIndex] = ProformaInvoiceItem(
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
          // Add New
          _items.add(ProformaInvoiceItem(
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
      BuildContext context, ProformaInvoiceItem item, int index) async {
    final itemToEdit = QuotationItem(
      product: item.product,
      quantity: item.quantity,
      price: item.price,
      tax: item.tax,
    );
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AddItemScreen(itemToEdit: itemToEdit)),
    );
    if (result != null && result is QuotationItem) {
      setState(() {
        _items[index] = ProformaInvoiceItem(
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
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: descController,
              decoration: const InputDecoration(
                  labelText: 'Description', hintText: 'e.g. Delivery')),
          TextField(
              controller: amountController,
              decoration: const InputDecoration(
                  labelText: 'Amount', hintText: 'e.g. 500'),
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true)),
        ]),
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
                Navigator.pop(
                    ctx, OtherCharge(description: desc, amount: amount));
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
      if (selectedList != null) setState(() => _selectedTerms = selectedList);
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

  void _removeItem(int index) => setState(() {
        _items.removeAt(index);
        _calculateTotals();
      });
  void _removeOtherCharge(int index) => setState(() {
        _otherCharges.removeAt(index);
        _calculateTotals();
      });

  void _generateProformaInvoice() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a customer.')));
      return;
    }
    if (_items.isEmpty && _otherCharges.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please add at least one item or charge.')));
      return;
    }

    final businessDetails =
        Provider.of<BusinessProvider>(context, listen: false).details;
    final newPI = ProformaInvoice(
      id: _piNumber,
      client: _selectedClient!,
      business: businessDetails,
      items: _items,
      otherCharges: _otherCharges,
      terms: _selectedTerms,
      date: _piDate,
      subtotal: _subtotal,
      totalTax: _totalTax,
      grandTotal: _grandTotal,
      otherInfo: "",
    );

    final provider =
        Provider.of<ProformaInvoiceProvider>(context, listen: false);
    String message;
    if (isEditing) {
      await provider.updateProformaInvoice(_piNumber, newPI);
      message = 'Proforma Invoice updated successfully!';
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.black));
      Navigator.of(context).popUntil((route) => route.isFirst);
      Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => const ProformaInvoiceListScreen()),
      );
    } else {
      await provider.addProformaInvoice(newPI);
      message = 'Proforma Invoice generated and saved!';

      try {
        final settingsProv =
            Provider.of<DocumentSettingsProvider>(context, listen: false);
        final settings = settingsProv.settings;
        settings.proformaInvoice.startNumber =
            settings.proformaInvoice.startNumber + 1;
        await settingsProv.updateSettings(settings);
      } catch (e) {
        print("Error updating serial number: $e");
      }

      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message), backgroundColor: Colors.black));

      Navigator.pop(context);
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>
              ProformaInvoiceViewScreen(pi: newPI), // <-- 'pi' PARAMETER FIXED
        ),
      );
    }
  }

  // --- UI (Fixed Colors) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title:
            Text(isEditing ? 'Edit Proforma Invoice' : 'Make Proforma Invoice'),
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

                // Customer Card
                _buildSectionCard(
                  title: _selectedClient == null
                      ? 'TO (CUSTOMER)'
                      : _selectedClient!.name.toUpperCase(),
                  onAdd: () => _selectCustomer(context),
                  child: _selectedClient == null
                      ? _buildAddButton(
                          title: 'Select a Customer',
                          icon: Icons.person_add_alt_1)
                      : CustomerTileWidget(client: _selectedClient!),
                ),

                const SizedBox(height: 16),

                // Product Card
                _buildSectionCard(
                  title: 'PRODUCTS',
                  onAdd: () => _selectProduct(context),
                  child: _items.isEmpty
                      ? _buildAddButton(
                          title: 'Add a Product',
                          icon: Icons.inventory_2_outlined)
                      : _buildItemsList(),
                ),

                const SizedBox(height: 16),
                _buildSectionCard(
                  title: 'OTHER CHARGE',
                  onAdd: () => _selectOtherCharge(context),
                  child: _otherCharges.isEmpty
                      ? _buildAddButton(
                          title: 'Add Other Charge',
                          icon: Icons.attach_money_outlined)
                      : _buildOtherChargesList(),
                ),
                const SizedBox(height: 16),

                // Terms Card
                _buildSectionCard(
                  title: 'TERMS & CONDITIONS',
                  onAdd: () => _selectTerms(context),
                  child: _selectedTerms.isEmpty
                      ? _buildAddButton(
                          title: 'Select Terms', icon: Icons.gavel_outlined)
                      : _buildTermsList(),
                ),
              ],
            ),
          ),
          // Black Bottom Bar
          _buildBottomGenerateBar(),
        ],
      ),
    );
  }

  // --- Helper Widgets ---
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
                      Text('P.I. Date',
                          style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12)), // <-- Fixed shade
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            DateFormat('dd/MM/yyyy').format(_piDate),
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(width: 5),
                          Icon(Icons.calendar_today_outlined,
                              size: 16,
                              color: Colors.grey[700]), // <-- Fixed shade
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('P.I. No',
                      style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 12)), // <-- Fixed shade
                  const SizedBox(height: 4),
                  Text(
                    _piNumber,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard(
      {required String title,
      required Widget child,
      required VoidCallback? onAdd}) {
    final isAddButton = child is AddButtonWidget;
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: Colors.grey[200]!)), // <-- Fixed shade
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding:
              const EdgeInsets.only(left: 16, right: 8, top: 12, bottom: 8),
          child:
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87)),
            if (onAdd != null)
              IconButton(
                  icon: const Icon(Icons.add_circle,
                      color: Colors.black, size: 28),
                  onPressed: onAdd,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints()),
          ]),
        ),
        if (!isAddButton)
          Divider(
              height: 1,
              color: Colors.grey[100]!,
              thickness: 1), // <-- Fixed shade
        Padding(
          padding: isAddButton ? EdgeInsets.zero : const EdgeInsets.all(16.0),
          child: child,
        ),
      ]),
    );
  }

  Widget _buildAddButton({required String title, required IconData icon}) {
    return AddButtonWidget(
      title: title,
      icon: icon,
      onTap: () {
        if (title == 'Select a Customer') _selectCustomer(context);
        if (title == 'Add a Product') _selectProduct(context);
        if (title == 'Add Other Charge') _selectOtherCharge(context);
        if (title == 'Select Terms') _selectTerms(context);
      },
    );
  }

  Widget _buildItemsList() {
    return ListView.separated(
      itemCount: _items.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (ctx, index) =>
          Divider(height: 1, color: Colors.grey[100]!), // <-- Fixed shade
      itemBuilder: (context, index) {
        final item = _items[index];
        final itemTotal = item.price * item.quantity;
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(item.product.name,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(
              '${item.quantity} ${item.product.uom} x ${item.price} = ${itemTotal.toStringAsFixed(0)}',
              style: TextStyle(
                  color: Colors.grey[600], fontSize: 13)), // <-- Fixed shade
          trailing: PopupMenuButton<String>(
            icon: Icon(Icons.more_vert,
                color: Colors.grey[400]), // <-- Fixed shade
            onSelected: (String value) {
              if (value == 'edit') {
                _navigateToEditItemScreen(context, item, index);
              } else if (value == 'delete') _removeItem(index);
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              const PopupMenuItem<String>(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit_outlined, size: 20),
                    SizedBox(width: 8),
                    Text('Edit')
                  ])),
              const PopupMenuItem<String>(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete_outline, color: Colors.red, size: 20),
                    SizedBox(width: 8),
                    Text('Delete', style: TextStyle(color: Colors.red))
                  ])),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOtherChargesList() {
    return ListView.separated(
      itemCount: _otherCharges.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (ctx, index) =>
          Divider(height: 1, color: Colors.grey[100]!), // <-- Fixed shade
      itemBuilder: (context, index) {
        final charge = _otherCharges[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(charge.description,
              style: const TextStyle(fontWeight: FontWeight.w500)),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('Rs. ${charge.amount.toStringAsFixed(0)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            IconButton(
              icon: Icon(Icons.delete_outline,
                  color: Colors.red.shade300, size: 20),
              onPressed: () => _removeOtherCharge(index),
            ),
          ]),
        );
      },
    );
  }

  Widget _buildTermsList() {
    return ListView.builder(
      itemCount: _selectedTerms.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final term = _selectedTerms[index];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${index + 1}. ',
                style: TextStyle(color: Colors.grey[600])), // <-- Fixed shade
            Expanded(
                child: Text(term.text,
                    style:
                        const TextStyle(color: Colors.black87, fontSize: 13))),
          ]),
        );
      },
    );
  }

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
            onPressed: _generateProformaInvoice,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              isEditing ? 'Update' : 'Generate',
              style: const TextStyle(
                color: Colors.black,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
