import 'package:flutter/material.dart';
import '../services/nfc_service.dart';

class OfflinePayScreen extends StatefulWidget {
  final String userCbdcWalletId;

  const OfflinePayScreen({super.key, required this.userCbdcWalletId});

  @override
  OfflinePayScreenState createState() => OfflinePayScreenState();
}

class OfflinePayScreenState extends State<OfflinePayScreen> {
  // In a real app, this would be persisted to SQLite using sqflite
  final List<Map<String, dynamic>> _pendingOfflineTx = [];
  final double _offlineLimitRbi = 2000.0;
  double _currentOfflineSpent = 0.0;

  void _simulateNfcTap(double amount, String category) {
    if (_currentOfflineSpent + amount > _offlineLimitRbi) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('RBI Error: Exceeds ₹2000 Offline Cap!')),
      );
      return;
    }

    final tokenPayload = NFCService.generateOfflineToken(
      widget.userCbdcWalletId,
      amount,
      category,
    );

    setState(() {
      _pendingOfflineTx.add(tokenPayload);
      _currentOfflineSpent += amount;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Generated Offline ECDSA Token: ${tokenPayload['nonce']}',
        ),
      ),
    );
  }

  void _syncWithBackend() async {
    // In production, this fires a POST to `/api/v1/wallet/sync_offline`
    // using the 'http' package when an 'connectivity_plus' listener detects WiFi.

    // Simulating the Network Request
    await Future.delayed(Duration(seconds: 1));

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Synched ${_pendingOfflineTx.length} records. No Double-Spends.',
        ),
      ),
    );

    setState(() {
      _pendingOfflineTx.clear();
      _currentOfflineSpent = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double riskRatio = _currentOfflineSpent / _offlineLimitRbi;
    Color indicatorColor = Colors.green;
    if (riskRatio > 0.8) {
      indicatorColor = Colors.red;
    } else if (riskRatio > 0.5) {
      indicatorColor = Colors.orange;
    }

    return Scaffold(
      appBar: AppBar(title: Text("NFC Offline CBDC")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Pending Offline Ledgers",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            SizedBox(height: 10),

            // Sync Risk Indicator
            LinearProgressIndicator(
              value: riskRatio,
              color: indicatorColor,
              backgroundColor: Colors.grey.shade300,
              minHeight: 12,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Text(
                "RBI Offline Limit Trigger: ₹${_currentOfflineSpent.toStringAsFixed(2)} / ₹$_offlineLimitRbi",
              ),
            ),

            Expanded(
              child: ListView.builder(
                itemCount: _pendingOfflineTx.length,
                itemBuilder: (context, index) {
                  final tx = _pendingOfflineTx[index];
                  return ListTile(
                    leading: Icon(Icons.wifi_off, color: Colors.grey),
                    title: Text("Token Formatted: ₹${tx['amount']}"),
                    subtitle: Text("Nonce Hash: ${tx['nonce']}"),
                    trailing: Text(
                      "Pending",
                      style: TextStyle(color: Colors.orange),
                    ),
                  );
                },
              ),
            ),

            ElevatedButton.icon(
              onPressed: () => _simulateNfcTap(45.50, "FOOD"),
              icon: Icon(Icons.nfc),
              label: Text("Mock NFC Tap (₹45.50)"),
              style: ElevatedButton.styleFrom(padding: EdgeInsets.all(16)),
            ),
            SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: _pendingOfflineTx.isEmpty ? null : _syncWithBackend,
              icon: Icon(Icons.cloud_upload),
              label: Text("Go Online & Sync CBDC Ledger"),
            ),
          ],
        ),
      ),
    );
  }
}
