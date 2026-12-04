import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Medicine checkout quotes before payment and persists the same request for recovery', () {
    final source = File('lib/Screen/Payment/MedicinePayment.dart').readAsStringSync();
    final helper = File('lib/payments/care360_paystack_checkout.dart').readAsStringSync();
    expect(source, contains("resolve('medicine_quote')"));
    expect(source, contains("quote['checkout_ready'] != true"));
    expect(source, contains("quote['online_checkout_ready'] != true"));
    expect(source, contains('order_request_id'));
    expect(source, contains('expected_total'));
    expect(source, contains('FlutterSecureStorage'));
    expect(source, contains('beforeOpen:'));
    expect(source, contains('Retry order confirmation'));
    expect(source, contains("resolve('book_medicine')"));
    expect(helper.indexOf('await beforeOpen(session.reference)'), lessThan(helper.indexOf('Navigator.of(context).push<String>')));
  });
}
