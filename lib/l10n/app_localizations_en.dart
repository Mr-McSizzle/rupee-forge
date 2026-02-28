// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'RupeeForge';

  @override
  String get loginTitle => 'Login to RupeeForge';

  @override
  String get aadhaarPlaceholder => 'Aadhaar Number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get verifyOtp => 'Verify OTP';

  @override
  String get otpPlaceholder => 'Enter OTP';

  @override
  String get dashboardTitle => 'Dashboard';
}
