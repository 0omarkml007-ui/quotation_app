import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'package:provider/provider.dart';
import 'providers/storage_provider.dart';
import 'providers/client_provider.dart';
import 'providers/product_provider.dart';
import 'providers/business_provider.dart';
import 'providers/terms_provider.dart';
import 'providers/quotation_provider.dart';
import 'providers/invoice_provider.dart';
import 'providers/purchase_order_provider.dart';
import 'providers/proforma_invoice_provider.dart';
import 'providers/delivery_note_provider.dart';
import 'providers/receipt_provider.dart';

// --- YEH NAYI LINE ADD HUI HAI ---
import 'providers/document_settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Storage ko pehle initialize karein (yeh sab se zaroori hai)
  await StorageProvider.initialize();

  // MultiProvider setup
  runApp(
    MultiProvider(
      providers: [
        // Har Provider ko naye siray se banao taake woh storage se load karein
        ChangeNotifierProvider(create: (context) => ClientProvider()),
        ChangeNotifierProvider(create: (context) => ProductProvider()),
        ChangeNotifierProvider(create: (context) => BusinessProvider()),
        ChangeNotifierProvider(create: (context) => TermsProvider()),
        ChangeNotifierProvider(create: (context) => QuotationProvider()),
        ChangeNotifierProvider(create: (context) => InvoiceProvider()),
        ChangeNotifierProvider(create: (context) => PurchaseOrderProvider()),
        ChangeNotifierProvider(create: (context) => ProformaInvoiceProvider()),
        ChangeNotifierProvider(create: (context) => DeliveryNoteProvider()),
        ChangeNotifierProvider(create: (context) => ReceiptProvider()),

        // --- YEH NAYI LINE ADD HUI HAI ---
        ChangeNotifierProvider(create: (context) => DocumentSettingsProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Quotation Manager',
      theme: ThemeData(
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: Colors.white,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          centerTitle: true,
        ),
        inputDecorationTheme: InputDecorationTheme(
          labelStyle: TextStyle(color: Colors.grey.shade600),
          border: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 1.5),
          ),
          contentPadding: const EdgeInsets.symmetric(vertical: 12),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
