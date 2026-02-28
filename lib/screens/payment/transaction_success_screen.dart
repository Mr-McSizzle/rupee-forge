import 'package:flutter/material.dart';

class TransactionSuccessScreen extends StatelessWidget {
  final Map<String, dynamic> txnContext;
  
  const TransactionSuccessScreen({super.key, required this.txnContext});

  @override
  Widget build(BuildContext context) {
      return Scaffold(
         backgroundColor: Theme.of(context).colorScheme.surface,
         body: SafeArea(
           child: Center(
             child: Padding(
               padding: const EdgeInsets.all(32.0),
               child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                     const Icon(Icons.check_circle, size: 120, color: Colors.greenAccent),
                     const SizedBox(height: 24),
                     Text("₹${txnContext['amount'].toStringAsFixed(2)}", style: Theme.of(context).textTheme.displayMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
                     const SizedBox(height: 8),
                     Text("Paid securely to ${txnContext['merchant']}", style: const TextStyle(fontSize: 16, color: Colors.grey)),
                     
                     const SizedBox(height: 48),
                     
                     _buildDetailsCard(context),
                     
                     const SizedBox(height: 24),

                     _buildAiWidget(context),

                     const Spacer(),

                     OutlinedButton(
                       onPressed: () {
                          // Pop back to root Dashboard tab 0
                          Navigator.popUntil(context, (route) => route.isFirst);
                       }, 
                       style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 16),
                          side: BorderSide(color: Theme.of(context).colorScheme.primary)
                       ),
                       child: const Text("Done")
                     )
                  ],
               ),
             ),
           ),
         )
      );
  }

  Widget _buildDetailsCard(BuildContext context) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
           color: Theme.of(context).colorScheme.surfaceContainerHighest,
           borderRadius: BorderRadius.circular(12)
        ),
        child: Column(
          children: [
             _detailRow("Method", txnContext['method']),
             const Divider(color: Colors.white24, height: 24),
             _detailRow("Rules Applied", txnContext['rules_applied']),
             const Divider(color: Colors.white24, height: 24),
             _detailRow("Network Status", txnContext.containsKey('is_offline') ? 'Offline Cached (Syncing)' : 'Online Secured', color: txnContext.containsKey('is_offline') ? Colors.orangeAccent : Colors.greenAccent),
          ],
        )
      );
  }

  Widget _detailRow(String label, String value, {Color color = Colors.white}) {
     return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
           Text(label, style: const TextStyle(color: Colors.grey)),
           Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
        ],
     );
  }

  Widget _buildAiWidget(BuildContext context) {
      return Card(
        color: Colors.purple.shade900.withOpacity(0.3),
        shape: RoundedRectangleBorder(side: const BorderSide(color: Colors.purpleAccent), borderRadius: BorderRadius.circular(12)),
        child: const Padding(
           padding: EdgeInsets.all(16.0),
           child: Row(
             children: [
                Icon(Icons.auto_awesome, color: Colors.purpleAccent),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                        Text("Gemini Categorization", style: TextStyle(color: Colors.purpleAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                        SizedBox(height: 4),
                        Text("Grocery Spend logged. You are 15% below your weekly grocery budget limit.", style: TextStyle(color: Colors.white70, fontSize: 14)),
                     ],
                  )
                )
             ],
           ),
        ),
      );
  }
}
