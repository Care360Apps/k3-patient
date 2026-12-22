import 'dart:io';

import 'package:doctro_patient/const/prefConstatnt.dart';
import 'package:doctro_patient/const/preference.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<int> readLoginId(Object? raw) async {
    SharedPreferences.setMockInitialValues(<String, Object>{
      if (raw != null) Preferences.userId: raw,
    });
    await SharedPreferenceHelper.init(offlineSandbox: true);
    return SharedPreferenceHelper.getStoredPositiveId(Preferences.userId);
  }

  test('accepts the decimal string written by Patient sign-in', () async {
    expect(await readLoginId('42'), 42);
    expect(await readLoginId(' 42 '), 42);
    expect(await readLoginId(42), 42);
  });

  test('invalid or absent account identifiers fail closed', () async {
    for (final raw in <Object?>[null, 0, -1, 'N_A', '', '1.2', '0x2a', false]) {
      expect(await readLoginId(raw), 0);
    }
  });

  test('Review and its same-user guard use the same account ID reader', () {
    final source = File('lib/Screen/Payment/MedicinePayment.dart').readAsStringSync();
    const read = 'SharedPreferenceHelper.getStoredPositiveId(Preferences.userId)';
    expect(source, contains('_userId = $read;'));
    expect(source, contains('$read == _userId'));
    expect(source, isNot(contains('getInt(Preferences.userId)')));
  });
}
