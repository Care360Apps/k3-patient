import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Medicine checkout guards missing payment selection and optional prescription', () {
    final source = File('lib/Screen/Payment/MedicinePayment.dart').readAsStringSync();
    expect(source, contains('Medicine checkout'));
    expect(source, contains('loading || _paystackSubmitting || _payment == null'));
    expect(source, contains('if (listData.isEmpty)'));
    expect(source, contains("prescriptionFilePath ?? ''"));
    expect(source, contains('Care360PaystackCheckout.start'));
  });
}
