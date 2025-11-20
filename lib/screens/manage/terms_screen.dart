import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/terms_provider.dart';
import '../../models/term.dart'; // <-- Naya model import karein

class TermsScreen extends StatefulWidget {
  const TermsScreen({super.key});

  @override
  State<TermsScreen> createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen> {
  // --- Naya function: Term add karne ke liye Dialog dikhayein ---
  void _showAddTermDialog(BuildContext context) {
    final TextEditingController dialogController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add New Term'),
          content: TextFormField(
            controller: dialogController,
            autofocus: true,
            maxLines: 3,
            // Yahan 'const' theek hai kyun ke OutlineInputBorder() constant hai
            decoration: const InputDecoration(
              hintText: "Enter term text...",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Add'),
              onPressed: () {
                if (dialogController.text.trim().isNotEmpty) {
                  // Provider ke zariye naya term add karein
                  Provider.of<TermsProvider>(context, listen: false)
                      .addTerm(dialogController.text);
                  Navigator.of(context).pop(); // Dialog band karein
                }
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // 'Consumer' istemal karein taake provider se data parha ja sakay
    return Consumer<TermsProvider>(
      builder: (context, termsProvider, child) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: const Text('Terms & Conditions'),
            // 'Save' button ki zaroorat nahi kyun ke data tick karne par khud save hota hai
          ),
          // --- Naya '+' button ---
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddTermDialog(context), // Dialog kholein
            backgroundColor: Colors.black,
            child: const Icon(Icons.add, color: Colors.white),
          ),
          body: Column(
            children: [
              // Ooper ek chota sa info box
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16.0),
                color: Colors.grey.shade100, // Yeh 'const' nahi hai
                child: Text(
                  'Select the terms you want to include in your quotations.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.grey.shade700,
                      fontSize: 14), // Yeh 'const' nahi hai
                ),
              ),
              // Terms ki list
              Expanded(
                child: ListView.builder(
                  itemCount: termsProvider.termsList.length,
                  itemBuilder: (context, index) {
                    final Term term = termsProvider.termsList[index];

                    // 'CheckboxListTile' widget jo tick (checkbox) provide karta hai
                    return CheckboxListTile(
                      title: Text(term.text),
                      value: term.isSelected, // Tick (true/false)
                      onChanged: (bool? value) {
                        // Jab tick karein to provider ko update karein
                        termsProvider.toggleTerm(term);
                      },
                      activeColor: Colors.black, // Yeh 'const' nahi hai
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
