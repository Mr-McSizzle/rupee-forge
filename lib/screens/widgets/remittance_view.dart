import 'package:flutter/material.dart';

class RemittanceViewWidget extends StatelessWidget {
  const RemittanceViewWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Programmable Ledger", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                Icon(Icons.language, color: Theme.of(context).colorScheme.primary),
              ],
            ),
            const SizedBox(height: 16),
            _buildIncomingTile("Govt Subsidy (DBT)", "₹4,500.00", "Cleared • Expiry: Dec 2026", Icons.account_balance, Colors.greenAccent),
            const Divider(height: 24),
            _buildIncomingTile("Remittance (UK)", "£250.00 → ₹26,500", "Pending Auto-Conversion (AI Checked)", Icons.flight_land, Colors.orangeAccent),
          ],
        )
      )
    );
  }

  Widget _buildIncomingTile(String title, String amount, String status, IconData icon, Color statusColor) {
      return Row(
          children: [
             Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: Colors.blueAccent),
             ),
             const SizedBox(width: 16),
             Expanded(
                child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                      Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(status, style: TextStyle(fontSize: 12, color: statusColor)),
                   ],
                )
             ),
             Text(amount, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))
          ],
      );
  }
}
