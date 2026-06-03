import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:home_services/features/auth/presentation/widgets/auth_modal.dart';

void main() {
  testWidgets('Auth modal shows phone step welcome text', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: Scaffold(body: AuthModal())),
      ),
    );
    await tester.pump(); // animation frame

    expect(find.text('Send OTP'), findsOneWidget);
    expect(find.textContaining('Welcome to'), findsOneWidget);
  });
}
