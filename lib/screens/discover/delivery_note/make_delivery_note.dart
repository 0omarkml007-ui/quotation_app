import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

// Data Models
import '../../../models/client.dart';
import '../../../models/product.dart';
import '../../../models/delivery_note.dart';
import '../../../models/term.dart';
// (Delivery Note main aam taur par Other Charges nahi hotay, isliye remove kiya hai)

// Providers
import '../../../providers/client_provider.dart';
import '../../../providers/product_provider.dart';
import '../../../providers/terms_provider.dart';
import '../../../providers/business_provider.dart';
import '../../../providers/delivery_note_provider.dart';
import '../../../providers/document_settings_provider.dart';

// Screens
import '../quotation/product_selector_screen.dart';
import '../quotation/customer_selector_screen.dart';
import '../quotation/terms_selector_screen.dart';
import 'delivery_note_list.dart';
import 'add_item_dn_screen.dart';
import '../../../utils/common_widgets.dart';

// --- NAYE IMPORTS (Manage Screens) ---
import 'package:quotation_app1/screens/manage/add_customer_screen.dart';
import 'package:quotation_app1/screens/manage/add_product_screen.dart';
import 'package:quotation_app1/screens/manage/terms_screen.dart';
// ---

class MakeDeliveryNoteScreen extends StatefulWidget {
  final DeliveryNote? dnToEdit;

  const MakeDeliveryNoteScreen({
    super.key,
    this.dnToEdit,
  });

  @override
  State<MakeDeliveryNoteScreen> createState() => _MakeDeliveryNoteScreenState();
}

class _MakeDeliveryNoteScreenState extends State<MakeDeliveryNoteScreen> {
  // Data
  Client? _selectedClient;
  final List<DeliveryNoteItem> _items = [];
  List<Term> _selectedTerms = [];
  final _otherInfoController = TextEditingController();
  String _dnNumber = '';
  DateTime _dnDate = DateTime.now();

  bool get isEditing => widget.dnToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      // Edit Mode
      final dn = widget.dnToEdit!;
      _selectedClient = dn.client;
      _items.addAll(dn.items);
      _selectedTerms = dn.terms;
      _otherInfoController.text = dn.otherInfo;
      _dnNumber = dn.id;
      _dnDate = dn.date;
    } else {
      // Add Mode
      final settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;

      final prefix = settings.deliveryNote.prefix;
      final nextNumber = settings.deliveryNote.startNumber;
      final String formattedNumber = nextNumber.toString().padLeft(3, '0');

      _dnNumber = '$prefix$formattedNumber';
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
      initialDate: _dnDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2101),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF212121), // Dark header
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _dnDate) setState(() => _dnDate = picked);
  }

  // --- Customer Logic (Updated) ---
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

  // --- Product Logic (Updated) ---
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

  // --- Add Item Logic (Duplicate Merge Fixed) ---
  Future<void> _navigateToAddItemScreen(
      BuildContext context, Product product) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AddItemDNScreen(product: product)),
    );
    if (result != null && result is DeliveryNoteItem) {
      setState(() {
        // Check duplicate
        final existingIndex = _items
            .indexWhere((item) => item.product.name == result.product.name);

        if (existingIndex != -1) {
          // Update Quantity
          final existingItem = _items[existingIndex];
          final newQuantity = existingItem.quantity + result.quantity;

          _items[existingIndex] = DeliveryNoteItem(
            product: existingItem.product,
            quantity: newQuantity,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Updated quantity for ${result.product.name}')),
          );
        } else {
          // Add New
          _items.add(result);
        }
      });
    }
  }

  Future<void> _navigateToEditItemScreen(
      BuildContext context, DeliveryNoteItem item, int index) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => AddItemDNScreen(itemToEdit: item)),
    );
    if (result != null && result is DeliveryNoteItem) {
      setState(() {
        _items[index] = result;
      });
    }
  }

  // --- Terms Logic (Updated) ---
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

  void _removeItem(int index) => setState(() {
        _items.removeAt(index);
      });

  void _generateDeliveryNote() async {
    if (_selectedClient == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a customer.')));
      return;
    }
    if (_items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please add at least one item.')));
      return;
    }

    final businessDetails =
        Provider.of<BusinessProvider>(context, listen: false).details;
    final newDN = DeliveryNote(
      id: _dnNumber,
      client: _selectedClient!,
      business: businessDetails,
      items: _items,
      terms: _selectedTerms,
      date: _dnDate,
      otherInfo: _otherInfoController.text,
    );

    final provider = Provider.of<DeliveryNoteProvider>(context, listen: false);
    String message;
    if (isEditing) {
      await provider.updateDeliveryNote(_dnNumber, newDN);
      message = 'Delivery Note updated successfully!';
    } else {
      await provider.addDeliveryNote(newDN);
      message = 'Delivery Note generated and saved!';

      try {
        final settingsProv =
            Provider.of<DocumentSettingsProvider>(context, listen: false);
        final settings = settingsProv.settings;
        settings.deliveryNote.startNumber =
            settings.deliveryNote.startNumber + 1;
        await settingsProv.updateSettings(settings);
      } catch (e) {
        print("Error updating serial number: $e");
      }
    }
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.black));

    Navigator.of(context).popUntil((route) => route.isFirst);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const DeliveryNoteListScreen()),
    );
  }

  // --- UI (Updated to Black Theme) ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Delivery Note' : 'Make Delivery Note'),
        backgroundColor: const Color(0xFF212121), // Dark Header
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
                      Text('D.N. Date',
                          style: TextStyle(
                              color: Colors.grey.shade600, fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            DateFormat('dd/MM/yyyy').format(_dnDate),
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
                  Text('D.N. No',
                      style:
                          TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text(
                    _dnNumber,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          Text('Other Info (e.g. Vehicle No):',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          TextField(
            controller: _otherInfoController,
            decoration: const InputDecoration(
              hintText: null, // Clean Input
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 8, bottom: 8),
            ),
            style: const TextStyle(fontSize: 14),
            maxLines: 2,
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
          side: BorderSide(color: Colors.grey.shade200)),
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
          Divider(height: 1, color: Colors.grey.shade100, thickness: 1),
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
          Divider(height: 1, color: Colors.grey.shade100),
      itemBuilder: (context, index) {
        final item = _items[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(item.product.name,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text('Quantity: ${item.quantity} ${item.product.uom}',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          trailing: PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: Colors.grey.shade400),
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
                style: TextStyle(color: Colors.grey.shade600)),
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
                "Total Items",
                style: TextStyle(color: Colors.white70, fontSize: 11),
              ),
              Text(
                "${_items.length}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _generateDeliveryNote,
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
