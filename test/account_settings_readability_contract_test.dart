import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Account and profile interfaces preserve safe navigation and readable names', () {
    final settings = File('lib/Screen/Screens/Setting.dart').readAsStringSync();
    final profile = File('lib/Screen/Screens/profile.dart').readAsStringSync();
    expect(settings, contains('Account & preferences'));
    expect(profile, contains('AutofillHints.name'));
    expect(profile, contains('FocusScope.of(context).unfocus()'));
    expect(profile, contains('!_profileLoaded'));
    expect(profile, contains('Profile update was not confirmed.'));
    expect(profile, contains('DateTime.tryParse')); 
  });
}
