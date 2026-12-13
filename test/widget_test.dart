import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humumar_merchant/main.dart';

void main() {
  testWidgets('Full Merchant flow: Login -> Profile -> 3-step Registration',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const ProviderScope(
        child: HumumarMerchantApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Screen 2: Merchant Login
    expect(find.text('HUMUMAR'), findsOneWidget);
    expect(find.text('Merchant'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Continue with OTP'), findsOneWidget);

    // Fill demo credentials and log in to Screen 3: Merchant Profile
    await tester.tap(find.text('Demo: rahul@freshmart.in / 123456'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Merchant Profile'), findsOneWidget);
    expect(find.text('Rahul Sharma'), findsOneWidget);
    expect(find.text('Fresh Mart'), findsOneWidget);
    expect(find.text('Grocery'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    // Toggle store status Open -> Closed
    await tester.tap(find.text('Store Status'));
    await tester.pumpAndSettle();
    expect(find.text('Closed'), findsOneWidget);

    // Log out back to Login
    await tester.drag(
      find.byType(SingleChildScrollView).last,
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Logout'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Logout'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome Back'), findsOneWidget);

    // Navigate to Screen 1: Create Merchant Account
    await tester.drag(
      find.byType(SingleChildScrollView),
      const Offset(0, -400),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Create Merchant\nAccount'), findsOneWidget);

    // Step 1: Personal Details
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your full name'),
      'Anita Verma',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter 10-digit mobile number'),
      '9876501234',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter your email address'),
      'anita@vermastores.in',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Create a password'),
      'secret123',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Re-enter your password'),
      'secret123',
    );

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    // Step 2: Shop Details
    expect(find.textContaining('Shop Name'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Fresh Mart'),
      'Verma Textiles',
    );
    await tester.tap(find.text('Clothing'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Continue'));
    await tester.pumpAndSettle();

    // Step 3: Address Details
    expect(find.textContaining('PIN Code'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. West Bengal'),
      'Odisha',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Kolkata').first,
      'Khordha',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'e.g. Kolkata').last,
      'Bhubaneswar',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Street, Sector, or Area name'),
      'Patia',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, '6-digit PIN code (e.g. 700001)'),
      '751024',
    );

    await tester
        .ensureVisible(find.widgetWithText(ElevatedButton, 'Submit Registration'));
    await tester.tap(find.widgetWithText(ElevatedButton, 'Submit Registration'));
    await tester.pumpAndSettle();

    // Verify confirmation dialog message
    expect(
      find.text(
        'Your merchant account has been created successfully. Please wait for admin verification.',
      ),
      findsOneWidget,
    );
  });
}
