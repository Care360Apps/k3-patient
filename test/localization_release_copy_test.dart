import 'dart:io';

import 'package:doctro_patient/const/prefConstatnt.dart';
import 'package:doctro_patient/const/preference.dart';
import 'package:doctro_patient/localization/localization_constant.dart' as saved_language;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:doctro_patient/localization/language_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('language picker title is localized for every bundled non-English locale', () async {
    const expected = <String, String>{
      'ha': 'Zaɓi harshe',
      'ig': 'Họrọ asụsụ',
      'yo': 'Yan èdè',
      'fr': 'Choisir la langue',
      'ar': 'اختر اللغة',
      'es': 'Elegir idioma',
    };
    for (final entry in expected.entries) {
      final localization = LanguageLocalization(Locale(entry.key));
      await localization.load();
      expect(localization.getTranslateValue('language_picker_title'), entry.value);
      expect(localization.getTranslateValue('language_picker_semantics'), isNotEmpty);
      expect(localization.getTranslateValue('language_picker_error'), isNotEmpty);
    }
  });

  test('Patient remembers the selected locale after preferences reload', () async {
    SharedPreferences.setMockInitialValues({});
    await SharedPreferenceHelper.init(offlineSandbox: true);
    for (final code in ['en', 'ha', 'ig', 'yo', 'fr', 'es', 'ar']) {
      final selected = await saved_language.setLocale(code);
      expect(selected.languageCode, code);
      await SharedPreferenceHelper.init(offlineSandbox: true);
      expect((await saved_language.getLocale()).languageCode, code);
    }
    await SharedPreferenceHelper.setString(
      Preferences.current_language_code,
      'unknown',
    );
    expect((await saved_language.getLocale()).languageCode, 'en');
  });

  test('Patient navigation keys resolve without English on registered locales', () async {
    final english = LanguageLocalization(const Locale('en'));
    await english.load();
    const keys = <String>[
      'home_orderHistory',
      'medicineOrder_title',
      'home_upcomingAppointment',
      'appointment_appointmentNotAvailable',
      'appointment_cancelAppointment',
      'provider_search_hint',
      'profile_phoneCode_search',
      'signUp_phoneCode_label',
      'addLocation_searchLocation',
      'home_searchDoctor',
    ];
    for (final code in ['ha', 'ig', 'yo', 'fr', 'es', 'ar']) {
      final locale = LanguageLocalization(Locale(code));
      await locale.load();
      for (final key in keys) {
        final translated = locale.getTranslateValue(key);
        expect(translated, isNotEmpty, reason: '$code:$key');
        expect(translated, isNot(english.getTranslateValue(key)), reason: '$code:$key');
      }
    }
  });

  test('Patient keeps readable English as fallback while copy is missing', () async {
    final english = LanguageLocalization(const Locale('en'));
    final hausa = LanguageLocalization(const Locale('ha'));
    await english.load();
    await hausa.load();
    const translatedKey = 'bookAppointment_appointmentFor_title';
    expect(hausa.getTranslateValue(translatedKey), isNot(english.getTranslateValue(translatedKey)));
    // Legal copy awaits native/legal review; an intentionally missing key
    // must still resolve to the exact existing English source.
    const key = 'signUp_text';
    expect(english.getTranslateValue(key), isNotEmpty);
    expect(hausa.getTranslateValue(key), english.getTranslateValue(key));
    expect(hausa.getTranslateValue('not_a_real_care360_key'), isNull);
  });

  test('Patient routes changes from three entry points through locale persistence', () {
    final app = File('lib/main.dart').readAsStringSync();
    final settings =
        File('lib/Screen/Setting/ChangeLanguage.dart').readAsStringSync();
    expect(app, contains('getLocale().then'));
    expect(app, contains('Care360GlobalLanguageSwitch('));
    expect(app, contains('Care360FirstLanguageScreen('));
    expect('care360_locale.setLocale(code)'.allMatches(app), hasLength(2));
    expect(settings, contains('await setLocale(selected)'));
    expect(settings, contains('MyApp.setLocale(rootContext, local)'));
  });

  testWidgets('Arabic assets load in a right-to-left MaterialApp', (tester) async {
    const arabic = Locale('ar');
    // Load real asset data outside the widget test's fake clock.
    final localization = await tester.runAsync(
      () => LanguageLocalization.delegate.load(arabic),
    );
    expect(localization, isNotNull);
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('ar'),
      supportedLocales: const [Locale('en'), Locale('ar')],
      localizationsDelegates: [
        _LoadedArabicDelegate(localization!),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Builder(builder: (context) {
        return Text(LanguageLocalization.of(context)
                ?.getTranslateValue('language_picker_title') ??
            '');
      }),
    ));
    await tester.pumpAndSettle();

    final title = find.text('اختر اللغة');
    expect(title, findsOneWidget);
    expect(Directionality.of(tester.element(title)), TextDirection.rtl);
  });
}

class _LoadedArabicDelegate extends LocalizationsDelegate<LanguageLocalization> {
  const _LoadedArabicDelegate(this.localization);

  final LanguageLocalization localization;

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'ar';

  @override
  Future<LanguageLocalization> load(Locale locale) =>
      SynchronousFuture<LanguageLocalization>(localization);

  @override
  bool shouldReload(_LoadedArabicDelegate old) =>
      !identical(old.localization, localization);
}
