// lib/screens/manage/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';
import 'dart:convert';
import 'dart:typed_data';

import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';

// Screens
import 'business_screen.dart';
import 'contact_us.dart';
import 'date_currency_settings_screen.dart';
import 'quotation_settings_screen.dart';
import 'invoice_settings_screen.dart';
import 'purchase_order_settings_screen.dart';
import 'proforma_invoice_settings_screen.dart';
import 'delivery_note_settings_screen.dart';
import 'receipt_settings_screen.dart';
import 'header_footer_settings_screen.dart';
import 'download_reports_screen.dart'; // <-- YEH NAYI LINE ADD HUI HAI

// Saare providers
import '../../providers/business_provider.dart';
import '../../providers/client_provider.dart';
import '../../providers/product_provider.dart';
import '../../providers/terms_provider.dart';
import '../../providers/quotation_provider.dart';
import '../../providers/invoice_provider.dart';
import '../../providers/purchase_order_provider.dart';
import '../../providers/proforma_invoice_provider.dart';
import '../../providers/delivery_note_provider.dart';
import '../../providers/receipt_provider.dart';
import '../../providers/document_settings_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isBackingUp = false;
  bool _isRestoring = false;
  bool _isClearing = false;

  final String _androidAppId =
      "com.intsig.camscanner"; // TODO: Apna Play Store ID yahan daalein
  final String _iosAppId =
      "388627783"; // TODO: Apna Apple App Store ID yahan daalein
  final String _shareMessage =
      "Check out this amazing Quotation & Invoice maker app!"; // TODO: Apna share message yahan daalein

  // --- 1. BACKUP DATA ---
  Future<void> _backupData() async {
    if (!mounted) return;
    setState(() => _isBackingUp = true);
    try {
      final context = this.context;
      final docSettingsData =
          Provider.of<DocumentSettingsProvider>(context, listen: false)
              .settings
              .toJson();
      final businessData = Provider.of<BusinessProvider>(context, listen: false)
          .details
          .toJson();
      final clientsData = Provider.of<ClientProvider>(context, listen: false)
          .customerList
          .map((e) => e.toJson())
          .toList();
      final productsData = Provider.of<ProductProvider>(context, listen: false)
          .productList
          .map((e) => e.toJson())
          .toList();
      final termsData = Provider.of<TermsProvider>(context, listen: false)
          .termsList
          .map((e) => e.toJson())
          .toList();
      final quotationsData =
          Provider.of<QuotationProvider>(context, listen: false)
              .quotationList
              .map((e) => e.toJson())
              .toList();
      final invoicesData = Provider.of<InvoiceProvider>(context, listen: false)
          .invoiceList
          .map((e) => e.toJson())
          .toList();
      final poData = Provider.of<PurchaseOrderProvider>(context, listen: false)
          .poList
          .map((e) => e.toJson())
          .toList();
      final piData =
          Provider.of<ProformaInvoiceProvider>(context, listen: false)
              .piList
              .map((e) => e.toJson())
              .toList();
      final dnData = Provider.of<DeliveryNoteProvider>(context, listen: false)
          .dnList
          .map((e) => e.toJson())
          .toList();
      final receiptData = Provider.of<ReceiptProvider>(context, listen: false)
          .receiptList
          .map((e) => e.toJson())
          .toList();

      final Map<String, dynamic> backupData = {
        'version': 1,
        'doc_settings': docSettingsData,
        'business': businessData,
        'clients': clientsData,
        'products': productsData,
        'terms': termsData,
        'quotations': quotationsData,
        'invoices': invoicesData,
        'purchase_orders': poData,
        'proforma_invoices': piData,
        'delivery_notes': dnData,
        'receipts': receiptData,
      };
      final String backupJson = jsonEncode(backupData);
      final Uint8List backupBytes = utf8.encode(backupJson);
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Please select an output file:',
        fileName: 'quotation_app_backup.json',
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: backupBytes,
      );
      _showSuccessDialog('Backup Successful!', 'Your data has been saved.');
    } catch (e) {
      _showErrorDialog('Backup Failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isBackingUp = false);
    }
  }

  // --- 2. RESTORE DATA ---
  Future<void> _restoreData() async {
    if (!mounted) return;
    setState(() => _isRestoring = true);
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        final String backupJson = await file.readAsString();
        final Map<String, dynamic> backupData = jsonDecode(backupJson);
        final bool confirmed = await _showConfirmationDialog(
          'Confirm Restore',
          'This will overwrite all current data. Are you sure you want to continue?',
        );
        if (!confirmed) {
          if (mounted) setState(() => _isRestoring = false);
          return;
        }
        final context = this.context;
        if (backupData.containsKey('doc_settings')) {
          await Provider.of<DocumentSettingsProvider>(context, listen: false)
              .restoreData(backupData['doc_settings']);
        }
        await Provider.of<BusinessProvider>(context, listen: false)
            .restoreData(backupData['business']);
        await Provider.of<ClientProvider>(context, listen: false)
            .restoreData(backupData['clients']);
        await Provider.of<ProductProvider>(context, listen: false)
            .restoreData(backupData['products']);
        await Provider.of<TermsProvider>(context, listen: false)
            .restoreData(backupData['terms']);
        await Provider.of<QuotationProvider>(context, listen: false)
            .restoreData(backupData['quotations']);
        await Provider.of<InvoiceProvider>(context, listen: false)
            .restoreData(backupData['invoices']);
        await Provider.of<PurchaseOrderProvider>(context, listen: false)
            .restoreData(backupData['purchase_orders']);
        await Provider.of<ProformaInvoiceProvider>(context, listen: false)
            .restoreData(backupData['proforma_invoices']);
        await Provider.of<DeliveryNoteProvider>(context, listen: false)
            .restoreData(backupData['delivery_notes']);
        await Provider.of<ReceiptProvider>(context, listen: false)
            .restoreData(backupData['receipts']);
        _showSuccessDialog(
            'Restore Successful!', 'All data has been restored.');
      }
    } catch (e) {
      _showErrorDialog('Restore Failed: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  // --- 3. CLEAR ALL DATA ---
  Future<void> _clearAllData() async {
    if (!mounted) return;
    final bool confirmed1 = await _showConfirmationDialog(
      'Confirm Delete',
      'Are you sure you want to delete ALL app data? This action is permanent and cannot be undone.',
    );
    if (!confirmed1) return;
    final bool confirmed2 = await _showConfirmationDialog(
      'FINAL WARNING',
      'This is your last chance. Tapping "Confirm" will erase everything. Are you absolutely sure?',
    );
    if (!confirmed2) return;
    setState(() => _isClearing = true);
    try {
      final context = this.context;
      await Provider.of<DocumentSettingsProvider>(context, listen: false)
          .clearAllData();
      await Provider.of<BusinessProvider>(context, listen: false)
          .clearAllData();
      await Provider.of<ClientProvider>(context, listen: false).clearAllData();
      await Provider.of<ProductProvider>(context, listen: false).clearAllData();
      await Provider.of<TermsProvider>(context, listen: false).clearAllData();
      await Provider.of<QuotationProvider>(context, listen: false)
          .clearAllData();
      await Provider.of<InvoiceProvider>(context, listen: false).clearAllData();
      await Provider.of<PurchaseOrderProvider>(context, listen: false)
          .clearAllData();
      await Provider.of<ProformaInvoiceProvider>(context, listen: false)
          .clearAllData();
      await Provider.of<DeliveryNoteProvider>(context, listen: false)
          .clearAllData();
      await Provider.of<ReceiptProvider>(context, listen: false).clearAllData();
      _showSuccessDialog(
          'Data Cleared', 'All app data has been successfully deleted.');
    } catch (e) {
      _showErrorDialog('Failed to clear data: ${e.toString()}');
    } finally {
      if (mounted) setState(() => _isClearing = false);
    }
  }

  // --- 4. RATE APP ---
  Future<void> _rateApp() async {
    try {
      final String appId = Platform.isAndroid ? _androidAppId : _iosAppId;
      final String urlString = Platform.isAndroid
          ? 'market://details?id=$appId'
          : 'https://apps.apple.com/app/id$appId';
      final Uri url = Uri.parse(urlString);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        _showErrorDialog("Could not open app store.");
      }
    } catch (e) {
      _showErrorDialog("Could not launch store link: $e");
    }
  }

  // --- 5. SHARE APP ---
  Future<void> _shareApp() async {
    try {
      final String appId = Platform.isAndroid ? _androidAppId : _iosAppId;
      final String storeLink = Platform.isAndroid
          ? 'https://play.google.com/store/apps/details?id=$appId'
          : 'https://apps.apple.com/app/id$appId';
      await Share.share('$_shareMessage\n\n$storeLink');
    } catch (e) {
      _showErrorDialog("Could not open share dialog: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // --- SECTION 1: APP ---
          _buildSectionHeader('App'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  title: 'Business Info',
                  icon: Icons.business_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const BusinessScreen()));
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- SECTION 2: DOCUMENT SETTING ---
          _buildSectionHeader('Document Setting'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  title: 'Quotation Settings',
                  icon: Icons.settings_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const QuotationSettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Invoice Settings',
                  icon: Icons.settings_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const InvoiceSettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Purchase Order Settings',
                  icon: Icons.settings_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const PurchaseOrderSettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Proforma Invoice Settings',
                  icon: Icons.settings_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const ProformaInvoiceSettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Delivery Note Settings',
                  icon: Icons.settings_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const DeliveryNoteSettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Receipt Settings',
                  icon: Icons.settings_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const ReceiptSettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Date & Currency',
                  icon: Icons.calendar_today_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const DateCurrencySettingsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),

                // --- YEH BUTTON AB UPDATE HO GAYA HAI ---
                _buildSettingsTile(
                    title: 'Download Reports',
                    icon: Icons.bar_chart_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const DownloadReportsScreen(), // <-- 'const' wapis add kar diya hai
                        ),
                      );
                    }),
                // ---

                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                    title: 'Header Footer Template',
                    icon: Icons.design_services_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const HeaderFooterSettingsScreen(),
                        ),
                      );
                    }),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Backup Data',
                  icon: Icons.cloud_upload_outlined,
                  isLoading: _isBackingUp,
                  onTap: _isBackingUp ? null : _backupData,
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Restore Data',
                  icon: Icons.cloud_download_outlined,
                  isLoading: _isRestoring,
                  onTap: _isRestoring ? null : _restoreData,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- SECTION 3: SUPPORT ---
          _buildSectionHeader('Support'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  title: 'Contact Us',
                  icon: Icons.contact_mail_outlined,
                  onTap: () {
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ContactUsScreen()));
                  },
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Rate this App',
                  icon: Icons.star_border_outlined,
                  onTap: _rateApp,
                ),
                const Divider(height: 1, indent: 16),
                _buildSettingsTile(
                  title: 'Share App',
                  icon: Icons.share_outlined,
                  onTap: _shareApp,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // --- SECTION 4: DANGER ZONE ---
          _buildSectionHeader('Danger Zone'),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.red.shade300, width: 1),
            ),
            child: Column(
              children: [
                _buildSettingsTile(
                  title: 'Clear All Data',
                  icon: Icons.delete_forever_outlined,
                  titleColor: Colors.red.shade700,
                  iconColor: Colors.red.shade700,
                  isLoading: _isClearing,
                  onTap: _isClearing ? null : _clearAllData,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- Helper Widgets (UI ke liye) ---

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          color: Colors.grey.shade700,
          fontWeight: FontWeight.w600,
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildSettingsTile({
    required String title,
    required IconData icon,
    bool isLoading = false,
    required VoidCallback? onTap,
    Color titleColor = Colors.black,
    Color iconColor = Colors.black87,
  }) {
    return ListTile(
      leading: Icon(icon, color: iconColor, size: 22),
      title: Text(title,
          style: TextStyle(
              fontWeight: FontWeight.w500, fontSize: 16, color: titleColor)),
      trailing: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            )
          : (onTap != null
              ? Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.grey.shade600)
              : null),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
    );
  }

  // --- Helper Dialogs ---
  void _showErrorDialog(String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
              child: const Text('OK'), onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  void _showSuccessDialog(String title, String message) {
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
              child: const Text('OK'), onPressed: () => Navigator.pop(ctx)),
        ],
      ),
    );
  }

  Future<bool> _showConfirmationDialog(String title, String message) async {
    if (!mounted) return false;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(ctx, false),
          ),
          TextButton(
            child: const Text('Confirm', style: TextStyle(color: Colors.red)),
            onPressed: () => Navigator.pop(ctx, true),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}
