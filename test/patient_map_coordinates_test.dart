import 'package:flutter_test/flutter_test.dart';
import 'package:doctro_patient/nearby/maplibre_marker_adapter.dart';

void main() {
  test('valid map coordinates do not treat the equator or prime meridian as invalid', () {
    expect(validMapCoordinates(0, 9), isTrue);
    expect(validMapCoordinates(9, 0), isTrue);
    expect(validMapCoordinates(9.06, 7.49), isTrue);
    expect(validMapCoordinates(0, 0), isFalse);
    expect(validMapCoordinates(double.nan, 7), isFalse);
    expect(validMapCoordinates(9, double.infinity), isFalse);
    expect(validMapCoordinates(91, 7), isFalse);
    expect(validMapCoordinates(9, -181), isFalse);
    expect(validMapCoordinates(null, 7), isFalse);
  });
}
