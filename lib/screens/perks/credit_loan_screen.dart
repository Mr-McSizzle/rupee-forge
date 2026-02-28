import 'package:flutter/material.dart';
import 'package:rupee_forge/services/api_service.dart';

class CreditLoanScreen extends StatefulWidget {
  const CreditLoanScreen({super.key});

  @override
  State<CreditLoanScreen> createState() => _CreditLoanScreenState();
}

class _CreditLoanScreenState extends State<CreditLoanScreen> {
  bool _isProcessing = false;
  String _loanStatus = "Pre-Approved";

  void _applyForLoan() async {
     setState(() {
       _isProcessing = true;
       _loanStatus = "Analyzing KYC via Aggregator...";
     });

     final offers = await ApiService().getLoanOffers();
     setState(() {
        _loanStatus = "Injecting CBDC Purpose-Locks...";
     });

     String offerId = offers.isNotEmpty ? offers[0]['provider'] : "mock_offer";
     final res = await ApiService().acceptLoanOffer(offerId, 300000, "Micro-Business");

     setState(() {
        _isProcessing = false;
        _loanStatus = "Loan Disbursed to e-Rupee Wallet.";
     });

     if (mounted) {
         showDialog(
            context: context,
            builder: (context) => AlertDialog(
               title: const Text("Funds Disbursed"),
               content: Text("\${res['message']} \n\nNote: These funds are programmed with a 'Micro-Business' Purpose Lock."),
               actions: [
                  TextButton(
                     onPressed: () {
                        Navigator.pop(context); // close dialog
                        Navigator.pop(context); // close loan screen
                     }, 
                     child: const Text("Acknowledge")
                  )
               ],
            )
         );
     }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(title: const Text("Forge Credit")),
       body: _isProcessing 
          ? _buildProcessingView()
          : _buildApplicationView(context),
    );
  }

  Widget _buildProcessingView() {
     return Center(
        child: Column(
           mainAxisAlignment: MainAxisAlignment.center,
           children: [
              const CircularProgressIndicator(color: Colors.greenAccent),
              const SizedBox(height: 24),
              Text(_loanStatus, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
           ],
        )
     );
  }

  Widget _buildApplicationView(BuildContext context) {
      return SingleChildScrollView(
         padding: const EdgeInsets.all(24.0),
         child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
               _buildOfferHeader(context),
               const SizedBox(height: 32),
               const Text("KYC Details (Auto-Fetched)", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
               const SizedBox(height: 16),
               _buildKycCard(),
               const SizedBox(height: 32),
               const Text("CBDC Rule Enforcement", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
               const SizedBox(height: 16),
               _buildPurposeLockCard(),
               const SizedBox(height: 48),
               ElevatedButton(
                  onPressed: _applyForLoan,
                  style: ElevatedButton.styleFrom(
                     padding: const EdgeInsets.all(16),
                     backgroundColor: Colors.greenAccent.shade700,
                     foregroundColor: Colors.black,
                     textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
                  ),
                  child: const Text("Accept & Disburse to e-Rupee")
               )
            ],
         )
      );
  }

  Widget _buildOfferHeader(BuildContext context) {
     return Card(
        color: Colors.indigo.shade900.withOpacity(0.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.indigoAccent)),
        child: Padding(
           padding: const EdgeInsets.all(24.0),
           child: Column(
              children: [
                 const Text("Pillar Finance NBFC", style: TextStyle(color: Colors.grey)),
                 const SizedBox(height: 8),
                 Text("₹3,00,000", style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.bold, color: Colors.white)),
                 const SizedBox(height: 8),
                 Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.greenAccent.withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                    child: const Text("10.2% p.a. • 36 Months", style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                 )
              ],
           )
        )
     );
  }

  Widget _buildKycCard() {
     return Card(
        child: Padding(
           padding: const EdgeInsets.all(16),
           child: Column(
              children: [
                 _infoRow("Name", "Krish (Verified via Aadhaar)"),
                 const Divider(height: 24),
                 _infoRow("Income Avg.", "₹85,000 / month"),
                 const Divider(height: 24),
                 _infoRow("DTI Ratio", "22% (Excellent)"),
              ],
           )
        )
     );
  }

  Widget _buildPurposeLockCard() {
     return Card(
        color: Colors.black45,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Colors.orangeAccent)),
        child: Padding(
           padding: const EdgeInsets.all(16),
           child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 const Icon(Icons.lock_person, color: Colors.orangeAccent, size: 30),
                 const SizedBox(width: 16),
                 Expanded(
                    child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                          const Text("Purpose-Lock Active", style: TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                          const SizedBox(height: 8),
                          const Text("These CBDC tokens are cryptographically locked for 'Micro-Business & Inventory' spending. They cannot be transferred to speculative or entertainment vectors.", style: TextStyle(color: Colors.white70, fontSize: 14)),
                          const SizedBox(height: 12),
                          Container(
                             padding: const EdgeInsets.all(8),
                             decoration: BoxDecoration(color: Colors.orange.withOpacity(0.2), borderRadius: BorderRadius.circular(8)),
                             child: const Text("{ \n  \"rule\": \"enforce_category\", \n  \"allowed\": [\"B2B\", \"Hardware\"], \n  \"strict\": true \n}", style: TextStyle(fontFamily: 'monospace', color: Colors.orangeAccent, fontSize: 12)),
                          )
                       ],
                    )
                 )
              ],
           )
        )
     );
  }

  Widget _infoRow(String label, String value) {
     return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
           Text(label, style: const TextStyle(color: Colors.grey)),
           Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
     );
  }
}
