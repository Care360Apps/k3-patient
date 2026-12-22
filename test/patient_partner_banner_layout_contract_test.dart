import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Patient Home uses the partner card with centered, uncropped artwork', () {
    final home = File('lib/Screen/Screens/Home.dart').readAsStringSync();
    final showcase = File('lib/brand/care360_partner_showcase.dart').readAsStringSync();
    expect(home, contains('Care360PartnerShowcase('));
    expect(showcase, contains('fit: BoxFit.contain'));
    expect(showcase, contains('alignment: Alignment.center'));
    expect(showcase, contains('height: 164'));
    expect(showcase, contains('onTap: () => _openPartner(slide)'));
    expect(showcase, contains('height: 254 * MediaQuery.textScalerOf(context)'));
  });
}
