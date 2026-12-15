import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:humumar_merchant/main.dart';

void main() {
  testWidgets(
      'Full Merchant flow: Login -> Dashboard -> Orders -> Catalogue -> Profile -> Registration',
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

    // 1. Merchant Login
    expect(find.text('HUMUMAR'), findsOneWidget);
    expect(find.text('Welcome Back'), findsOneWidget);

    await tester.tap(find.text('Demo: rahul@freshmart.in / 123456'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    // 2. Dashboard (default post-login landing screen)
    expect(find.text('Orders Overview'), findsOneWidget);
    expect(find.text('Order Report'), findsOneWidget);
    expect(find.text('Fresh Mart'), findsOneWidget);

    // Switch Dashboard segment to Earnings
    await tester.tap(find.text('Earnings'));
    await tester.pumpAndSettle();
    expect(find.text('Total Earning'), findsOneWidget);
    expect(find.text('Past Payout Cycle'), findsOneWidget);

    // 3. Switch to Orders Tab
    await tester.tap(find.text('Orders').last);
    await tester.pumpAndSettle();
    expect(find.text('Bluetooth Printer'), findsOneWidget);
    expect(find.text('#HM-2026-1048'), findsOneWidget);

    // Accept the new order
    await tester.tap(find.text('Accept Order'));
    await tester.pumpAndSettle();

    // 4. Switch to Catalogue Tab
    await tester.tap(find.text('Catalogue'));
    await tester.pumpAndSettle();
    expect(find.text('Store Catalogue'), findsOneWidget);
    expect(find.text('All Products'), findsOneWidget);
    expect(find.text('Categories'), findsOneWidget);
    expect(find.text('Add-ons'), findsOneWidget);
    expect(find.text('Inventory'), findsOneWidget);

    // Open All Products and verify seeded product renders
    await tester.tap(find.text('All Products'));
    await tester.pumpAndSettle();
    expect(find.text('Aashirvaad Shudh Chakki Atta'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 5. Switch to Profile Tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Merchant Profile'), findsOneWidget);
    expect(find.text('Rahul Sharma'), findsOneWidget);
    expect(find.text('Open'), findsOneWidget);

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

    // 6. Navigate to Create Merchant Account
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

    expect(
      find.text(
        'Your merchant account has been created successfully. Please wait for admin verification.',
      ),
      findsOneWidget,
    );
  });
}
