import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/main_screen.dart';
import 'package:rupee_forge/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  bool _aiConsent = true;
  bool _ruleConsent = true;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() async {
    if (_currentPage < 3) {
      _pageController.nextPage(
          duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      // Finalize Onboarding and Route to Dashboard
      SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isFirstLaunch', false);
      
      if (mounted) {
         Navigator.pushReplacement(
             context, MaterialPageRoute(builder: (context) => const MainScreen()));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                children: [
                   _buildWelcomePage(),
                   _buildKycConnectPage(),
                   _buildBankConnectPage(),
                   _buildConsentsPage(),
                ],
              ),
            ),
            _buildBottomControls(),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomePage() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.rocket_launch, size: 80, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 24),
          Text("Sign Up for RupeeForge", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          const Text("Unified wallets, intelligent insights, and CBDC access.", textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: Colors.grey)),
          const SizedBox(height: 48),
          ElevatedButton.icon(
             onPressed: () async {
                await AuthService().signInWithGoogle();
                if (mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mock Google Sign-In Successful")));
                   _nextPage();
                }
             },
             icon: const Icon(Icons.g_mobiledata, size: 30),
             label: const Text("Continue with Google"),
             style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
             onPressed: () async {
                await AuthService().signInWithPhone("9876543210");
                 if (mounted) {
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mock Phone Sign-In Successful")));
                   _nextPage();
                }
             },
             icon: const Icon(Icons.phone),
             label: const Text("Continue with Phone"),
             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
             onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Mock Email Sign-In Triggered")));
                _nextPage();
             },
             icon: const Icon(Icons.email),
             label: const Text("Continue with Email"),
             style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
          )
        ],
      ),
    );
  }

  Widget _buildKycConnectPage() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           Icon(Icons.fingerprint, size: 100, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 32),
          Text("Aadhaar KYC Verification", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Text("Link your identity securely to start forging your financial profile.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () async {
               bool success = await AuthService().verifyAadhaarOtp("123412341234", "123456");
               if (mounted) {
                  if (success) {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Aadhaar Verified! Identity linked securely.")));
                  } else {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("KYC Failed.")));
                  }
               }
            },
            icon: const Icon(Icons.verified_user),
            label: const Text("Pre-verify Aadhaar (Mock)"),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildBankConnectPage() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.account_balance, size: 100, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 32),
          Text("Aggregate Your Wealth", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          const Text("Connect UPI and e-Rupee wallets instantly via our secure Account Aggregator mocks.", textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: () async {
               // Mocking a network delay to aggregator then syncing AppState
               ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Connecting securely to AA mock...")));
               await Future.delayed(const Duration(seconds: 1));
               if (mounted) {
                  Provider.of<AppState>(context, listen: false).initializeData();
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("UPI & e-Rupee wallets dynamically linked.")));
               }
            },
            icon: const Icon(Icons.link),
            label: const Text("Add Bank Account"),
            style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
          )
        ],
      ),
    );
  }

  Widget _buildConsentsPage() {
     return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
           Icon(Icons.security, size: 100, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 32),
          Text("Data Consents", style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold), textAlign: TextAlign.center),
          const SizedBox(height: 24),
          SwitchListTile(
            title: const Text("Enable AI Insights"),
            subtitle: const Text("Allow Gemini to categorize spends & forecast trends."),
            value: _aiConsent,
            activeColor: Theme.of(context).colorScheme.primary,
            onChanged: (val) => setState(() => _aiConsent = val),
          ),
          SwitchListTile(
            title: const Text("Enable Rule Engine"),
            subtitle: const Text("Allow auto-saves and category purpose-locks."),
            value: _ruleConsent,
            activeColor: Theme.of(context).colorScheme.primary,
            onChanged: (val) => setState(() => _ruleConsent = val),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomControls() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: List.generate(4, (index) => _buildDot(index)),
          ),
          ElevatedButton(
            onPressed: _nextPage,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            ),
            child: Text(_currentPage == 3 ? "Get Started" : "Next"),
          )
        ],
      ),
    );
  }

  Widget _buildDot(int index) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(right: 8),
      height: 8,
      width: _currentPage == index ? 24 : 8,
      decoration: BoxDecoration(
        color: _currentPage == index ? Theme.of(context).colorScheme.primary : Colors.grey.shade700,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}
