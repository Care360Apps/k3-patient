import 'dart:io';

import 'package:doctro_patient/const/preference.dart';
import 'package:doctro_patient/const/prefConstatnt.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'Legacy gateway secrets are purged without deleting public IDs',
    () async {
      const retired = [
        Preferences.stripe_secret_key,
        Preferences.paypal_sandbox_key,
        Preferences.paypal_production_key,
        Preferences.paypal_Secret_key,
      ];
      SharedPreferences.setMockInitialValues({
        for (final key in retired) key: 'synthetic-retired-value',
        Preferences.paypal_Client_Id: 'synthetic-public-client-id',
        Preferences.stripe_public_key: 'synthetic-public-stripe-id',
      });

      await SharedPreferenceHelper.init(offlineSandbox: true);
      final prefs = await SharedPreferences.getInstance();
      for (final key in retired) {
        expect(prefs.containsKey(key), isFalse, reason: key);
        await expectLater(
          SharedPreferenceHelper.setString(key, 'synthetic-value'),
          throwsStateError,
          reason: key,
        );
      }
      expect(
        prefs.getString(Preferences.paypal_Client_Id),
        'synthetic-public-client-id',
      );
      expect(
        prefs.getString(Preferences.stripe_public_key),
        'synthetic-public-stripe-id',
      );
    },
  );

  test(
    'Patient settings persist public IDs only, not legacy gateway secrets',
    () {
      final home = File('lib/Screen/Screens/Home.dart').readAsStringSync();
      expect(home, contains('Preferences.paypal_Client_Id'));
      expect(home, contains('Preferences.stripe_public_key'));
      expect(home, isNot(contains('Preferences.paypal_sandbox_key')));
      expect(home, isNot(contains('Preferences.paypal_production_key')));
    },
  );
}
