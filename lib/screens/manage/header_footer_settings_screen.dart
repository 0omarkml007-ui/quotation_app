import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'dart:io';

import 'package:image_cropper/image_cropper.dart';

import '../../../models/business_details.dart';
import '../../../providers/business_provider.dart';

class HeaderFooterSettingsScreen extends StatefulWidget {
  const HeaderFooterSettingsScreen({Key? key}) : super(key: key);

  @override
  _HeaderFooterSettingsScreenState createState() =>
      _HeaderFooterSettingsScreenState();
}

class _HeaderFooterSettingsScreenState
    extends State<HeaderFooterSettingsScreen> {
  String? _headerImagePath;
  String? _footerImagePath;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final businessDetails =
        Provider.of<BusinessProvider>(context, listen: false).details;
    _headerImagePath = businessDetails.headerImagePath;
    _footerImagePath = businessDetails.footerImagePath;
  }

  // --- YEH FUNCTION MUKAMMAL UPDATE HO GAYA HAI ---
  Future<void> _pickImage(bool isHeader) async {
    setState(() => _isLoading = true);
    try {
      final XFile? pickedFile =
          await _picker.pickImage(source: ImageSource.gallery);

      if (pickedFile == null) {
        setState(() => _isLoading = false);
        return;
      }

      final CroppedFile? croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,

        // Yeh parameters ab sahi jagah par hain
        maxWidth: 1200,
        maxHeight: 200,
        aspectRatio:
            const CropAspectRatio(ratioX: 6, ratioY: 1), // 1200/200 = 6:1

        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: 'Crop Image (1200x200)',
            toolbarColor: Theme.of(context).primaryColor,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.ratio16x9,
            // --- lockAspectRatio: true, YAHAN SE HATA DIYA GAYA HAI ---
          ),
          IOSUiSettings(
            title: 'Crop Image (1200x200)',
            // --- lockAspectRatio: true, YAHAN SE HATA DIYA GAYA HAI ---
          ),
        ],
      );

      if (croppedFile == null) {
        setState(() => _isLoading = false);
        return;
      }

      final Directory appDir = await getApplicationDocumentsDirectory();
      final String fileName = path.basename(croppedFile.path);
      final String savedImagePath = '${appDir.path}/$fileName';

      final File savedImage = await File(croppedFile.path).copy(savedImagePath);

      setState(() {
        if (isHeader) {
          _headerImagePath = savedImage.path;
        } else {
          _footerImagePath = savedImage.path;
        }
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }
  // --- YAHAN TAK ---

  void _updateSettings() {
    final businessProvider =
        Provider.of<BusinessProvider>(context, listen: false);

    final BusinessDetails oldDetails = businessProvider.details;

    final BusinessDetails newDetails = BusinessDetails(
      businessName: oldDetails.businessName,
      contactName: oldDetails.contactName,
      email: oldDetails.email,
      mobile: oldDetails.mobile,
      address1: oldDetails.address1,
      address2: oldDetails.address2,
      otherInfo: oldDetails.otherInfo,
      taxLabel: oldDetails.taxLabel,
      taxNumber: oldDetails.taxNumber,
      businessCategory: oldDetails.businessCategory,
      paymentDetails: oldDetails.paymentDetails,
      logoPath: oldDetails.logoPath,
      signaturePath: oldDetails.signaturePath,
      headerImagePath: _headerImagePath,
      footerImagePath: _footerImagePath,
    );

    businessProvider.updateDetails(newDetails);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Templates Updated!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Header Footer Settings'),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_circle_outline, color: Colors.red),
            onPressed: () {
              // TODO: Help video
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              const Text(
                'Header Image:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildImagePickerCard(
                isHeader: true,
                imagePath: _headerImagePath,
                hint:
                    'Header Image must be PNG or JPEG, follow strictly 1200px by 200px or 6:1 aspect ratio.',
              ),
              const SizedBox(height: 24),
              const Text(
                'Footer Image:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildImagePickerCard(
                isHeader: false,
                imagePath: _footerImagePath,
                hint:
                    'Footer Image must be PNG or JPEG, follow strictly 1200px by 200px or 6:1 aspect ratio.',
              ),
              const SizedBox(height: 24),
              const Text(
                'Preview:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildPreview(),
              const SizedBox(height: 16),
              Text(
                'Note: The selected header and footer images will be applied to Quotation, Invoice, and Proforma Invoice documents. Please ensure the images are correctly formatted for optimal display.',
                style: TextStyle(color: Colors.grey[600], fontSize: 13),
              ),
              const SizedBox(height: 100),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: _updateSettings,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          child: const Text('Update'),
        ),
      ),
    );
  }

  // --- Helper Widgets ---

  Widget _buildImagePickerCard({
    required bool isHeader,
    required String? imagePath,
    required String hint,
  }) {
    Widget content;

    String? pathToShow = imagePath;

    if (isHeader && _headerImagePath != null) {
      pathToShow = _headerImagePath;
    } else if (!isHeader && _footerImagePath != null) {
      pathToShow = _footerImagePath;
    }

    if (pathToShow != null && File(pathToShow).existsSync()) {
      content = Image.file(
        File(pathToShow),
        fit: BoxFit.contain,
      );
    } else {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.upload_file, size: 40, color: Colors.grey[700]),
          const SizedBox(height: 8),
          const Text(
            'Upload Image',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      );
    }

    return InkWell(
      onTap: () => _pickImage(isHeader),
      child: Card(
        elevation: 2,
        child: Container(
          height: 150,
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: content,
              ),
              const SizedBox(height: 8),
              Text(
                hint,
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey[600], fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview() {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(border: Border.all(color: Colors.grey[300]!)),
        child: Column(
          children: [
            // --- 1. Header Image (Dynamic) ---
            if (_headerImagePath != null &&
                File(_headerImagePath!).existsSync())
              Image.file(
                File(_headerImagePath!),
                width: double.infinity,
                fit: BoxFit.contain,
              )
            else
              Container(
                height: 60,
                width: double.infinity,
                color: Colors.grey[100],
                child: Center(
                    child: Text('Header Preview',
                        style: TextStyle(color: Colors.grey[500]))),
              ),

            // --- 2. Sample Body (Placeholder) ---
            Container(
              height: 150,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Center(
                child: Text(
                  '[Your document content (items, totals, etc.) will appear here]',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.grey[500], fontStyle: FontStyle.italic),
                ),
              ),
            ),

            // --- 3. Footer Image (Dynamic) ---
            if (_footerImagePath != null &&
                File(_footerImagePath!).existsSync())
              Image.file(
                File(_footerImagePath!),
                width: double.infinity,
                fit: BoxFit.contain,
              )
            else
              Container(
                height: 60,
                width: double.infinity,
                color: Colors.grey[100],
                child: Center(
                    child: Text('Footer Preview',
                        style: TextStyle(color: Colors.grey[500]))),
              ),
          ],
        ),
      ),
    );
  }
}
