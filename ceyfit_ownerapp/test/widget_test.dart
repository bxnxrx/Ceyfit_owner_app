import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../lib/main.dart';
import '../lib/login_page.dart';
import '../lib/gym_owner_dashboard.dart';

void main() {
  testWidgets('CeyFit app launches and shows login page',
      (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CeyFitApp());

    // Wait for animations to complete
    await tester.pumpAndSettle();

    // Verify that our app launches successfully
    expect(find.byType(MaterialApp), findsOneWidget);

    // Verify that the login page is displayed
    expect(find.byType(LoginPage), findsOneWidget);

    // Verify key login elements are present
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Sign in to your gym management account'), findsOneWidget);

    // Verify form fields exist
    expect(find.byType(TextFormField),
        findsNWidgets(2)); // Username and password fields

    // Verify login button exists
    expect(find.text('Sign In'), findsOneWidget);

    // Verify forgot password link
    expect(find.text('Forgot your password?'), findsOneWidget);
  });

  testWidgets('Login form validation works', (WidgetTester tester) async {
    await tester.pumpWidget(const CeyFitApp());
    await tester.pumpAndSettle();

    // Try to submit empty form
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Should show validation errors
    expect(find.text('Username is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('Login with valid credentials', (WidgetTester tester) async {
    await tester.pumpWidget(const CeyFitApp());
    await tester.pumpAndSettle();

    // Enter valid credentials
    await tester.enterText(find.byType(TextFormField).first, 'admin');
    await tester.enterText(find.byType(TextFormField).last, '1234');

    // Submit form
    await tester.tap(find.text('Sign In'));
    await tester.pump();

    // Wait for login process and navigation
    await tester.pumpAndSettle(const Duration(seconds: 3));

    // Should navigate to dashboard - check for dashboard content instead
    expect(find.text('Good morning, Owner! 👋'), findsOneWidget);
  });
}
