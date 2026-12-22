import 'package:doctro_patient/model/appointment_badge_tone.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('rendering tone uses stable case-insensitive API appointment codes', () {
    expect(appointmentBadgeTone(' PENDING '), AppointmentBadgeTone.pending);
    for (final cancelled in ['cancel', 'CANCELED', 'cancelled']) {
      expect(appointmentBadgeTone(cancelled), AppointmentBadgeTone.cancelled);
    }
  });

  test('default cases preserve the existing visual tone', () {
    for (final raw in [null, '', 'approve', 'complete', 'unrecognized']) {
      expect(appointmentBadgeTone(raw), AppointmentBadgeTone.standard);
    }
  });
}
