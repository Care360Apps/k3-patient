import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import '../lib/trains/trains_catalogue.dart';

void main() {
  testWidgets('Trains reports actual empty course count', (tester) async {
    await tester.pumpWidget(MaterialApp(home: TrainsCatalogue(loader: () async => [])));
    await tester.pumpAndSettle();
    expect(find.text('0 matching courses'), findsOneWidget);
    await tester.ensureVisible(find.text('No published courses yet. Please check back soon.'));
    expect(find.text('No published courses yet. Please check back soon.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
