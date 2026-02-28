import 'package:flutter/material.dart';

class MerchantQrGenerator extends StatelessWidget {
  const MerchantQrGenerator({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(title: const Text("Receive Payment")),
       body: Center(
          child: SingleChildScrollView(
             padding: const EdgeInsets.all(32.0),
             child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                         color: Colors.white,
                         borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                         children: [
                            const Text("Krish (UID-10492)", style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold, fontSize: 18)),
                            const SizedBox(height: 8),
                            const Text("FreshMart Superstore (B2B)", style: TextStyle(color: Colors.grey, fontSize: 12)),
                            const SizedBox(height: 24),
                            // Mocking the QR code rendering with an Icon for the prototype
                            const Icon(Icons.qr_code_2, size: 200, color: Colors.black87),
                            const SizedBox(height: 24),
                            const Text("Scan with any UPI or CBDC app", style: TextStyle(color: Colors.black54)),
                         ],
                      )
                   ),
                   const SizedBox(height: 48),
                   _buildNudgeCard(context)
                ],
             )
          )
       )
    );
  }

  Widget _buildNudgeCard(BuildContext context) {
     return Card(
        color: Colors.green.shade900.withOpacity(0.4),
        shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.greenAccent), borderRadius: BorderRadius.circular(16)),
        child: const Padding(
           padding: EdgeInsets.all(24.0),
           child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 Icon(Icons.campaign, color: Colors.greenAccent, size: 30),
                 SizedBox(width: 16),
                 Expanded(
                    child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                          Text("Customer Incentive Active", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                          SizedBox(height: 8),
                          Text("We are showing a nudge to customers scanning this code: 'Pay via e-Rupee to claim 1.5% instant cashback'.", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          SizedBox(height: 8),
                          Text("Increases CBDC adoption and drops your processing fees to 0%.", style: TextStyle(color: Colors.grey, fontSize: 12)),
                       ],
                    )
                 )
              ],
           )
        ),
     );
  }
}
