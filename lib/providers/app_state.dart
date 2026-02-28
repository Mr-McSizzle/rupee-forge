import 'package:flutter/foundation.dart';
import 'package:rupee_forge/services/api_service.dart';

class AppState extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  bool _isMerchantMode = false;
  double _upiBalance = 15000.50; // Fallback
  double _erupeeBalance = 2500.00; // Fallback
  String _upiWalletId = "upi_user_1";
  String _erupeeWalletId = "cbdc_user_1";
  int _currentNavIndex = 0;
  int _forgeScore = 750;

  bool get isMerchantMode => _isMerchantMode;
  double get upiBalance => _upiBalance;
  double get erupeeBalance => _erupeeBalance;
  int get currentNavIndex => _currentNavIndex;
  int get forgeScore => _forgeScore;
  
  AppState() {
    initializeData();
  }

  Future<void> initializeData() async {
    final balances = await _apiService.getWalletBalancesData();
    _upiBalance = balances['UPI'];
    _erupeeBalance = balances['e-Rupee'];
    _upiWalletId = balances['upi_id'];
    _erupeeWalletId = balances['erupee_id'];
    
    _forgeScore = await _apiService.getCreditScore();
    notifyListeners();
  }

  void toggleMerchantMode() {
    _isMerchantMode = !_isMerchantMode;
    notifyListeners();
  }

  void updateNavIndex(int index) {
    _currentNavIndex = index;
    notifyListeners();
  }
  
  void simulateTransaction(double amount, bool isERupee) {
    if (isERupee) {
      _erupeeBalance -= amount;
    } else {
      _upiBalance -= amount;
    }
    notifyListeners();
  }

  Future<Map<String, dynamic>> processNetworkTransaction(double amount, bool isERupee, String category) async {
    String fromWallet = isERupee ? _erupeeWalletId : _upiWalletId;
    final res = await _apiService.postTransaction(fromWallet, amount, category);
    
    if (res['statusCode'] == 200) {
      if (isERupee) {
        _erupeeBalance -= amount;
      } else {
        _upiBalance -= amount;
      }
      notifyListeners();
    }
    return res;
  }
}
