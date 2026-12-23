import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Declining a legacy notification or ring screen never launches RTC media', () {
    final home = File('lib/Screen/Screens/Home.dart').readAsStringSync();
    final phone = File('lib/VideoCall/PhoneScreen.dart').readAsStringSync();
    final call = File('lib/VideoCall/videocall.dart').readAsStringSync();
    expect(home, contains('if (event.result.actionId == "decline") return;'));
    expect(home, isNot(contains('flag: "Cut"')));
    expect(phone, contains('Navigator.of(context).maybePop();'));
    expect(phone, isNot(contains('flag: "Cut"')));
    expect(call, contains('if (widget.flag == "Cut" || _isDisposed || _isEnding) return;'));
    final init = call.substring(call.indexOf('void initState()'), call.indexOf('Offset offset'));
    expect(init, isNot(contains('else if (widget.flag == "Cut")')));
    expect(init.indexOf('if (widget.flag == "Cut")'), lessThan(init.indexOf('_startAppointmentSession()')));
  });

  test('Legacy push requires a positive parsed ID and active authenticated session before routing', () {
    final home = File('lib/Screen/Screens/Home.dart').readAsStringSync();
    final legacy = home.substring(home.indexOf('if (event.result.actionId == "decline") return;'));
    expect(legacy, contains('doctorId == null || doctorId <= 0'));
    expect(legacy, contains('await SharedPreferenceHelper.getSecureString(Preferences.auth_token)'));
    expect(legacy, contains('Preferences.is_logged_in'));
    expect(legacy, contains('doctorId: doctorId'));
  });
}
