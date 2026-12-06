import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../lib/family_care/family_care_preview.dart';

void main() {
  testWidgets('all Family Care paths open a preview without referral or booking', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: FamilyCareComingSoonTile()),
    ));
    await tester.tap(find.text('Family Care'));
    await tester.pumpAndSettle();
    expect(find.text('Coming soon in Family Care. These services and referrals are not available yet.'), findsOneWidget);
    expect(find.text('Who needs care?'), findsOneWidget);
    const paths = <String, String>{
      'pregnancy': 'Pregnancy and birth',
      'postnatal': 'After birth',
      'newborn': 'Newborn care',
      'parents': 'New parents and partners',
      'recovery': 'Recovery at home',
      'older-adults': 'Care for older adults',
    };
    for (final path in paths.entries) {
      final tile = find.byKey(ValueKey('family-care-${path.key}'));
      await tester.scrollUntilVisible(tile, 120, scrollable: find.byType(Scrollable).first);
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(find.text(path.value), findsOneWidget);
      expect(find.text('Coming soon. Referrals and bookings are not available yet.'), findsOneWidget);
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(TextButton), findsNothing);
      expect(find.byType(FilledButton), findsNothing);
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(FamilyCareComingSoonTile), findsOneWidget);
  });
}
