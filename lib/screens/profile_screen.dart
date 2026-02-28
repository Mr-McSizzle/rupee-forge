import 'package:flutter/material.dart';
import 'package:rupee_forge/services/api_service.dart';
import 'package:rupee_forge/services/auth_service.dart';
import 'package:rupee_forge/screens/splash_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Mock User App configurations
  bool _accountAggregatorConsent = true;
  bool _geminiInsightsConsent = true;
  double _offlineNfcLimit = 1500; // RBI max is 2000
  
  bool _expDateChecked = true;
  bool _mccWhiteListChecked = true;
  double _geoRadius = 5.0;

  bool _maxTxnChecked = true;
  double _maxTxnAmount = 2000;
  bool _velocityCheck = false;

  final TextEditingController _ruleJsonController = TextEditingController(text: '''{
  "rule_id": "RF-8X92",
  "constraints": {
    "geo_fence": true,
    "radius_km": 5.0,
    "mcc_whitelist": ["5411", "5542"],
    "max_amount": 2000,
    "velocity_check": false,
    "offline_limit": 1500
  }
}''');

  @override
  void initState() {
    super.initState();
    // In a real app, update controller when sliders change
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       backgroundColor: const Color(0xFF191022),
       appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: const Text("Profile & Smart Rules", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          centerTitle: true,
          actions: [
             IconButton(icon: const Icon(Icons.settings, color: Colors.white), onPressed: () {}),
          ]
       ),
       body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Column(
             crossAxisAlignment: CrossAxisAlignment.stretch,
             children: [
                _buildHeroSection(),
                const SizedBox(height: 32),
                _buildLogicBlock1(),
                const SizedBox(height: 24),
                _buildLogicBlock2(),
                const SizedBox(height: 24),
                _buildConsentsBlock(),
                const SizedBox(height: 24),
                _buildJsonEditor(),
                const SizedBox(height: 32),
                ElevatedButton.icon(
                  onPressed: () async {
                     SharedPreferences prefs = await SharedPreferences.getInstance();
                     await prefs.clear(); // Reset isFirstLaunch
                     AuthService().logout();
                     if (mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(builder: (context) => const SplashScreen()),
                          (Route<dynamic> route) => false,
                        );
                     }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text("Reset App & Logout"),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.red.withOpacity(0.8), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
                const SizedBox(height: 100), // padding for bottom nav
             ],
          )
       )
    );
  }

  Widget _buildHeroSection() {
     return Column(
       children: [
          Container(
             width: 120,
             height: 120,
             decoration: BoxDecoration(
               shape: BoxShape.circle,
               border: Border.all(color: const Color(0xFF191022), width: 4),
               boxShadow: [BoxShadow(color: const Color(0xFF7F0DF2).withOpacity(0.5), blurRadius: 30, spreadRadius: 5)],
               gradient: const LinearGradient(colors: [Color(0xFF7F0DF2), Color(0xFF9F4DFF)]),
             ),
             child: const Icon(Icons.hub, color: Colors.white, size: 60), // Using an icon representing the abstract node
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("Groceries & Fuel", style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              SizedBox(width: 8),
              Icon(Icons.verified, color: Color(0xFF7F0DF2), size: 20),
            ],
          ),
          const SizedBox(height: 4),
          const Text("ID: e-Rupee-8X92 • Programmable", style: TextStyle(color: Color(0xFFAD90CB), fontSize: 14, fontWeight: FontWeight.w500)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.1), border: Border.all(color: const Color(0xFF7F0DF2).withOpacity(0.2)), borderRadius: BorderRadius.circular(20)), child: const Text("ACTIVE", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1))),
              const SizedBox(width: 12),
              Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6), decoration: BoxDecoration(color: const Color(0xFF261834), border: Border.all(color: const Color(0xFF261834)), borderRadius: BorderRadius.circular(20)), child: const Text("V2.4", style: TextStyle(color: Color(0xFFAD90CB), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1))),
            ],
          )
       ],
     );
  }

  Widget _buildLogicBlock1() {
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Spending Constraints", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.1), borderRadius: BorderRadius.circular(4)), child: const Text("JSON: BLOCK_A", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold))),
            ],
         ),
         const SizedBox(height: 12),
         Container(
           decoration: BoxDecoration(color: const Color(0xFF261834), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF362249))),
           child: Column(
             children: [
                _buildToggleItem(Icons.calendar_today, "Expiration Date", "Auto-revoke on Dec 31, 2024", _expDateChecked, (val) => setState(() => _expDateChecked = val)),
                const Divider(color: Color(0xFF362249), height: 1),
                _buildToggleItem(Icons.storefront, "Merchant Category", "Allowed: [5411, 5542]", _mccWhiteListChecked, (val) => setState(() => _mccWhiteListChecked = val)),
                const Divider(color: Color(0xFF362249), height: 1),
                _buildSliderItem(Icons.location_on, "Geo-Fencing Radius", "Restrict usage to registered home address", "${_geoRadius.toInt()} km", _geoRadius, 1, 100, (val) => setState(() => _geoRadius = val)),
             ],
           )
         )
       ],
     );
  }

  Widget _buildLogicBlock2() {
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Transaction Limits", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF7F0DF2).withOpacity(0.1), borderRadius: BorderRadius.circular(4)), child: const Text("JSON: BLOCK_B", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold))),
            ],
         ),
         const SizedBox(height: 12),
         Container(
           decoration: BoxDecoration(color: const Color(0xFF261834), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF362249))),
           child: Column(
             children: [
                _buildSliderItemToggle(Icons.payments, "Max Per Transaction", "₹ ${_maxTxnAmount.toInt()}", _maxTxnChecked, (val) => setState(() => _maxTxnChecked = val), _maxTxnAmount, 100, 10000, (val) => setState(() => _maxTxnAmount = val)),
                const Divider(color: Color(0xFF362249), height: 1),
                _buildToggleItem(Icons.speed, "Velocity Check", "Max 5 txns / hour", _velocityCheck, (val) => setState(() => _velocityCheck = val), opacity: 0.6),
             ],
           )
         )
       ],
     );
  }

  Widget _buildConsentsBlock() {
     return Column(
       crossAxisAlignment: CrossAxisAlignment.start,
       children: [
         Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Hardware & Data Privacy", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: const Color(0xFF0BDA73).withOpacity(0.1), borderRadius: BorderRadius.circular(4)), child: const Text("USER PREF", style: TextStyle(color: Color(0xFF0BDA73), fontSize: 10, fontFamily: 'monospace', fontWeight: FontWeight.bold))),
            ],
         ),
         const SizedBox(height: 12),
         Container(
           decoration: BoxDecoration(color: const Color(0xFF261834), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF362249))),
           child: Column(
             children: [
                _buildSliderItem(Icons.wifi_off, "Offline NFC Sync Limit", "Capped at ₹2,000 by RBI Guidelines.", "₹ ${_offlineNfcLimit.toInt()}", _offlineNfcLimit, 500, 2000, (val) => setState(() => _offlineNfcLimit = val)),
                const Divider(color: Color(0xFF362249), height: 1),
                _buildToggleItem(Icons.link, "Account Aggregator", "Shares read-only history for Forge Score", _accountAggregatorConsent, (val) => setState(() => _accountAggregatorConsent = val)),
                const Divider(color: Color(0xFF362249), height: 1),
                _buildToggleItem(Icons.psychology, "AI Financial Insights", "Allows cloud tensors to analyze patterns", _geminiInsightsConsent, (val) => setState(() => _geminiInsightsConsent = val)),
             ],
           )
         )
       ],
     );
  }

  Widget _buildJsonEditor() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFF0F0914), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF362249))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               const Text("RAW JSON PREVIEW", style: TextStyle(color: Color(0xFF7F0DF2), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
               IconButton(icon: const Icon(Icons.content_copy, color: Color(0xFFAD90CB), size: 16), onPressed: () {}, padding: EdgeInsets.zero, constraints: const BoxConstraints(),)
            ],
          ),
          const Divider(color: Color(0xFF362249)),
          const SizedBox(height: 8),
          TextField(
            controller: _ruleJsonController,
            maxLines: 8,
            style: const TextStyle(fontFamily: 'monospace', color: Color(0xFFAD90CB), fontSize: 12),
            decoration: const InputDecoration(border: InputBorder.none, isDense: true, contentPadding: EdgeInsets.zero),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () async {
               final success = await ApiService().deployRules(_ruleJsonController.text);
               if (success && mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Rules successfully deployed to Python Engine."), backgroundColor: Color(0xFF7F0DF2)));
               } else if (mounted) {
                 ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Failed to parse or deploy JSON Schema.", style: TextStyle(color: Colors.white)), backgroundColor: Colors.red));
               }
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF7F0DF2), foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)), padding: const EdgeInsets.symmetric(vertical: 16)),
            child: const Text("DEPLOY RULES", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
          )
        ],
      ),
    );
  }

  Widget _buildToggleItem(IconData icon, String title, String subtitle, bool value, Function(bool) onChanged, {double opacity = 1.0}) {
     return Opacity(
       opacity: opacity,
       child: Padding(
         padding: const EdgeInsets.all(16.0),
         child: Row(
           children: [
             Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF362249), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: const Color(0xFFEECFFC))),
             const SizedBox(width: 16),
             Expanded(
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 2),
                   Text(subtitle, style: const TextStyle(color: Color(0xFFAD90CB), fontSize: 12)),
                 ],
               ),
             ),
             Switch(value: value, onChanged: onChanged, activeColor: const Color(0xFF7F0DF2), activeTrackColor: const Color(0xFF7F0DF2).withOpacity(0.5), inactiveTrackColor: const Color(0xFF362249), inactiveThumbColor: Colors.grey)
           ],
         ),
       ),
     );
  }

  Widget _buildSliderItem(IconData icon, String title, String subtitle, String valueLabel, double value, double min, double max, Function(double) onChanged) {
     return Padding(
       padding: const EdgeInsets.all(16.0),
       child: Column(
         children: [
           Row(
             children: [
               Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF362249), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: const Color(0xFFEECFFC))),
               const SizedBox(width: 16),
               Expanded(
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                         Text(valueLabel, style: const TextStyle(color: Color(0xFF7F0DF2), fontSize: 12, fontWeight: FontWeight.bold)),
                       ],
                     ),
                     const SizedBox(height: 2),
                     Text(subtitle, style: const TextStyle(color: Color(0xFFAD90CB), fontSize: 12)),
                   ],
                 ),
               ),
             ],
           ),
           const SizedBox(height: 8),
           Slider(value: value, min: min, max: max, onChanged: onChanged, activeColor: const Color(0xFF7F0DF2), inactiveColor: const Color(0xFF362249))
         ],
       ),
     );
  }

  Widget _buildSliderItemToggle(IconData icon, String title, String valueLabel, bool toggleValue, Function(bool) onToggleChanged, double value, double min, double max, Function(double) onChanged) {
     return Padding(
       padding: const EdgeInsets.all(16.0),
       child: Column(
         children: [
           Row(
             children: [
               Container(width: 40, height: 40, decoration: BoxDecoration(color: const Color(0xFF362249), borderRadius: BorderRadius.circular(8)), child: Icon(icon, color: const Color(0xFFEECFFC))),
               const SizedBox(width: 16),
               Expanded(
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
                     Text(valueLabel, style: const TextStyle(color: Color(0xFF7F0DF2), fontSize: 12, fontWeight: FontWeight.bold)),
                   ],
                 ),
               ),
               const SizedBox(width: 8),
               Switch(value: toggleValue, onChanged: onToggleChanged, activeColor: const Color(0xFF7F0DF2), activeTrackColor: const Color(0xFF7F0DF2).withOpacity(0.5), inactiveTrackColor: const Color(0xFF362249), inactiveThumbColor: Colors.grey)
             ],
           ),
           const SizedBox(height: 8),
           Slider(value: value, min: min, max: max, onChanged: toggleValue ? onChanged : null, activeColor: const Color(0xFF7F0DF2), inactiveColor: const Color(0xFF362249))
         ],
       ),
     );
  }
}
