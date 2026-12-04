import 'package:flutter/material.dart';

import 'care360_navigation_copy.dart';

/// Existing Patient destinations, not additional APIs or clinical privileges.
enum Care360ServiceDestination {
  hospitals,
  doctors,
  providers,
  pharmacies,
  laboratories,
  appointments,
}

/// Presentation-only discovery grid. It never reads a user's health data,
/// geolocation, access token, or employer credentials.
class Care360PatientServiceGrid extends StatelessWidget {
  const Care360PatientServiceGrid({
    super.key,
    required this.onOpen,
  });

  final ValueChanged<Care360ServiceDestination> onOpen;

  static const _navy = Color(0xFF123E4D);
  static const _teal = Color(0xFF087D76);

  static const _services = <_ServiceItem>[
    _ServiceItem(Care360ServiceDestination.hospitals, 'Hospitals',
        'Find facilities', Icons.local_hospital_outlined),
    _ServiceItem(Care360ServiceDestination.doctors, 'Doctors',
        'Find a specialist', Icons.medical_services_outlined),
    _ServiceItem(Care360ServiceDestination.providers, 'Providers',
        'Explore care', Icons.health_and_safety_outlined),
    _ServiceItem(Care360ServiceDestination.pharmacies, 'Pharmacies',
        'Explore medicines', Icons.local_pharmacy_outlined),
    _ServiceItem(Care360ServiceDestination.laboratories, 'Laboratories',
        'Browse tests', Icons.biotech_outlined),
    _ServiceItem(Care360ServiceDestination.appointments, 'Appointments',
        'Review bookings', Icons.event_available_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            care360NavigationText(context, 'care360_services_heading',
                'Explore healthcare'),
            key: const Key('care360-services-heading'),
            style: const TextStyle(
              color: _navy, fontSize: 24, fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            care360NavigationText(context, 'care360_services_intro',
                'Choose a service to continue.'),
            style: const TextStyle(color: Color(0xFF405E66), fontSize: 14),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final width = constraints.maxWidth;
            final columns = scale > 1.5 || width < 300 ? 1 : width >= 700 ? 3 : 2;
            const gap = 12.0;
            final cardWidth = (width - gap * (columns - 1)) / columns;
            return Wrap(
              key: const Key('care360-services-grid'),
              spacing: gap, runSpacing: gap,
              children: _services.map((service) => SizedBox(
                width: cardWidth,
                child: Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    key: Key('care360-service-'+service.destination.name),
                    onTap: () => onOpen(service.destination),
                    child: Ink(
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFDCE8E6)),
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          colors: [Colors.white, Color(0xFFF3F9F8)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [
                              Container(
                                width: 44, height: 44,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFDDF2EC),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(service.icon, color: _teal, size: 24),
                              ),
                              const Spacer(),
                              const Icon(Icons.arrow_forward_rounded, size: 18, color: _teal),
                            ]),
                            const SizedBox(height: 14),
                            Text(care360NavigationText(context, 'care360_service_${service.destination.name}', service.title), style: const TextStyle(
                              color: _navy, fontWeight: FontWeight.w800,
                              fontSize: 16, height: 1.25,
                            )),
                            const SizedBox(height: 5),
                            Text(care360NavigationText(context, 'care360_service_${service.destination.name}_description', service.subtitle), style: const TextStyle(
                              color: Color(0xFF405E66), fontSize: 13, height: 1.35,
                            )),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              )).toList(),
            );
          }),
        ],
      ),
    );
  }
}

class _ServiceItem {
  const _ServiceItem(this.destination, this.title, this.subtitle, this.icon);

  final Care360ServiceDestination destination;
  final String title;
  final String subtitle;
  final IconData icon;
}
