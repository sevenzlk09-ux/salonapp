import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rootx/main.dart';

void main() {
  testWidgets('Splash screen transitions to onboarding screen', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(
      const ProviderScope(child: EliteCutsApp()),
    );

    // Verify that the splash screen text is in the tree initially
    expect(find.text('ELITE CUTS'), findsOneWidget);

    // Wait for all animations and routing to complete
    await tester.pumpAndSettle();

    // Verify that the app navigated to the onboarding screen
    expect(find.text('EST. 1994'), findsOneWidget);
  });

  testWidgets('Forgot password navigation and success flow', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(
      const ProviderScope(child: EliteCutsApp()),
    );

    // Wait for splash animation to finish
    await tester.pumpAndSettle();

    // Tap SKIP on Onboarding screen to go to Login page
    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();

    // Verify we are on the Login screen
    expect(find.text('Your Chair Awaits'), findsOneWidget);

    // Tap "Forgot Password?"
    await tester.tap(find.text('Forgot Password?'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are on the Forgot Password screen
    expect(find.text('Reset Your Password'), findsOneWidget);

    // Enter valid email address
    await tester.enterText(find.byType(TextFormField), 'sevenzlk09@gmail.com');
    await tester.pump();

    // Tap "SEND RESET LINK"
    await tester.ensureVisible(find.text('SEND RESET LINK'));
    await tester.tap(find.text('SEND RESET LINK'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are on the Forgot Password Success screen
    expect(find.text('Check Your Email'), findsOneWidget);

    // Tap "Back to Sign In"
    await tester.ensureVisible(find.text('Back to Sign In'));
    await tester.tap(find.text('Back to Sign In'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are back on the Login screen
    expect(find.text('Your Chair Awaits'), findsOneWidget);
  });
}
