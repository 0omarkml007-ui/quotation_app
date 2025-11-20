// lib/utils/common_widgets.dart
import 'package:flutter/material.dart';
import '../models/client.dart'; // Client model ko import karein

// Yeh hai "Select a Customer" / "Add a Product" wala button
class AddButtonWidget extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const AddButtonWidget({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(12),
        bottomRight: Radius.circular(12),
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(12),
            bottomRight: Radius.circular(12),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.black54, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                  color: Colors.black54,
                  fontSize: 16,
                  fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}

// Yeh hai Customer ki tile jo select hone ke baad nazar aati hai
class CustomerTileWidget extends StatelessWidget {
  final Client client;
  const CustomerTileWidget({super.key, required this.client});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        child: Text(client.name.substring(0, 1).toUpperCase()),
      ),
      title: Text(client.name,
          style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(
          client.companyName.isNotEmpty ? client.companyName : client.mobile),
    );
  }
}
