import 'package:doctro_patient/nearby/nearby_detail_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final title in ['Doctor details', 'Hospital details']) {
    testWidgets('removes native-map slot before $title and restores on Back',
        (tester) async {
      const mapKey = Key('synthetic-map-surface');
      var suspended = false;
      bool? mapWasPresentOnDetailBuild;
      await tester.pumpWidget(MaterialApp(
        home: StatefulBuilder(
          builder: (context, setState) => Scaffold(
            body: Column(children: [
              if (!suspended) const SizedBox(key: mapKey, height: 30),
              TextButton(
                onPressed: () => openNearbyDetail(
                  context: context,
                  suspendMap: () => setState(() => suspended = true),
                  resumeMap: () => setState(() => suspended = false),
                  builder: (_) {
                    mapWasPresentOnDetailBuild ??=
                        find.byKey(mapKey, skipOffstage: false).evaluate().isNotEmpty;
                    return Scaffold(body: Text(title));
                  },
                ),
                child: const Text('Open details'),
              ),
            ]),
          ),
        ),
      ));
      expect(find.byKey(mapKey), findsOneWidget);
      await tester.tap(find.text('Open details'));
      await tester.pumpAndSettle();
      expect(find.text(title), findsOneWidget);
      expect(mapWasPresentOnDetailBuild, isFalse);
      expect(find.byKey(mapKey, skipOffstage: false), findsNothing);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(mapKey), findsOneWidget);
      expect(find.text(title), findsNothing);
    });
  }
}
