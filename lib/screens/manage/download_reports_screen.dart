import 'package:flutter/material.dart';

class DownloadReportsScreen extends StatefulWidget {
  const DownloadReportsScreen({Key? key}) : super(key: key);

  @override
  _DownloadReportsScreenState createState() => _DownloadReportsScreenState();
}

class _DownloadReportsScreenState extends State<DownloadReportsScreen> {
  String? _selectedReportType; // Shuru main koi type select nahi hai
  final List<String> _reportTypes = [
    'Quotation',
    'Invoice',
    'Proforma Invoice',
  ];

  // Function jo report type select karne ke liye dialog dikhata hai
  Future<void> _showReportTypeDialog() async {
    final String? selected = await showDialog(
      context: context,
      builder: (BuildContext context) {
        return SimpleDialog(
          title: const Text('Select Report Type'),
          children: _reportTypes.map((type) {
            return SimpleDialogOption(
              onPressed: () {
                Navigator.pop(
                    context, type); // Select ki hui value wapis bhejein
              },
              child: Text(type),
            );
          }).toList(),
        );
      },
    );

    // Agar user ne koi option select kiya hai
    if (selected != null) {
      setState(() {
        _selectedReportType = selected;
      });
    }
  }

  // Function jo download button dabane par chalega
  void _downloadReport() {
    if (_selectedReportType == null) {
      // Agar kuch select nahi kiya to error dikhayein
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a report type first.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    // TODO: Yahan report download karne ki logic add hogi
    // (Jaise: "Quotation" ki CSV ya PDF banana)

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
            'Downloading $_selectedReportType report... (feature coming soon)'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[200], // Image jaisa background
      appBar: AppBar(
        title: const Text('Download Reports & Stat...'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Section Header ---
            Text(
              'REPORT TYPE',
              style: TextStyle(
                color: Colors.grey[700],
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 8),

            // --- "Select Report Type" wala Card ---
            InkWell(
              onTap: _showReportTypeDialog, // Dialog kholne ke liye
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      )
                    ]),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _selectedReportType ??
                          'Select Report Type', // Dynamic text
                      style: TextStyle(
                        fontSize: 16,
                        color: _selectedReportType == null
                            ? Colors.grey[600]
                            : Colors.black,
                      ),
                    ),
                    Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                  ],
                ),
              ),
            ),

            // Yahan date range (From/To) ke options bhi add kiye ja sakte hain
          ],
        ),
      ),

      // --- Download Button (neeche) ---
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: _downloadReport,
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 16),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ), // Download function call
          child: const Text('Download'),
        ),
      ),
    );
  }
}
