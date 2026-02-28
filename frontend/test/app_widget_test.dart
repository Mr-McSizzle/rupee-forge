import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:rupee_forge/providers/app_state.dart';
import 'package:rupee_forge/screens/onboarding/onboarding_screen.dart';
import 'package:rupee_forge/screens/dashboard/home_dashboard.dart';
import 'package:rupee_forge/screens/payment/smart_router_screen.dart';
import 'package:rupee_forge/screens/insights_screen.dart';
import 'package:rupee_forge/screens/profile_screen.dart';

Widget createTestWidget(Widget child) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => AppState()),
    ],
    child: MaterialApp(
      home: Scaffold(body: child),
    ),
  );
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('RupeeForge Flutter UI Tests', () {
    testWidgets('1. Onboarding Flow Test - Starts and Navigates', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const OnboardingScreen()));
      await tester.pumpAndSettle();

      // View Welcome Page
      expect(find.textContaining('Welcome to RupeeForge'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);

      // Tap Next to navigate to KYC
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Aadhaar KYC Verification'), findsOneWidget);
    });

    testWidgets('2. Dashboard Score Gauge Component Render Test', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const HomeDashboardScreen()));
      await tester.pumpAndSettle();

      // Check if Forge Score card exists
      expect(find.text('Forge Score'), findsOneWidget);
      expect(find.text('UPI Balance'), findsOneWidget);
      expect(find.text('e-Rupee Balance'), findsOneWidget);
      expect(find.textContaining('/ 900'), findsOneWidget); // Score gauge bounds
    });

    testWidgets('3. Payment Router Nudge UI Test', (WidgetTester tester) async {
      final mockPayload = {
        'name': 'Amazon Delivery',
        'category': 'E-Commerce',
        'cbdc_enabled': true,
      };

      await tester.pumpWidget(createTestWidget(SmartRouterScreen(merchantData: mockPayload)));
      await tester.pumpAndSettle();

      // Check basic elements
      expect(find.textContaining('Amazon Delivery'), findsOneWidget);
      expect(find.byIcon(Icons.auto_awesome), findsWidgets);
    });

    testWidgets('4. Insights Charts Component Render Test', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const InsightsScreen()));
      await tester.pumpAndSettle();

      // Verify header and chart placeholders
      expect(find.textContaining('Financial Insights'), findsOneWidget);
      expect(find.textContaining('Gemini Anomaly Radar'), findsOneWidget);
    });

    testWidgets('5. Rule Settings Component UI Test', (WidgetTester tester) async {
      await tester.pumpWidget(createTestWidget(const ProfileScreen()));
      await tester.pumpAndSettle();

      // Verify configuration logic
      expect(find.textContaining('Programmable Rule Engine'), findsOneWidget);
      expect(find.byType(SwitchListTile), findsWidgets);
    });
  });
}
