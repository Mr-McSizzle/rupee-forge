import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/dashboard/home_dashboard.dart';
import 'package:rupee_forge/screens/offline_pay_screen.dart'; // Mocks the 'Pay' tab
import 'package:rupee_forge/screens/payment/qr_scanner_screen.dart';
import 'package:rupee_forge/screens/insights_screen.dart';
import 'package:rupee_forge/screens/perks_screen.dart';
import 'package:rupee_forge/screens/profile_screen.dart';
import 'package:rupee_forge/screens/dashboard/merchant_dashboard.dart';
import 'package:rupee_forge/screens/widgets/merchant_qr_generator.dart';

class MainScreen extends StatelessWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, appState, child) {
        
          final screens = [
           appState.isMerchantMode ? const MerchantDashboardScreen() : const HomeDashboardScreen(),
           const OfflinePayScreen(), // 'Pay' action tab
           const InsightsScreen(),
           const PerksScreen(),
           const ProfileScreen(),
        ];

        return Scaffold(
          appBar: AppBar(
            title: const Text('RupeeForge', style: TextStyle(fontWeight: FontWeight.bold)),
            actions: [
              Row(
                children: [
                  const Text('Merchant'),
                  Switch(
                    value: appState.isMerchantMode,
                    activeColor: Theme.of(context).colorScheme.primary,
                    onChanged: (val) {
                      appState.toggleMerchantMode();
                    },
                  ),
                ],
              ),
              IconButton(onPressed: () {}, icon: const Icon(Icons.notifications_outlined))
            ],
          ),
          body: IndexedStack(
             index: appState.currentNavIndex,
             children: screens,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: appState.currentNavIndex,
            onDestinationSelected: (index) {
                appState.updateNavIndex(index);
            },
            destinations: const [
               NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: "Home"),
               NavigationDestination(icon: Icon(Icons.qr_code_scanner), selectedIcon: Icon(Icons.qr_code), label: "Pay"),
               NavigationDestination(icon: Icon(Icons.insights_outlined), selectedIcon: Icon(Icons.insights), label: "Insights"),
               NavigationDestination(icon: Icon(Icons.card_giftcard), selectedIcon: Icon(Icons.wallet_giftcard), label: "Perks"),
               NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: "Profile"),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () {
               if (appState.isMerchantMode) {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const MerchantQrGenerator()));
               } else {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => const QrScannerScreen()));
               }
            },
            icon: Icon(appState.isMerchantMode ? Icons.qr_code_2 : Icons.qr_code_scanner),
            label: Text(appState.isMerchantMode ? "Receive" : "Scan & Pay"),
            backgroundColor: Theme.of(context).colorScheme.tertiary,
            foregroundColor: Colors.white,
          ),
        );
      },
    );
  }
}
