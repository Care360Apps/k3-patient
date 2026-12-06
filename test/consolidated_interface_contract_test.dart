import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Shared interface keeps sign-in inputs stable during submission', () {
    final sign = File('lib/Screen/Authentication/SignIn.dart').readAsStringSync();
    final main = File('lib/main.dart').readAsStringSync();
    final language = File('lib/brand/care360_global_language.dart').readAsStringSync();
    expect(sign, contains('readOnly: _loginInProgress'));
    expect(sign, contains('TextInputType.emailAddress'));
    expect(sign, contains('TextInputType.visiblePassword'));
    expect(sign, contains('AutofillHints.password'));
    expect(sign, contains('CircularProgressIndicator'));
    expect(main, contains('MediaQuery.viewInsetsOf(context).bottom == 0'));
    expect(language, contains('SingleChildScrollView'));
    expect(language, contains('child: Semantics('));
    expect(language, contains("getTranslateValue('language_picker_semantics')"));
    expect(language, contains("?? 'Change language'"));
    expect(language, isNot(contains("tooltip: 'Change language'")));
    expect(sign, isNot(contains('Preferences.hideDialog(context)'))); 
  });
}
