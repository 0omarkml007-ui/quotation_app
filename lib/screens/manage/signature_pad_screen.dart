import 'dart:io';
import 'dart:typed_data'; // Byte data ke liye
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart'; // Path ke liye
import 'package:signature/signature.dart'; // Naya package

class SignaturePadScreen extends StatefulWidget {
  const SignaturePadScreen({super.key});

  @override
  State<SignaturePadScreen> createState() => _SignaturePadScreenState();
}

class _SignaturePadScreenState extends State<SignaturePadScreen> {
  // Signature pad ko control karne ke liye
  final SignatureController _controller = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Save button dabanay par
  Future<void> _saveSignature() async {
    // Agar user ne kuch draw kiya hai
    if (_controller.isNotEmpty) {
      // Signature ko image (PNG bytes) mein convert karein
      final Uint8List? data = await _controller.toPngBytes();

      if (data != null) {
        try {
          // Phone ki temporary directory talash karein
          final tempDir = await getTemporaryDirectory();
          // Ek unique file naam banayein
          final filePath =
              '${tempDir.path}/signature_${DateTime.now().millisecondsSinceEpoch}.png';
          final file = File(filePath);

          // Image data ko file mein write karein
          await file.writeAsBytes(data);

          // Screen band karein aur pichli screen ko file ka path wapas bhejein
          if (mounted) {
            Navigator.pop(context, file.path);
          }
        } catch (e) {
          print("Signature save karne mein error: $e");
        }
      }
    }
  }

  // Clear button dabanay par
  void _clearSignature() {
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Draw Signature'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          // Clear Button
          IconButton(
            icon: const Icon(Icons.clear_all_outlined),
            onPressed: _clearSignature,
            tooltip: 'Clear',
          ),
          // Save Button
          IconButton(
            icon: const Icon(Icons.check_outlined),
            onPressed: _saveSignature,
            tooltip: 'Save',
          ),
        ],
      ),
      body: Column(
        children: [
          // Yeh hai actual Signature Pad
          Expanded(
            child: Signature(
              controller: _controller,
              backgroundColor: Colors.grey.shade100, // Pad ka background
            ),
          ),
          // Neechay thori si jaga
          Container(
            padding: const EdgeInsets.all(8.0),
            color: Colors.white,
            child: const Center(
              child: Text(
                'Please sign in the area above',
                style: TextStyle(color: Colors.grey),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
