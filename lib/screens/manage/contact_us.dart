// lib/screens/manage/contact_us.dart
import 'package:flutter/material.dart';

class ContactUsScreen extends StatelessWidget {
  const ContactUsScreen({super.key});

  // --- Niche di gayi values ko apni details se badal lein ---

  // Apna Email yahan likhein
  final String _myEmail = "Mughall884@gmail.com";

  // Apna Phone ya WhatsApp number yahan likhein
  final String _myPhone = "+923316921884";

  // Agar website hai to yahan likhein, warna isay khali ('') chhor dein
  final String _myWebsite = "www.nenotechkml.com";

  // --- Helper Function ---
  void _showInfo(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100, // Background color
      appBar: AppBar(
        title: const Text('Contact Us'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Header Card
          Container(
            padding: const EdgeInsets.all(24.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Get in Touch',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Have a question or need a custom quotation? Our team is always ready to help you. Reach out to us anytime — we’ll get back to you as soon as possible!.',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade700,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Contact Options
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                // Email
                _buildContactTile(
                  context: context,
                  icon: Icons.email_outlined,
                  title: 'Email',
                  subtitle: _myEmail,
                  onTap: () {
                    _showInfo(context, 'Email tap kiya gaya: $_myEmail');
                    // TODO: Is mein email app kholne ka code daal sakte hain
                  },
                ),

                const Divider(height: 1, indent: 16),

                // Phone
                _buildContactTile(
                  context: context,
                  icon: Icons.phone_outlined,
                  title: 'Phone / WhatsApp',
                  subtitle: _myPhone,
                  onTap: () {
                    _showInfo(context, 'Phone tap kiya gaya: $_myPhone');
                    // TODO: Is mein phone dialer kholne ka code daal sakte hain
                  },
                ),

                // Website (Agar mojood hai)
                if (_myWebsite.isNotEmpty)
                  Column(
                    children: [
                      const Divider(height: 1, indent: 16),
                      _buildContactTile(
                        context: context,
                        icon: Icons.language_outlined,
                        title: 'Website',
                        subtitle: _myWebsite,
                        onTap: () {
                          _showInfo(
                              context, 'Website tap ki gayi: $_myWebsite');
                          // TODO: Is mein browser kholne ka code daal sakte hain
                        },
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Contact Tile ka helper widget
  Widget _buildContactTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87, size: 22),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 14)),
      trailing:
          Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey.shade600),
      onTap: onTap,
      contentPadding:
          const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
    );
  }
}
