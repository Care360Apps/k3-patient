/// Visual-only status categories. Backend appointment codes are not UI labels.
enum AppointmentBadgeTone { pending, cancelled, standard }

AppointmentBadgeTone appointmentBadgeTone(String? apiStatus) {
  switch (apiStatus?.trim().toLowerCase()) {
    case 'pending':
      return AppointmentBadgeTone.pending;
    case 'cancel':
    case 'canceled':
    case 'cancelled':
      return AppointmentBadgeTone.cancelled;
    default:
      return AppointmentBadgeTone.standard;
  }
}
