import 'dart:async';

import 'package:doctro_patient/Screen/Setting/HealthWallet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget healthWalletApp(Future<bool> Function() checkSession) {
  return MaterialApp(
    home: HealthWalletScreen(checkPatientSession: checkSession),
    routes: {
      'Appointment': (_) => const Scaffold(body: Text('Appointment history')),
      'MedicineOrder': (_) => const Scaffold(body: Text('Medicine order history')),
    },
  );
}

void main() {
  const recordTitle = 'Consultations, prescriptions and reports';

  testWidgets('signed-in patient can use both existing history routes',
      (tester) async {
    await tester.pumpWidget(healthWalletApp(() async => true));
    await tester.pumpAndSettle();
    await tester.tap(find.text(recordTitle));
    await tester.pumpAndSettle();
    expect(find.text('Appointment history'), findsOneWidget);
    // The synthetic destination deliberately has no AppBar or Back button.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Medicine orders'));
    await tester.pumpAndSettle();
    expect(find.text('Medicine order history'), findsOneWidget);
  });

  testWidgets('pending or missing session disables both links', (tester) async {
    final session = Completer<bool>();
    await tester.pumpWidget(healthWalletApp(() => session.future));
    final records = find.widgetWithText(ListTile, recordTitle);
    final orders = find.widgetWithText(ListTile, 'Medicine orders');
    expect(tester.widget<ListTile>(records).onTap, isNull);
    expect(tester.widget<ListTile>(orders).onTap, isNull);
    session.complete(false);
    await tester.pumpAndSettle();
    expect(find.textContaining('Sign in again'), findsOneWidget);
    expect(tester.widget<ListTile>(records).onTap, isNull);
    expect(tester.widget<ListTile>(orders).onTap, isNull);
  });

  testWidgets('session lost after opening hub blocks route', (tester) async {
    var signedIn = true;
    await tester.pumpWidget(healthWalletApp(() async => signedIn));
    await tester.pumpAndSettle();
    signedIn = false;
    await tester.tap(find.text(recordTitle));
    await tester.pumpAndSettle();
    expect(find.textContaining('Sign in again'), findsOneWidget);
    expect(find.text('Appointment history'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });
}
