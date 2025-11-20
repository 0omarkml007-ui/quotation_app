import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
// <-- Iski zaroorat ab nahi, lekin rehne dein

// --- IMPORTS ---
import 'package:quotation_app1/models/receipt.dart';
import 'package:quotation_app1/models/client.dart';
import 'package:quotation_app1/providers/business_provider.dart';
import 'package:quotation_app1/providers/receipt_provider.dart';
import 'package:quotation_app1/providers/client_provider.dart';
import 'package:quotation_app1/providers/document_settings_provider.dart'; // <-- NAYA IMPORT

// Amount in Words package
import 'package:number_to_words_english/number_to_words_english.dart';

// Screens
import 'receipt_view_screen.dart';
import '../quotation/customer_selector_screen.dart';
import 'package:quotation_app1/screens/manage/add_customer_screen.dart';
// ---

class MakeReceiptScreen extends StatefulWidget {
  final Receipt? receiptToEdit;

  const MakeReceiptScreen({
    Key? key,
    this.receiptToEdit,
  }) : super(key: key);

  @override
  State<MakeReceiptScreen> createState() => _MakeReceiptScreenState();
}

class _MakeReceiptScreenState extends State<MakeReceiptScreen> {
  // --- STATE VARIABLES ---
  final _totalPaidController = TextEditingController();
  final _referenceNoController = TextEditingController();
  final _paymentForController = TextEditingController();

  String _selectedPaymentMode = "Cash";
  String _paidAmountDisplay = "Rs 0";

  Client? _selectedClient;
  DateTime _selectedDate = DateTime.now();
  String _receiptNo = ''; // <-- YEH NAYA ADD HUA HAI
  // ---

  @override
  void initState() {
    super.initState();

    // Edit ki logic
    if (widget.receiptToEdit != null) {
      final receipt = widget.receiptToEdit!;
      _selectedClient = receipt.client;
      _selectedDate = receipt.date;
      _receiptNo = receipt.id; // Edit main purani ID

      _totalPaidController.text = receipt.amount.toString();
      _referenceNoController.text = receipt.id;
      _paymentForController.text = receipt.notes;
      _selectedPaymentMode = receipt.paymentMethod;

      _paidAmountDisplay = "Rs ${receipt.amount.toStringAsFixed(0)}";
    } else {
      // --- YEH NAYI LOGIC HAI (Settings se ID lena) ---
      final settings =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings;
      // Farz kiya hai 'receipt' settings mojood hain
      final prefix = settings.receipt.prefix;
      final nextNumber = settings.receipt.startNumber;
      final String formattedNumber = nextNumber.toString().padLeft(3, '0');
      _receiptNo = '$prefix$formattedNumber';
      // ---
    }

    _totalPaidController.addListener(() {
      setState(() {
        if (_totalPaidController.text.isEmpty) {
          _paidAmountDisplay = "Rs 0";
        } else {
          _paidAmountDisplay = "Rs ${_totalPaidController.text}";
        }
      });
    });
  }

  @override
  void dispose() {
    _totalPaidController.dispose();
    _referenceNoController.dispose();
    _paymentForController.dispose();
    super.dispose();
  }

  // Customer Logic
  void _selectCustomer() async {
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
      setState(() {
        _selectedClient = chosenClient;
      });
    }
  }

  // --- YEH FUNCTION AB MUKAMMAL THEEK HAI ---
  void _generateReceipt() async {
    // <-- ASYNC ADD KIYA
    // 1. Data Check
    if (_totalPaidController.text.isEmpty || _totalPaidController.text == "0") {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter Total Paid amount")),
      );
      return;
    }
    if (_selectedClient == null && widget.receiptToEdit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a customer first")),
      );
      return;
    }

    // 2. Providers se Data Lein
    final businessDetails =
        Provider.of<BusinessProvider>(context, listen: false).details;
    final receiptProvider =
        Provider.of<ReceiptProvider>(context, listen: false);

    // 3. Naya 'Receipt' object banayein
    // final String receiptId = widget.receiptToEdit?.id ?? const Uuid().v4(); // <-- YEH LINE HATA DI
    final double amount = double.tryParse(_totalPaidController.text) ?? 0.0;
    final Client clientToSave = _selectedClient ?? widget.receiptToEdit!.client;

    final newReceipt = Receipt(
      id: _receiptNo, // <-- AB YEH SETTINGS WALI ID ISTEMAL KAREGA
      client: clientToSave,
      business: businessDetails,
      date: _selectedDate,
      amount: amount,
      paymentMethod: _selectedPaymentMode,
      notes: _paymentForController.text.isNotEmpty
          ? _paymentForController.text
          : "N/A",
    );

    // 4. Data ko Save karein
    if (widget.receiptToEdit != null) {
      await receiptProvider.updateReceipt(_receiptNo, newReceipt);
    } else {
      await receiptProvider.addReceipt(newReceipt);

      // --- NAYI LOGIC (SERIAL NUMBER UPDATE) ---
      try {
        final settingsProv =
            Provider.of<DocumentSettingsProvider>(context, listen: false);
        final settings = settingsProv.settings;
        settings.receipt.startNumber = settings.receipt.startNumber + 1;
        await settingsProv.updateSettings(settings); // await add kiya
      } catch (e) {
        print("Error updating receipt serial number: $e");
      }
      // ---
    }

    // 5. Nayi View Screen Kholein
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => ReceiptViewScreen(
          receipt: newReceipt,
        ),
      ),
    );
  }
  // ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.receiptToEdit != null ? "Edit Receipt" : "Make Receipt"),
        elevation: 1,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDateAndReceiptNo(), // <-- YEH FUNCTION UPDATE HO GAYA HAI
            const SizedBox(height: 16),

            // --- CUSTOMER HEADER ---
            _buildSectionHeader(
              title: _selectedClient == null
                  ? "RECEIVED FROM (CUSTOMER)"
                  : _selectedClient!.name.toUpperCase(),
              onIconPressed: _selectCustomer,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8.0, left: 12, right: 12),
              child: Text(
                _selectedClient?.name ??
                    (widget.receiptToEdit?.client.name ?? "Walk-in Customer"),
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700]),
              ),
            ),

            const SizedBox(height: 16),

            // --- PAYMENT HEADER ---
            _buildSectionHeader(
              title: "PAYMENT INFO",
              onIconPressed: () {},
            ),

            // --- FORM FIELDS ---
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    _buildPaymentModeDropdown(),
                    const SizedBox(height: 12),
                    _buildTextFormField(_referenceNoController, "Reference No"),
                    const SizedBox(height: 12),
                    _buildTextFormField(_totalPaidController, "Total Paid",
                        keyboardType: TextInputType.number),
                    const SizedBox(height: 12),
                    _buildTextFormField(_paymentForController, "Payment For"),
                  ],
                ),
              ),
            )
            // ---
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomGenerateBar(),
    );
  }

  // --- Helper Widgets ---

  // --- YEH FUNCTION MUKAMMAL UPDATE HO GAYA HAI ---
  Widget _buildDateAndReceiptNo() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Receipt Date", style: TextStyle(color: Colors.grey[600])),
            Text(
              DateFormat('dd/MM/yyyy').format(_selectedDate),
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        // Receipt No ab yahan nazar aayega
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text("Receipt No", style: TextStyle(color: Colors.grey[600])),
            Text(
              _receiptNo, // Naya variable
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
  // ---

  Widget _buildSectionHeader({
    required String title,
    required VoidCallback onIconPressed,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.add_circle),
            onPressed: onIconPressed,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentModeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _selectedPaymentMode,
      decoration: const InputDecoration(
        labelText: "Payment Mode",
        border: OutlineInputBorder(),
      ),
      items: ["Cash", "Debit Card", "Online Transfer", "Cheque"]
          .map((mode) => DropdownMenuItem(
                value: mode,
                child: Text(mode),
              ))
          .toList(),
      onChanged: (value) {
        if (value != null) {
          setState(() {
            _selectedPaymentMode = value;
          });
        }
      },
    );
  }

  Widget _buildTextFormField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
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
                "Paid Amount",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                _paidAmountDisplay,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          ElevatedButton(
            onPressed: _generateReceipt,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: Text(
              widget.receiptToEdit != null ? "Update" : "Generate",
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

  // Amount in Words
  String _getAmountInWords(String totalPaid) {
    try {
      double amount = double.tryParse(totalPaid) ?? 0.0;
      int amountInt = amount.toInt();

      String words = NumberToWordsEnglish.convert(amountInt);
      String capitalizedWords =
          "${words[0].toUpperCase()}${words.substring(1)}";

      return "$capitalizedWords Rupees Only";
    } catch (e) {
      return "In Words: $totalPaid Rupees Only";
    }
  }
}
