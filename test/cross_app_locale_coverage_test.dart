import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Shared Care360 labels do not fall back to English', () {
    const folder = 'lib/localization/languages';
    Map<String, dynamic> load(String locale) =>
        jsonDecode(File('$folder/$locale.json').readAsStringSync())
            as Map<String, dynamic>;
    final english = load('en');
    const sharedKeys = [
      'call_history',
      'chats_doctor_fallback',
      'courses_detail_title',
      'no_message_hereYet',
    ];
    const extraKeys = <String, List<String>>{
      'ha': [
        'chats',
        'doctorDetail_review',
        'pharamacy_monday_saturday',
        'pharamacy_sunday',
      ],
      'fr': [
        'chats',
        'doctorDetail_review',
        'pharamacy_monday_saturday',
        'pharamacy_sunday',
      ],
    };
    for (final locale in ['ha', 'ig', 'yo', 'fr']) {
      final translated = load(locale);
      for (final key in [...sharedKeys, ...?extraKeys[locale]]) {
        expect(english[key], isA<String>(), reason: key);
        expect(translated[key], isA<String>(), reason: '$locale:$key');
        expect((translated[key] as String).trim(), isNotEmpty,
            reason: '$locale:$key');
        expect(translated[key], isNot(equals(english[key])),
            reason: '$locale:$key');
      }
    }
  });
}
