import 'package:doctro_patient/Screen/Setting/HealthWallet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget healthWalletApp({
  required bool Function() session,
  required Future<HealthWalletAvailability> Function() load,
}) {
  return MaterialApp(
    home: HealthWalletScreen(hasPatientSession: session, loadAvailability: load),
    routes: {
      'Appointment': (_) => const Scaffold(body: Text('Existing appointment route')),
      'MedicineOrder': (_) => const Scaffold(body: Text('Existing medicine order route')),
    },
  );
}

void main() {
  testWidgets('gated wallet keeps records and orders available', (tester) async {
    await tester.pumpWidget(healthWalletApp(
      session: () => true,
      load: () async => HealthWalletAvailability.unavailable,
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Wallet payments are currently unavailable'), findsOneWidget);
    await tester.tap(find.text('Consultations, prescriptions and reports'));
    await tester.pumpAndSettle();
    expect(find.text('Existing appointment route'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Medicine orders'));
    await tester.tap(find.text('Medicine orders'));
    await tester.pumpAndSettle();
    expect(find.text('Existing medicine order route'), findsOneWidget);
  });

  testWidgets('missing session performs no wallet read or record navigation',
      (tester) async {
    var reads = 0;
    await tester.pumpWidget(healthWalletApp(
      session: () => false,
      load: () async {
        reads++;
        return HealthWalletAvailability.available;
      },
    ));
    await tester.pumpAndSettle();
    expect(reads, 0);
    expect(find.textContaining('Sign in again'), findsOneWidget);
    final records = find.widgetWithText(ListTile, 'Consultations, prescriptions and reports');
    expect(tester.widget<ListTile>(records).onTap, isNull);
    expect(find.text('Check again'), findsNothing);
  });

  testWidgets('transient failure retries availability without offering payment',
      (tester) async {
    var reads = 0;
    await tester.pumpWidget(healthWalletApp(
      session: () => true,
      load: () async => reads++ == 0
          ? HealthWalletAvailability.retry
          : HealthWalletAvailability.available,
    ));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not check'), findsOneWidget);
    await tester.tap(find.text('Check again'));
    await tester.pumpAndSettle();
    expect(reads, 2);
    expect(find.textContaining('Wallet access is available'), findsOneWidget);
    expect(find.text('Check again'), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });
}
