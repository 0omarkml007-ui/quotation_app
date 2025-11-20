import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_contacts/flutter_contacts.dart'; // Contact picker ke liye
import '../../models/client.dart';
import '../../providers/client_provider.dart';

class AddCustomerScreen extends StatefulWidget {
  final Client? clientToEdit;
  final int? editIndex;

  const AddCustomerScreen({
    super.key,
    this.clientToEdit,
    this.editIndex,
  });

  @override
  State<AddCustomerScreen> createState() => _AddCustomerScreenState();
}

class _AddCustomerScreenState extends State<AddCustomerScreen> {
  final _nameController = TextEditingController();
  final _companyController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _address3Controller =
      TextEditingController(); // <-- YEH LINE ADD KI HAI
  final _otherInfoController = TextEditingController();

  // Shipping details (alag section ke liye)
  final _shippingAddressController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  bool get isEditing => widget.clientToEdit != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      final client = widget.clientToEdit!;
      _nameController.text = client.name;
      _companyController.text = client.companyName;
      _emailController.text = client.email;
      _mobileController.text = client.mobile;
      _address1Controller.text = client.billingAddress;
      // _address2Controller.text = ...;
      // _address3Controller.text = ...;
      _shippingAddressController.text = client.shippingAddress;
      _otherInfoController.text = client.otherInfo;
    }
  }

  // --- CONTACT PICKER LOGIC ---
  Future<void> _pickContact() async {
    if (await FlutterContacts.requestPermission()) {
      final contact = await FlutterContacts.openExternalPick();

      if (contact != null) {
        setState(() {
          _nameController.text = contact.displayName;

          if (contact.phones.isNotEmpty) {
            _mobileController.text = contact.phones.first.number;
          }

          if (contact.emails.isNotEmpty) {
            _emailController.text = contact.emails.first.address;
          }

          if (contact.organizations.isNotEmpty) {
            _companyController.text = contact.organizations.first.company;
          }
        });
      }
    }
  }
  // ---------------------------

  void _saveOrUpdateCustomer() {
    if (_formKey.currentState!.validate()) {
      // Billing address combine kar lein agar alag alag fields hain
      String fullBillingAddress = _address1Controller.text;
      if (_address2Controller.text.isNotEmpty) {
        fullBillingAddress += ", ${_address2Controller.text}";
      }
      if (_address3Controller.text.isNotEmpty) {
        fullBillingAddress += ", ${_address3Controller.text}";
      }

      final newClient = Client(
        name: _nameController.text,
        companyName: _companyController.text,
        mobile: _mobileController.text,
        email: _emailController.text,
        billingAddress: fullBillingAddress,
        shippingAddress: _shippingAddressController.text,
        otherInfo: _otherInfoController.text,
      );

      if (isEditing) {
        Provider.of<ClientProvider>(context, listen: false)
            .updateClient(widget.editIndex!, newClient);
      } else {
        Provider.of<ClientProvider>(context, listen: false)
            .addClient(newClient);
      }
      Navigator.pop(context);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _address3Controller.dispose(); // <-- Ab yeh error nahi dega
    _otherInfoController.dispose();
    _shippingAddressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF212121),
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Customer' : 'Add Customer'),
        backgroundColor: const Color(0xFF212121),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[100],
        height: double.infinity,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                  controller: _nameController,
                  labelText: 'Name',
                  validator: (value) => value == null || value.isEmpty
                      ? 'Name is required'
                      : null,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.perm_contact_calendar_outlined,
                        color: Colors.black54),
                    onPressed: _pickContact,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _companyController,
                  labelText: 'Company Name',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _emailController,
                  labelText: 'Email',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _mobileController,
                  labelText: 'Mobile',
                  keyboardType: TextInputType.phone,
                  validator: (value) => value == null || value.isEmpty
                      ? 'Mobile is required'
                      : null,
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _address1Controller,
                  labelText: 'Address 1',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _address2Controller,
                  labelText: 'Address 2',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  // Address 3 field add kar diya (optional)
                  controller: _address3Controller,
                  labelText: 'Address 3',
                ),
                const SizedBox(height: 12),
                _buildTextField(
                  controller: _otherInfoController,
                  labelText: 'Other Info',
                ),
                const SizedBox(height: 24),
                const Text(
                  'Shipping Details',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: TextFormField(
                    controller: _shippingAddressController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'Shipping Address',
                      hintText: 'Shipping Address',
                      contentPadding: EdgeInsets.all(16),
                      border: InputBorder.none,
                      labelStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: _saveOrUpdateCustomer,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF212121),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: Text(isEditing ? 'Update' : 'Add'),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    Widget? suffixIcon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(12),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: validator,
        decoration: InputDecoration(
          labelText: labelText,
          labelStyle: const TextStyle(color: Colors.grey),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}
