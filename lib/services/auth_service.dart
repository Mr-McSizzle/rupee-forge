import 'dart:convert';
import 'package:flutter/foundation.dart';

class AuthService {
  // Singleton Pattern
  static final AuthService _instance = AuthService._internal();
  factory AuthService() => _instance;
  AuthService._internal();

  bool _isAuthenticated = false;
  String _mockJwt = "";
  
  bool get isAuthenticated => _isAuthenticated;
  String get mockJwt => _mockJwt;

  Future<bool> signInWithGoogle() async {
    await Future.delayed(const Duration(seconds: 1)); // Mock network
    _isAuthenticated = true;
    _mockJwt = base64Encode(utf8.encode("google_user_mock"));
    return true;
  }
  
  Future<bool> signInWithPhone(String phone) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock network
    _isAuthenticated = true;
    _mockJwt = base64Encode(utf8.encode("phone_user_mock:\$phone"));
    return true;
  }
  
  Future<bool> verifyAadhaarOtp(String aadhaar, String otp) async {
    await Future.delayed(const Duration(seconds: 1)); // Mock FIU delay
    if (otp == "123456" && aadhaar.length == 12) {
       return true;
    }
    return false;
  }

  void logout() {
    _isAuthenticated = false;
    _mockJwt = "";
  }
}
