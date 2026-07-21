import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:zpay_app/core/api_client.dart';
import 'package:zpay_app/main.dart';

import 'fakes.dart';

ZPayApp _buildFakeApp() {
  return ZPayApp(
    apiClient: ApiClient(),
    sessionStorage: FakeSessionStorage(),
    authService: FakeAuthService(),
    walletService: FakeWalletService(),
    transferService: FakeTransferService(),
    billsService: FakeBillsService(),
    rewardsService: FakeRewardsService(),
    userService: FakeUserService(),
  );
}

void main() {
  testWidgets('ZPay opens on the splash screen', (tester) async {
    await tester.pumpWidget(_buildFakeApp());

    expect(find.text('ZPay'), findsOneWidget);
    expect(find.text('Digital Wallet'), findsOneWidget);

    // Let the splash screen's bootstrap timer finish so it doesn't leak into the
    // next test as a pending timer.
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();
  });

  testWidgets('signup -> OTP -> PIN flow reaches the dashboard', (tester) async {
    await tester.pumpWidget(_buildFakeApp());

    // Splash waits on AuthProvider.bootstrap() plus a minimum display duration.
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text('Pay faster with ZPay'), findsOneWidget);
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Next'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Get Started'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(OutlinedButton, 'Create Account'));
    await tester.pumpAndSettle();

    final formFields = find.byType(TextFormField);
    expect(formFields, findsNWidgets(4));
    await tester.enterText(formFields.at(0), 'Aayush Shrestha');
    await tester.enterText(formFields.at(1), '9812345678');
    await tester.enterText(formFields.at(2), 'aayush@zpay.test');
    await tester.enterText(formFields.at(3), 'TestPass123');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Sign Up'));
    await tester.pumpAndSettle();

    // OTP screen: the dev-mode code is echoed back since no SMS provider is wired up.
    expect(find.textContaining('123456'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, '123456');
    await tester.pumpAndSettle();

    // PIN creation: enter the same 4-digit PIN twice.
    final pinFields = find.byType(TextField);
    await tester.enterText(pinFields.at(0), '1234');
    await tester.pump();
    await tester.enterText(pinFields.at(1), '1234');
    await tester.pumpAndSettle();

    expect(find.text('Hi, Aayush'), findsOneWidget);
    expect(find.text('Wallet Balance'), findsOneWidget);
  });
}
