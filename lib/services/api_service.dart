import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

class ApiService {
  // Use 10.0.2.2 for Android Emulator, localhost for Web/Desktop
  final String baseUrl = kIsWeb ? 'http://localhost:8000/api/v1' : 'http://10.0.2.2:8000/api/v1';

  Future<Map<String, double>> getWalletBalances() async {
    try {
      final response = await http.get(Uri.parse('\$baseUrl/wallet/balances'), headers: {'Authorization': 'Bearer mock_token'});
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        double upi = 0.0;
        double erupee = 0.0;
        String upiId = "";
        String erupeeId = "";
        for (var wallet in data) {
          if (wallet['type'] == 'UPI') {
             upi = wallet['balance'].toDouble();
             upiId = wallet['wallet_id'];
          } else if (wallet['type'] == 'e-Rupee') {
             erupee = wallet['balance'].toDouble();
             erupeeId = wallet['wallet_id'];
          }
        }
        return {'UPI': upi, 'e-Rupee': erupee, 'upi_id': double.tryParse(upiId) ?? 0, 'erupee_id': double.tryParse(erupeeId) ?? 0}; // Storing IDs as double is ugly, let's just use string in app_state maybe. Let's return dynamic map.
      }
    } catch (e) {
      debugPrint("API Error getWalletBalances: \$e");
    }
    return {'UPI': 15000.50, 'e-Rupee': 2500.00}; // Fallback
  }
  
  Future<Map<String, dynamic>> getWalletBalancesData() async {
    try {
      final response = await http.get(Uri.parse('\$baseUrl/wallet/balances'), headers: {'Authorization': 'Bearer mock_token'});
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        double upi = 0.0;
        double erupee = 0.0;
        String upiId = "upi_user_1";
        String erupeeId = "cbdc_user_1";
        for (var wallet in data) {
          if (wallet['type'] == 'UPI') {
             upi = wallet['balance'].toDouble();
             upiId = wallet['wallet_id'];
          } else if (wallet['type'] == 'e-Rupee') {
             erupee = wallet['balance'].toDouble();
             erupeeId = wallet['wallet_id'];
          }
        }
        return {'UPI': upi, 'e-Rupee': erupee, 'upi_id': upiId, 'erupee_id': erupeeId}; 
      }
    } catch (e) {
      debugPrint("API Error getWalletBalancesData: \$e");
    }
    return {'UPI': 15000.50, 'e-Rupee': 2500.00, 'upi_id': 'upi_user_1', 'erupee_id': 'cbdc_user_1'}; // Fallback
  }

  Future<int> getCreditScore() async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl/credit/evaluate'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer mock_token'},
        body: json.encode({
          "user_id": "user_1",
          "salary_freq": 2,
          "emi_consistency": 0.9,
          "volatility": 0.1,
          "savings_rate": 0.4,
          "e_rupee_usage": 0.5,
          "ai_patterns": 0.8
        })
      );
      if (response.statusCode == 200) {
         final data = json.decode(response.body);
         return data['final_score'];
      }
    } catch (e) {
      debugPrint("API Error getCreditScore: \$e");
    }
    return 750; // Fallback
  }

  Future<Map<String, dynamic>> postTransaction(String fromWallet, double amount, String category) async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl/wallet/transfer'),
         headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer mock_token'},
         body: json.encode({
           "from_wallet": fromWallet,
           "to_address": "merchant_xyz",
           "amount": amount,
           "category": category
         })
      );
      
      final data = json.decode(response.body);
      return {'statusCode': response.statusCode, 'data': data};
    } catch (e) {
      debugPrint("API Error postTransaction: \$e");
      return {'statusCode': 500, 'data': {'detail': e.toString()}};
    }
  }

  Future<String> chatWithAI(String prompt) async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl/insights/cfo-chat'),
         headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer mock_token'},
         body: json.encode({"prompt": prompt})
      );
      if (response.statusCode == 200) {
         final data = json.decode(response.body);
         return data['reply'];
      }
    } catch (e) {
      debugPrint("API Error chatWithAI: \$e");
    }
    return "The connection to the AI CFO was lost. Please verify backend status.";
  }

  Future<bool> deployRules(String jsonRules) async {
    // Simulating API call as there's no actual POST route in rule_engine.py to upload rules
    await Future.delayed(const Duration(seconds: 1));
    try {
       json.decode(jsonRules); // Validate it's proper JSON
       return true;
    } catch (e) {
       return false;
    }
  }

  Future<Map<String, dynamic>> calculateCashback(double amount, String merchantCategory, bool isERupee) async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl/cashback/calculate'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer mock_token'},
        body: json.encode({
          "transaction_amount": amount,
          "merchant_category": merchantCategory,
          "is_cbdc": isERupee
        })
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint("API Error calculateCashback: \$e");
    }
    return {"cashback_amount": 0.0, "message": "Cashback calculation failed.", "sponsor": "None"};
  }

  Future<List<dynamic>> getLoanOffers() async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl/loans/offers'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer mock_token'},
        body: json.encode({
          "credit_score": 750, // Ideally pulled from AppState
          "requested_amount": 300000
        })
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint("API Error getLoanOffers: \$e");
    }
    return [
       {"provider": "HDFC_MOCK", "interest_rate_pct": 10.2, "max_tenure_months": 36, "approval_chance": "PRE_APPROVED"}
    ]; // Fallback
  }

  Future<Map<String, dynamic>> acceptLoanOffer(String offerId, double amount, String purpose) async {
    try {
      final response = await http.post(
        Uri.parse('\$baseUrl/loans/accept'),
        headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer mock_token'},
        body: json.encode({
          "offer_id": offerId,
          "amount": amount,
          "purpose": purpose
        })
      );
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
    } catch (e) {
      debugPrint("API Error acceptLoanOffer: \$e");
    }
    return {"status": "FAILED", "message": "Loan Disbursal Failed."};
  }

  Future<Map<String, dynamic>> getMerchantAnalytics() async {
    // Mocking merchant analytics as there's no backend endpoint yet
    await Future.delayed(const Duration(milliseconds: 500));
    return {
       "total_inflow": "4.2M",
       "trend": "+12.4%",
       "active_credits": "1.8M",
       "transactions": 1245,
       "peak_volume": "850k"
    };
  }
}
