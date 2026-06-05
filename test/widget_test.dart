import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rootx/main.dart';
import 'package:rootx/core/router/app_router.dart';

void main() {
  setUp(() {
    appRouter.go('/splash');
  });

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

  testWidgets('Home screen rendering and navigation', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(
      const ProviderScope(child: EliteCutsApp()),
    );

    // Wait for splash animation to finish
    await tester.pumpAndSettle();

    // Tap SKIP on Onboarding screen to go to Login page
    await tester.tap(find.text('SKIP'));
    await tester.pumpAndSettle();

    // Scroll to and tap "Continue as Guest"
    await tester.ensureVisible(find.text('Continue as Guest'));
    await tester.tap(find.text('Continue as Guest'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are on the Home screen
    expect(find.text('Elite Cuts'), findsOneWidget);
    expect(find.text('Our Signature Services'), findsOneWidget);
    expect(find.text('The Elite Standard'), findsOneWidget);
    expect(find.text('Whispers of Perfection'), findsOneWidget);

    // Verify bottom navigation bar items
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Bookings'), findsOneWidget);

    // Verify floating action calendar button and tab icon exist
    expect(find.byIcon(Icons.calendar_month_rounded), findsNWidgets(2));
  });
}

