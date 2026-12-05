import 'package:flutter/foundation.dart';

class NearbyMapPin {
  const NearbyMapPin({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.title,
    this.subtitle,
    this.onTap,
  });
  final String id;
  final double latitude;
  final double longitude;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
}

/// Reject non-finite, out-of-range and legacy unspecified (0,0) coordinates.
bool validMapCoordinates(double? latitude, double? longitude) =>
    latitude != null && longitude != null && latitude.isFinite && longitude.isFinite &&
    latitude.abs() <= 90 && longitude.abs() <= 180 && !(latitude == 0 && longitude == 0);
