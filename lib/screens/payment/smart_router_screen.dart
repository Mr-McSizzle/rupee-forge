import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/payment/transaction_success_screen.dart';

class SmartRouterScreen extends StatefulWidget {
  final Map<String, dynamic> merchantData;

  const SmartRouterScreen({super.key, required this.merchantData});

  @override
  State<SmartRouterScreen> createState() => _SmartRouterScreenState();
}

class _SmartRouterScreenState extends State<SmartRouterScreen> {
  double _amount = 0.0;
  bool _useERupee = true;

  @override
  void initState() {
    super.initState();
    _useERupee = widget.merchantData['cbdc_enabled'];
  }

  void _processPayment() async {
      if (_amount <= 0) return;

      final appState = Provider.of<AppState>(context, listen: false);

      if (_useERupee && appState.erupeeBalance < _amount) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient e-Rupee Balance", style: TextStyle(color: Colors.white)), backgroundColor: Colors.red));
         return;
      }
      if (!_useERupee && appState.upiBalance < _amount) {
         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Insufficient UPI Balance", style: TextStyle(color: Colors.white)), backgroundColor: Colors.red));
         return;
      }

      final res = await appState.processNetworkTransaction(_amount, _useERupee, widget.merchantData['category']);

      if (res['statusCode'] == 200 && mounted) {
        Map<String, dynamic> txnContext = {
           "amount": _amount,
           "merchant": widget.merchantData['name'],
           "category": widget.merchantData['category'],
           "method": _useERupee ? "e-Rupee (CBDC)" : "UPI",
           "rules_applied": "Rules Triggered: ${res['data']['rules_triggered'].join(', ')}"
        };

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => TransactionSuccessScreen(txnContext: txnContext),
          ),
        );
      } else if (mounted) {
         String errorDetail = res['data']['detail'] ?? "Transaction Failed - Network Error";
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorDetail, style: const TextStyle(color: Colors.white)), backgroundColor: Colors.red));
      }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0816),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
      ),
      body: Stack(
        children: [
          // Background effects
          Positioned(top: -50, left: -50, child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: Container(width: 300, height: 300, decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.2), shape: BoxShape.circle)))),
          Positioned(bottom: 100, right: -50, child: ImageFiltered(imageFilter: ImageFilter.blur(sigmaX: 80, sigmaY: 80), child: Container(width: 300, height: 300, decoration: BoxDecoration(color: const Color(0xFFB055FF).withOpacity(0.15), shape: BoxShape.circle)))),
          
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 16),
                      _buildMerchantHeader(),
                      const SizedBox(height: 32),
                      _buildAmountInput(),
                    ],
                  ),
                ),
              ),
              _buildSmartNudgeOverlay(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMerchantHeader() {
    return Column(
      children: [
         Container(
           width: 80,
           height: 80,
           decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF7F0DF2).withOpacity(0.1), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.3))),
           child: const Icon(Icons.storefront, size: 40, color: Color(0xFFB055FF)),
         ),
         const SizedBox(height: 16),
         Text(widget.merchantData['name'], style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
         Text(widget.merchantData['category'], style: const TextStyle(color: Color(0xFFAD90CB), fontSize: 14)),
      ],
    );
  }

  Widget _buildAmountInput() {
    return TextField(
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -2),
      decoration: const InputDecoration(
        prefixText: "₹",
        prefixStyle: TextStyle(fontSize: 48, fontWeight: FontWeight.w500, color: Colors.white54),
        border: InputBorder.none,
        hintText: "0",
        hintStyle: TextStyle(color: Colors.white24)
      ),
      onChanged: (val) {
        setState(() {
          _amount = double.tryParse(val) ?? 0.0;
        });
      },
    );
  }

  Widget _buildSmartNudgeOverlay() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF140A1E).withOpacity(0.8),
        borderRadius: const BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40)),
        border: Border(top: BorderSide(color: Colors.white.withOpacity(0.1)), left: BorderSide(color: Colors.white.withOpacity(0.05)), right: BorderSide(color: Colors.white.withOpacity(0.05))),
        boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.1), blurRadius: 40, spreadRadius: 5)],
      ),
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Smart Router", textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: -0.5)),
          const SizedBox(height: 4),
          const Text("Auto-optimize payment channels", textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFAD90CB), fontSize: 12, fontWeight: FontWeight.w500)),
          const SizedBox(height: 24),
          
          if (widget.merchantData['cbdc_enabled']) ...[
             _buildBenefitCard(Icons.bolt, "Save 1.5% More", "Instant utility cashback"),
             const SizedBox(height: 12),
             _buildBenefitCard(Icons.speed, "Zero Latency", "High-frequency settlement"),
             const SizedBox(height: 24),
             Center(
               child: Container(
                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                 decoration: BoxDecoration(color: Colors.black45, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.4))),
                 child: Row(
                   mainAxisSize: MainAxisSize.min,
                   children: [
                     Container(width: 8, height: 8, decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.greenAccent, blurRadius: 5)])),
                     const SizedBox(width: 8),
                     const Text("OFFLINE NFC READY", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
                   ],
                 )
               )
             ),
          ] else ...[
             const Padding(
               padding: EdgeInsets.symmetric(vertical: 16),
               child: Text("This merchant does not support e-Rupee natively. Falling back to UPI network.", textAlign: TextAlign.center, style: TextStyle(color: Colors.orangeAccent)),
             )
          ],
          
          const SizedBox(height: 32),
          
          _buildPaymentMethodSelector(),
          
          const SizedBox(height: 32),
          
          ElevatedButton(
            onPressed: _amount > 0 ? _processPayment : null,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0xFF7F0DF2),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 10,
              shadowColor: const Color(0xFF7F0DF2).withOpacity(0.5)
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_amount > 0 ? "Route via ${_useERupee ? 'e-Rupee' : 'UPI'}" : "Enter Amount", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                if (_amount > 0) const SizedBox(width: 8),
                if (_amount > 0) const Icon(Icons.arrow_forward),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Dismiss for now", style: TextStyle(color: Color(0xFFAD90CB))),
          )
        ],
      )
    );
  }

  Widget _buildBenefitCard(IconData icon, String title, String subtitle) {
     return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
           color: Colors.white.withOpacity(0.05),
           borderRadius: BorderRadius.circular(16),
           border: Border.all(color: Colors.white.withOpacity(0.1)),
        ),
        child: Row(
          children: [
            Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.2), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.3))), child: Icon(icon, color: const Color(0xFFB055FF), size: 20)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                  Text(subtitle, style: const TextStyle(color: Color(0xFFAD90CB), fontSize: 11)),
                ],
              ),
            )
          ],
        ),
     );
  }

  Widget _buildPaymentMethodSelector() {
     return Row(
       children: [
         Expanded(
           child: GestureDetector(
             onTap: widget.merchantData['cbdc_enabled'] ? () => setState(() => _useERupee = true) : null,
             child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                   color: _useERupee ? const Color(0xFF7F0DF2).withOpacity(0.2) : Colors.transparent,
                   borderRadius: BorderRadius.circular(12),
                   border: Border.all(color: _useERupee ? const Color(0xFF7F0DF2) : Colors.white.withOpacity(0.1))
                ),
                child: Column(
                   children: [
                      Icon(Icons.token, color: _useERupee ? const Color(0xFFB055FF) : Colors.white54),
                      const SizedBox(height: 4),
                      Text("e-Rupee", style: TextStyle(color: _useERupee ? Colors.white : Colors.white54, fontWeight: FontWeight.bold, fontSize: 12)),
                   ],
                )
             )
           )
         ),
         const SizedBox(width: 12),
         Expanded(
           child: GestureDetector(
             onTap: () => setState(() => _useERupee = false),
             child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                   color: !_useERupee ? Colors.indigo.withOpacity(0.2) : Colors.transparent,
                   borderRadius: BorderRadius.circular(12),
                   border: Border.all(color: !_useERupee ? Colors.indigoAccent : Colors.white.withOpacity(0.1))
                ),
                child: Column(
                   children: [
                      Icon(Icons.account_balance, color: !_useERupee ? Colors.indigoAccent : Colors.white54),
                      const SizedBox(height: 4),
                      Text("HDFC UPI", style: TextStyle(color: !_useERupee ? Colors.white : Colors.white54, fontWeight: FontWeight.bold, fontSize: 12)),
                   ],
                )
             )
           )
         )
       ],
     );
  }
}
