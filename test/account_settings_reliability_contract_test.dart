import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Settings permissions use guarded confirmed actions', () {
    final code = File('lib/Screen/Screens/Setting.dart').readAsStringSync();
    expect(code, contains('_notificationRequestBusy ? null : _requestNotifications'));
    expect(code, contains('finally {'));
    expect(code, contains('OneSignal.Notifications.requestPermission(true)'));
  });
}
