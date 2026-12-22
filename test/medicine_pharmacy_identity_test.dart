import 'package:doctro_patient/model/medicine_details_model.dart';
import 'package:flutter_test/flutter_test.dart';

int? pharmacy(Map<String, dynamic> fields) => MedicineDetails.fromJson(
      {'success': true, 'data': fields},
    ).data?.pharmacyId;

void main() {
  test('cart can discover the pharmacy without a prior directory visit', () {
    expect(pharmacy({'pharmacy_id': 6}), 6);
    expect(pharmacy({'pharmacy_id': '6', 'pharamacy_id': 9}), 6);
  });

  test('legacy API responses still work and invalid IDs are rejected', () {
    expect(pharmacy({'pharamacy_id': '9'}), 9);
    expect(pharmacy({}), isNull);
    expect(pharmacy({'pharmacy_id': 0}), isNull);
    expect(pharmacy({'pharmacy_id': 'bad', 'pharamacy_id': 9}), isNull);
  });
}
