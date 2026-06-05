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

  testWidgets('Service details page navigation and rendering', (WidgetTester tester) async {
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

    // Scroll the main page down to make the services card visible and clickable
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -250));
    await tester.pumpAndSettle();

    // Tap the first signature service card
    await tester.tap(find.text('Precision Cut'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are on the Service Details page
    expect(find.text('The Executive Grooming'), findsOneWidget);
    expect(find.text('75 Minutes'), findsOneWidget);
    expect(find.text('\$125.00'), findsOneWidget);
    expect(find.text('Precision Tailoring'.toUpperCase()), findsOneWidget);
    expect(find.text('Visual Mastery'), findsOneWidget);

    // Tap the back button
    await tester.tap(find.byIcon(Icons.arrow_back_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are back on the Home screen
    expect(find.text('Elite Cuts'), findsOneWidget);

    // Go to Service details page again by clicking "Precision Cut"
    // Scroll the main page down again
    await tester.drag(find.byType(SingleChildScrollView).first, const Offset(0, -250));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Precision Cut'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));



    // Verify we are on the Service Details page again
    expect(find.text('The Executive Grooming'), findsOneWidget);

    // Tap the "Home" tab item in the bottom navigation
    await tester.tap(find.text('Home'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are back on the Home screen
    expect(find.text('Elite Cuts'), findsOneWidget);
  });

  testWidgets('Booking page navigation and confirmation flow', (WidgetTester tester) async {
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

    // Tap the "Bookings" tab in bottom navigation
    await tester.tap(find.text('Bookings'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));

    // Verify we are on the Bookings page
    expect(find.text('The Signature Royal Cut'), findsOneWidget);
    expect(find.text('\$85'), findsOneWidget);
    expect(find.text('October 2023'), findsOneWidget);
    expect(find.text('Available Slots'), findsOneWidget);

    // Tap available time slot "10:30 AM"
    await tester.tap(find.text('10:30 AM'));
    await tester.pump();

    // Fill in client details
    final textFields = find.byType(TextField);
    expect(textFields, findsNWidgets(3));
    await tester.enterText(textFields.at(0), 'Julian Sterling');
    await tester.enterText(textFields.at(1), '+1 (555) 000-0000');
    await tester.enterText(textFields.at(2), 'Prefer soft blades.');
    await tester.pump();

    // Scroll to CONFIRM BOOKING button and tap it
    await tester.ensureVisible(find.text('CONFIRM BOOKING'));
    await tester.tap(find.text('CONFIRM BOOKING'));
    await tester.pump();

    // Verify SECURING loading state is active
    expect(find.text('SECURING...'), findsOneWidget);

    // Wait for booking simulation timer to finish
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 600));

    // Verify dedicated success page displays


    expect(find.text('Booking Confirmed'), findsOneWidget);
    expect(find.text('We\'ve saved a seat for you at the gallery.'), findsOneWidget);
    expect(find.text('The Signature Royal Cut'), findsOneWidget);
    expect(find.text('Oct 5, 10:30 AM'), findsOneWidget);
    expect(find.text('Julian Vane'), findsOneWidget);

    // Verify buttons exist
    expect(find.text('ADD TO CALENDAR'), findsOneWidget);
    expect(find.text('WHATSAPP'), findsOneWidget);
    expect(find.text('CALL US'), findsOneWidget);

    // Tap BACK TO HOME to return home
    await tester.ensureVisible(find.text('BACK TO HOME'));
    await tester.tap(find.text('BACK TO HOME'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1000));


    // Verify we are back on the Home screen
    expect(find.text('Elite Cuts'), findsOneWidget);
  });

}



