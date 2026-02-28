import 'dart:convert';
import 'package:crypto/crypto.dart';

class NFCService {
  /// Generates a mock Offline CBDC Token containing an ECDSA mock signature.
  static Map<String, dynamic> generateOfflineToken(
    String fromWallet,
    double amount,
    String category,
  ) {
    final int timestamp = DateTime.now().millisecondsSinceEpoch ~/ 1000;

    // Generate a unique 8-character hex nonce
    final String nonce = md5
        .convert(utf8.encode('$fromWallet$amount$timestamp'))
        .toString()
        .substring(0, 8);

    // Mock ECDSA Signature formatted precisely for the Python backend's `offline_crypto.py`
    final String signature = 'valid_ecdsa_$amount';

    return {
      'from_wallet': fromWallet,
      'amount': amount,
      'category': category,
      'nonce': nonce,
      'timestamp': timestamp,
      'signature': signature,
    };
  }
}
