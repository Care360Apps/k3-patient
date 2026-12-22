import 'dart:io';

import 'package:doctro_patient/localization/language_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Patient identity form and state copy resolves without English fallback', () async {
    final english = LanguageLocalization(const Locale('en'));
    await english.load();
    const keys = <String>[
      'care360_nearby_eyebrow',
      'care360_nearby_title',
      'care360_nearby_description',
      'care360_nearby_action',
      'care360_nearby_semantics',
      'signIn_welcome',
      'signIn_email_validator1',
      'signIn_email_validator2',
      'signIn_password_validator',
      'signIn_notAccount',
      'signUp_title',
      'signUp_userName_hint',
      'signUp_userName_validator1',
      'signUp_userName_validator2',
      'signUp_email_hint',
      'signUp_email_validator1',
      'signUp_email_validator2',
      'signUp_phoneCode_hint',
      'signUp_phoneNo_hint',
      'signUp_phoneNo_validator1',
      'signUp_phoneNo_validator2',
      'signUp_birthDate_hint',
      'signUp_birthDate_validator1',
      'signUp_password_validator1',
      'signUp_password_validator2',
      'signUp_alreadyAccount',
      'signUp_successFully_toast',
      'forgotPassword_email_validator1',
      'forgotPassword_email_validator2',
      'forgotPassword_text',
      'phoneVerification_enterOtp_hint',
      'something_went_wrong_toast',
      'notification_notFound',
      'medicineOrder_orderNotFound',
      'phoneVerification_notReceivedCode',
      'phoneVerification_resendCode',
      'phoneVerification_title',
      'changePassword_confirmPassword_hint',
      'changePassword_confirmPassword_validator1',
      'changePassword_confirmPassword_validator2',
      'changePassword_newPassword_hint',
      'changePassword_newPassword_validator1',
      'changePassword_newPassword_validator2',
      'changePassword_oldPassword_hint',
      'changePassword_oldPassword_validator',
      'profile_dateOfBirth_hint',
      'profile_gender',
      'profile_gender_hint',
      'profile_gender_validator',
      'profile_name_hint',
      'profile_name_validator',
      'profile_phoneCode_hint',
      'profile_phoneNo_hint',
      'profile_phoneNo_validation1',
      'profile_phoneNo_validation2',
      'profile_save_button',
      'setting_about',
      'setting_general',
      'setting_privacyPolicy',
    ];
    for (final code in ['ha', 'ig', 'yo', 'fr']) {
      final locale = LanguageLocalization(Locale(code));
      await locale.load();
      for (final key in keys) {
        expect(english.getTranslateValue(key), isNotEmpty, reason: key);
        expect(locale.getTranslateValue(key), isNotEmpty, reason: '$code:$key');
        expect(locale.getTranslateValue(key),
            isNot(english.getTranslateValue(key)), reason: '$code:$key');
      }
    }
  });

  test('sign-in, registration, reset and code screens use the catalog', () {
    const prefix = 'lib/Screen/Authentication';
    final main = File('lib/main.dart').readAsStringSync();
    expect(main, contains("'SignIn': (context) => SignIn()"));
    expect(main, contains("'SignUp': (context) => SignUp()"));
    expect(main, contains("'ForgotPasswordScreen': (context) => ForgotPasswordScreen()"));

    final signIn = File('$prefix/SignIn.dart').readAsStringSync();
    expect(signIn, contains('AppString.signIn_email_validator1'));
    expect(signIn, contains('AppString.signIn_email_validator2'));
    expect(signIn, contains('AppString.signIn_password_validator'));

    final signup = File('$prefix/signup.dart').readAsStringSync();
    expect(RegExp(r'AppString\.signUp_email_validator1').allMatches(signup),
        hasLength(1));
    expect(RegExp(r'AppString\.signUp_email_validator2').allMatches(signup),
        hasLength(1));
    expect(signup, contains('AppString.signUp_password_validator2'));

    final reset = File('$prefix/forgotpassword.dart').readAsStringSync();
    expect(reset, contains('AppString.forgotPassword_text'));
    expect(reset, contains('AppString.forgotPassword_email_validator2'));

    final otp = File('$prefix/phoneverification.dart').readAsStringSync();
    expect(otp, contains('AppString.phoneVerification_enterOtp_hint'));
    expect(otp, contains('AppString.phoneVerification_resendCode'));
  });
}
