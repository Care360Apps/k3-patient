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
