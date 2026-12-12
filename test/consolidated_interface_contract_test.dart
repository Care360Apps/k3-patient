import 'dart:io';
import 'package:doctro_patient/brand/care360_global_language.dart';
import 'package:doctro_patient/localization/language_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
    expect(sign, isNot(contains('Preferences.hideDialog(context)')));
  });

  testWidgets('global language picker exposes localized accessibility label',
      (tester) async {
    const french = Locale('fr');
    final localization = await tester.runAsync(
      () => LanguageLocalization.delegate.load(french),
    );
    final semantics = tester.ensureSemantics();
    try {
      await tester.pumpWidget(MaterialApp(
        locale: french,
        supportedLocales: const [Locale('en'), french],
        localizationsDelegates: [
          _LoadedLanguageDelegate(localization!),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: Scaffold(
          body: Care360GlobalLanguageSwitch(onSelect: (_) async {}),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Changer de langue'), findsOneWidget);
      expect(find.bySemanticsLabel('Change language'), findsNothing);
    } finally {
      semantics.dispose();
    }
  });
}

class _LoadedLanguageDelegate
    extends LocalizationsDelegate<LanguageLocalization> {
  const _LoadedLanguageDelegate(this.localization);

  final LanguageLocalization localization;

  @override
  bool isSupported(Locale locale) => locale == localization.locale;

  @override
  Future<LanguageLocalization> load(Locale locale) =>
      SynchronousFuture<LanguageLocalization>(localization);

  @override
  bool shouldReload(_LoadedLanguageDelegate old) =>
      !identical(old.localization, localization);
}
