import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/terms_provider.dart';
import '../../../models/term.dart';
// Manage Terms screen ko import karein (agar user wahan naya term add karna chahe)
import '../../manage/terms_screen.dart';

class TermsSelectorScreen extends StatelessWidget {
  const TermsSelectorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // TermsProvider se data parhein
    final termsProvider = Provider.of<TermsProvider>(context);

    // Initial selected terms ko temporary list mein rakhein
    // NOTE: Yeh list ab sirf wapas aanay par kaam karegi, is liye hum sirf pop karein gay
    final List<Term> allTerms = termsProvider.termsList;

    // Initial selected terms ki list (jo pehle se ticked hain)
    // Hum wohi logic istemal karein gay jo dialog mein tha
    List<Term> tempSelectedTerms =
        List.from(termsProvider.termsList.where((term) => term.isSelected));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Terms & Conditions'),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        actions: [
          // Yahan hum Save button add karein gay
          TextButton(
            onPressed: () {
              // Selected terms ko wapas Make Quotation screen par bhejein
              Navigator.pop(context, tempSelectedTerms);
            },
            child: const Text('APPLY',
                style: TextStyle(
                    color: Colors.black, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 10),
        ],
      ),
      // Floating Action Button for adding new term
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Direct Manage Terms screen khole ga, jahan se user naya term add kar sakta hai
          Navigator.push(
            context,
            // Hum TermsScreen bhej rahay hain, lekin is bar hum wapas data expect nahi kar rahay
            MaterialPageRoute(builder: (context) => const TermsScreen()),
          );
        },
        backgroundColor: Colors.black,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StatefulBuilder(
        // Poori screen ko StatefulBuilder se wrap kiya taake checkboxes kaam karein
        builder: (context, setScreenState) {
          if (allTerms.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('No terms available.'),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const TermsScreen()),
                      );
                    },
                    child: const Text('Click + or Go to Manage Terms to add'),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: allTerms.length,
            itemBuilder: (context, index) {
              final term = allTerms[index];
              // Check karein ke yeh term hamari temporary list mein hai ya nahi
              final bool isSelected =
                  tempSelectedTerms.any((t) => t.text == term.text);

              return CheckboxListTile(
                title: Text('${index + 1}. ${term.text}',
                    style: const TextStyle(fontSize: 14)),
                value: isSelected,
                onChanged: (bool? value) {
                  setScreenState(() {
                    // Screen ki state update karein
                    if (value == true) {
                      tempSelectedTerms.add(term);
                    } else {
                      tempSelectedTerms.removeWhere((t) => t.text == term.text);
                    }
                  });
                },
              );
            },
          );
        },
      ),
    );
  }
}
