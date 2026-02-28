import 'package:flutter_test/flutter_test.dart';
import 'package:rupee_forge/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const RupeeForgeApp());
    await tester.pumpAndSettle(const Duration(seconds: 4)); // Clear splash screen timers
    
    // Verify that RupeeForgeApp renders.
    expect(find.byType(RupeeForgeApp), findsOneWidget);
  });
}
