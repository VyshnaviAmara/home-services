import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_services/features/auth/presentation/screens/phone_login_screen.dart';

void main() {
  testWidgets('Phone login screen shows welcome text', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: PhoneLoginScreen()),
      ),
    );

    expect(find.text('Welcome to Home Services'), findsOneWidget);
    expect(find.text('Send OTP'), findsOneWidget);
  });
}
