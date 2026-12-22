import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doctro_patient/const/preference.dart';
import 'package:doctro_patient/brand/care360_services_roadmap.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await SharedPreferenceHelper.init(offlineSandbox: true);
  });

  testWidgets('Guests can explore Family Care without opening protected services',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Care360ServicesRoadmap()));
    expect(find.text('Training'), findsOneWidget);
    expect(find.text('Workforce'), findsOneWidget);
    expect(find.text('Workforce & CNU training'), findsNothing);
    expect(find.byKey(const Key('roadmap-health-wallet')), findsNothing);
    final familyCare = find.byKey(const ValueKey(Care360PlannedModule.familyCare));
    await tester.ensureVisible(familyCare);
    await tester.tap(familyCare);
    await tester.pumpAndSettle();

    expect(find.text('Who needs care?'), findsOneWidget);
    expect(find.textContaining('referrals are not available yet'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Upcoming services'), findsOneWidget);
  }, timeout: const Timeout(Duration(seconds: 30)));

  testWidgets('Professional roadmap stays readable on a narrow large-text screen', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(MaterialApp(
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(1.6)), child: child!),
      home: const Care360ServicesRoadmap(professional: true)));
    await tester.scrollUntilVisible(find.text('Workforce'), 180);
    expect(find.text('Workforce'), findsOneWidget);
    expect(find.byKey(const ValueKey(Care360PlannedModule.familyCare)), findsNothing);
    await tester.drag(find.byType(ListView), const Offset(0, -800));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}

