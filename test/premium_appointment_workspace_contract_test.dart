import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('Appointment controls retain existing refresh and cancellation handlers', () {
    final history = File('lib/Screen/AppointmentRelatedScreen/Appointment.dart').readAsStringSync();
    expect(history, contains("tooltip: 'Refresh appointments'"));
    expect(history, contains('isScrollable: width < 360'));
    expect(history, contains('WrapCrossAlignment.center'));
    expect(history, contains('cancelAppointmentRequest(body)'));
    final booking = File('lib/Screen/AppointmentRelatedScreen/Bookappointment.dart').readAsStringSync();
    expect(booking, contains('FocusScope.of(context).unfocus()'));
    expect(booking, contains('MaterialLocalizations.of(context).backButtonTooltip'));
    expect(booking, contains('onStepContinue: continued'));
    expect(booking, contains('final request = ++_slotRequest'));
    expect(booking, contains('request != _slotRequest'));
    expect(booking, contains('timeIndex = null;'));
    expect(booking, contains('selectTime = null;'));
    expect(booking, contains('if (!_hasCurrentSlot || !_hasValidVisit)'));
    expect(booking, contains('if (!mounted || _bookingSubmitting)'));
    expect(booking, contains('Retry availability'));
  });
}
