import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rootx/main.dart';

void main() {
  testWidgets('Splash screen transitions to home screen', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(
      const ProviderScope(child: EliteCutsApp()),
    );

    // Verify that the splash screen text is in the tree initially
    expect(find.text('ELITE CUTS'), findsOneWidget);

    // Wait for all animations and routing to complete
    await tester.pumpAndSettle();

    // Verify that the app navigated to the home screen
    expect(find.text('Home — Coming Soon'), findsOneWidget);
  });
}
