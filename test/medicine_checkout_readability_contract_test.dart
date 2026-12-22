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
    expect(source, contains("resolve('medicine_prescription_stage')"));
    expect(source, contains("attempt['prescription_upload_id'] = key"));
    expect(source.indexOf('await _stagePrescription(attempt)'), lessThan(source.indexOf('Care360PaystackCheckout.start(')));
    expect(source, contains("quote['secure_prescription_ready'] != true"));
    expect(source, contains('Check payment and retry order confirmation'));
    expect(source, contains("resolve('medicine_checkout_status')"));
    expect(source, contains("case 'payment_verified':"));
    expect(source, contains("case 'payment_pending':"));
    final retry = source.split('Future<void> _retryConfirmation()')[1].split('@override')[0];
    expect(retry, isNot(contains('Care360PaystackCheckout.start')));
    expect(retry, isNot(contains('_storage.delete')));
    expect(source, contains("resolve('book_medicine')"));
    expect(helper.indexOf('await beforeOpen(session.reference)'), lessThan(helper.indexOf('Navigator.of(context).push<String>')));
  });

  test('Unusable cart attachments block review until a fresh PDF is chosen', () {
    final source = File('lib/Screen/Payment/MedicinePayment.dart').readAsStringSync();
    final load = source.split('Future<void> _load()')[1].split('_cartPayload()')[0];
    final select = source.split('Future<void> _choosePrescription()')[1]
        .split('Future<void> _stagePrescription')[0];
    final review = source.split('Future<void> _reviewAndPay()')[1]
        .split('Future<void> _confirmExisting')[0];
    expect(load, contains('attachments.length == 1 && await File(attachments.single).exists()'));
    expect(load, contains('else if (attachments.isNotEmpty)'));
    expect(load, contains('_prescriptionSelectionNeedsReview = true;'));
    expect(select.indexOf('_prescriptionSelectionNeedsReview = false;'),
        greaterThan(select.indexOf('path == null')));
    expect(review.indexOf('_prescriptionSelectionNeedsReview'),
        lessThan(review.indexOf("resolve('medicine_quote')")));
    expect(source, contains('onPressed:_busy||_prescriptionSelectionNeedsReview'));
  });
}
