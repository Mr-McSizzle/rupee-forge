import 'package:flutter/material.dart';
import 'package:nfc_manager/nfc_manager.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:rupee_forge/screens/payment/transaction_success_screen.dart';

class OfflinePayScreen extends StatefulWidget {
  const OfflinePayScreen({super.key});

  @override
  State<OfflinePayScreen> createState() => _OfflinePayScreenState();
}

class _OfflinePayScreenState extends State<OfflinePayScreen> {
  String _nfcStatus = "Ready to Scan";
  double _offlineBalance = 1500.00; // Mock cached offline limit
  final Set<String> _usedTokens = {}; // Mock cache for double-spend prevention

  // AES Mock Secret (in a real app, this is derived from hardware security modules)
  final String _sharedSecret = "RupeeForgeOfflineProtocolV1";

  Future<void> _startNfcSession() async {
    bool isAvailable = await NfcManager.instance.isAvailable();
    if (!isAvailable) {
       setState(() {
         _nfcStatus = "NFC is not supported on this device. Using emulator mock.";
       });
       // Fallback for emulator testing
       _processMockTransaction(50.0);
       return;
    }

    setState(() {
      _nfcStatus = "Tap device to pay...";
    });

    NfcManager.instance.startSession(
      pollingOptions: {NfcPollingOption.iso14443, NfcPollingOption.iso15693},
      onDiscovered: (NfcTag tag) async {
      try {
             _processMockTransaction(100.0); // Dev fallback for offline pay
      } catch (e) {
        setState(() {
          _nfcStatus = "NFC Read Error: $e";
        });
      } finally {
        NfcManager.instance.stopSession();
      }
    });
  }

  void _processMockTransaction(double amount) {
    // Generates a mock signed offline token payload
    String tokenToSpend = "cbdc_tok_${DateTime.now().millisecondsSinceEpoch}";
    String signature = _signToken(tokenToSpend);
    _processOfflinePayload(jsonEncode({
      "token": tokenToSpend,
      "amount": amount,
      "signature": signature
    }));
  }

  void _processOfflinePayload(String payloadString) {
    try {
      Map<String, dynamic> data = jsonDecode(payloadString);
      String token = data['token'];
      double amount = data['amount'];
      String sig = data['signature'];

      // 1. Verify Signature (Mocking AES HMAC validation)
      if (sig != _signToken(token)) {
        setState(() {
          _nfcStatus = "Transaction Failed: Invalid Terminal Signature.";
        });
        return;
      }

      // 2. Double-Spend Prevention via Local Cache
      if (_usedTokens.contains(token)) {
        setState(() {
           _nfcStatus = "Transaction Failed: Double Spend Detected!";
        });
        return;
      }

    // 3. Balance Check
      if (_offlineBalance >= amount) {
        setState(() {
          _usedTokens.add(token);
          _offlineBalance -= amount;
        });
        
        // At this point, app would enqueue this transaction in sqflite 
        // to sync to backend when online.
        
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
             builder: (context) => TransactionSuccessScreen(
                txnContext: {
                   "amount": amount,
                   "merchant": "Offline Peer (CBDC Token)",
                   "method": "e-Rupee (Offline NFC Tap)",
                   "rules_applied": "Sync Queued - Pending Rules",
                   "is_offline": true,
                }
             )
          )
        );
        
      } else {
         setState(() {
           _nfcStatus = "Transaction Failed: Insufficient Offline Balance.";
        });
      }
    } catch(e) {
         setState(() {
           _nfcStatus = "Payload parsing error: $e";
        });
    }
  }

  String _signToken(String token) {
     var bytes = utf8.encode(token + _sharedSecret);
     return sha256.convert(bytes).toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offline e-Rupee Pay'),
        backgroundColor: Theme.of(context).colorScheme.tertiary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Offline Limit: ₹${_offlineBalance.toStringAsFixed(2)}",
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.greenAccent
                ),
              ),
              const SizedBox(height: 10),
              const Text("Secured by RupeeForge DSP Protocol"),
              const SizedBox(height: 60),
              Container(
                padding: const EdgeInsets.all(40),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Theme.of(context).colorScheme.primaryContainer,
                ),
                child: Icon(
                  Icons.wifi_tethering,
                  size: 100,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: _startNfcSession,
                icon: const Icon(Icons.nfc),
                label: const Text("Initialize NFC Payment"),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)
                ),
              ),
              const SizedBox(height: 30),
              Text(
                _nfcStatus,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _nfcStatus.contains("Failed") ? Colors.redAccent : Colors.white70,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
