import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/business_details.dart';
import '../../providers/business_provider.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'signature_pad_screen.dart';

class BusinessScreen extends StatefulWidget {
  const BusinessScreen({super.key});

  @override
  State<BusinessScreen> createState() => _BusinessScreenState();
}

class _BusinessScreenState extends State<BusinessScreen> {
  final _formKey = GlobalKey<FormState>();
  final _businessNameController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _mobileController = TextEditingController();
  final _address1Controller = TextEditingController();
  final _address2Controller = TextEditingController();
  final _address3Controller = TextEditingController();
  final _otherInfoController = TextEditingController();
  final _taxLabelController = TextEditingController();
  final _taxNumberController = TextEditingController();
  final _businessCategoryController = TextEditingController();
  final _bankAccountNameController = TextEditingController();
  final _bankAccountNumberController = TextEditingController();
  final _bankNameController = TextEditingController();

  String? _logoPath;
  String? _signaturePath;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadBusinessDetails();
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _contactNameController.dispose();
    _emailController.dispose();
    _mobileController.dispose();
    _address1Controller.dispose();
    _address2Controller.dispose();
    _address3Controller.dispose();
    _otherInfoController.dispose();
    _taxLabelController.dispose();
    _taxNumberController.dispose();
    _businessCategoryController.dispose();
    _bankAccountNameController.dispose();
    _bankAccountNumberController.dispose();
    _bankNameController.dispose();
    super.dispose();
  }

  void _loadBusinessDetails() {
    final businessProvider =
        Provider.of<BusinessProvider>(context, listen: false);
    final details = businessProvider.details;

    _businessNameController.text = details.businessName;
    _contactNameController.text = details.contactName;
    _emailController.text = details.email;
    _mobileController.text = details.mobile;
    _address1Controller.text = details.address1;
    _address2Controller.text = details.address2;
    _address3Controller.text = details.address3;
    _otherInfoController.text = details.otherInfo;
    _taxLabelController.text = details.taxLabel;
    _taxNumberController.text = details.taxNumber;
    _businessCategoryController.text = details.businessCategory;

    _bankAccountNameController.text = details.bankAccountName;
    _bankAccountNumberController.text = details.bankAccountNumber;
    _bankNameController.text = details.bankName;

    _logoPath = details.logoPath;
    _signaturePath = details.signaturePath;
    setState(() {});
  }

  Future<void> _pickImage(ImageSource source, {required bool isLogo}) async {
    final XFile? pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: pickedFile.path,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: isLogo ? 'Crop Logo' : 'Crop Signature',
            toolbarColor: Colors.black,
            toolbarWidgetColor: Colors.white,
            initAspectRatio: CropAspectRatioPreset.original,
            lockAspectRatio: false,
            activeControlsWidgetColor: Colors.white,
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ],
          ),
          IOSUiSettings(
            title: isLogo ? 'Crop Logo' : 'Crop Signature',
            aspectRatioPresets: [
              CropAspectRatioPreset.square,
              CropAspectRatioPreset.ratio3x2,
              CropAspectRatioPreset.original,
              CropAspectRatioPreset.ratio4x3,
              CropAspectRatioPreset.ratio16x9
            ],
          ),
        ],
      );

      if (croppedFile != null) {
        setState(() {
          if (isLogo) {
            _logoPath = croppedFile.path;
          } else {
            _signaturePath = croppedFile.path;
          }
        });
      }
    }
  }

  void _showImageSourceDialog({required bool isLogo}) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        final currentImagePath = isLogo ? _logoPath : _signaturePath;
        final bool hasImage =
            currentImagePath != null && File(currentImagePath).existsSync();

        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.camera, isLogo: isLogo);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _pickImage(ImageSource.gallery, isLogo: isLogo);
                },
              ),
              if (!isLogo) // Sirf Signature ke liye "Draw Signature" option
                ListTile(
                  leading: const Icon(Icons.draw),
                  title: const Text('Draw Signature'),
                  onTap: () async {
                    Navigator.of(ctx).pop();
                    final result = await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const SignaturePadScreen()),
                    );
                    if (result != null && result is String) {
                      setState(() {
                        _signaturePath = result;
                      });
                    }
                  },
                ),
              // --- NAYA OPTION: Remove Current Photo ---
              if (hasImage) // Sirf tab dikhao jab koi image ho
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text('Remove Current Photo',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.of(ctx).pop();
                    setState(() {
                      if (isLogo) {
                        _logoPath = null;
                      } else {
                        _signaturePath = null;
                      }
                    });
                  },
                ),
              // ----------------------------------------
            ],
          ),
        );
      },
    );
  }

  void _saveDetails() {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      final String combinedPaymentDetails =
          '''Account Name : ${_bankAccountNameController.text.trim()}
Account Number : ${_bankAccountNumberController.text.trim()}
Bank Name : ${_bankNameController.text.trim()}''';

      final newDetails = BusinessDetails(
        businessName: _businessNameController.text.trim(),
        contactName: _contactNameController.text.trim(),
        email: _emailController.text.trim(),
        mobile: _mobileController.text.trim(),
        address1: _address1Controller.text.trim(),
        address2: _address2Controller.text.trim(),
        address3: _address3Controller.text.trim(),
        otherInfo: _otherInfoController.text.trim(),
        taxLabel: _taxLabelController.text.trim(),
        taxNumber: _taxNumberController.text.trim(),
        businessCategory: _businessCategoryController.text.trim(),
        bankAccountName: _bankAccountNameController.text.trim(),
        bankAccountNumber: _bankAccountNumberController.text.trim(),
        bankName: _bankNameController.text.trim(),
        paymentDetails: combinedPaymentDetails,
        logoPath: _logoPath,
        signaturePath: _signaturePath,
      );

      Provider.of<BusinessProvider>(context, listen: false)
          .updateDetails(newDetails);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Business details updated successfully!'),
            backgroundColor: Colors.black),
      );
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Update Business Info',
            style: TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Logo and Signature Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildImagePickerButton(
                    isLogo: true,
                    imagePath: _logoPath,
                    label: 'ADD LOGO',
                    height: 80,
                    width: 120),
                _buildImagePickerButton(
                    isLogo: false,
                    imagePath: _signaturePath,
                    label: 'ADD SIGNATURE',
                    height: 80,
                    width: 120),
              ],
            ),
            const SizedBox(height: 20),

            // Business Info Fields
            _buildTextField(
                controller: _businessNameController,
                labelText: 'Business Name',
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Please enter business name.';
                  }
                  return null;
                }),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _contactNameController, labelText: 'Contact Name'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _emailController,
                labelText: 'Email',
                keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _mobileController,
                labelText: 'Phone Number',
                keyboardType: TextInputType.phone),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _address1Controller, labelText: 'Address 1'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _address2Controller, labelText: 'Address 2'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _address3Controller, labelText: 'Address 3'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _otherInfoController, labelText: 'Other Info'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _taxLabelController,
                labelText: 'GSTIN/PAN/VAT/Business Label'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _taxNumberController,
                labelText: 'GSTIN/PAN/VAT/Business Number'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _businessCategoryController,
                labelText: 'Business Category'),
            const SizedBox(height: 20),

            // Bank Details Section
            const Text(
              'Payment Instructions - Bank Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const Divider(color: Colors.black26, height: 20, thickness: 1),
            _buildTextField(
                controller: _bankAccountNameController,
                labelText: 'Account Name : #########'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _bankAccountNumberController,
                labelText: 'Account Number : #########'),
            const SizedBox(height: 16),
            _buildTextField(
                controller: _bankNameController,
                labelText: 'Bank Name : #########'),
            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _saveDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                'Save Details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String labelText,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: labelText,
        fillColor: Colors.grey.shade200,
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Colors.black54, width: 1),
        ),
        labelStyle: TextStyle(color: Colors.grey.shade700),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: const TextStyle(color: Colors.black),
      validator: validator,
    );
  }

  Widget _buildImagePickerButton({
    required bool isLogo,
    required String? imagePath,
    required String label,
    required double height,
    required double width,
  }) {
    return InkWell(
      onTap: () => _showImageSourceDialog(isLogo: isLogo),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        height: height,
        width: width,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (imagePath != null && File(imagePath).existsSync())
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.cover,
                  width: width,
                  height: height,
                ),
              )
            else
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.add, color: Colors.black),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 12,
                        fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            Positioned(
              top: 5,
              right: 5,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.edit, size: 16, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
