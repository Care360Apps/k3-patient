/// Public map style configuration only. Never use a server-side API key.
class MapLibreConfiguration {
  static const style = String.fromEnvironment(
    'CARE360_MAP_STYLE_URL',
    defaultValue: 'https://tiles.openfreemap.org/styles/liberty',
  );
  static const attribution = String.fromEnvironment(
    'CARE360_MAP_ATTRIBUTION',
    defaultValue: 'OpenFreeMap · © OpenMapTiles · © OpenStreetMap contributors',
  );
  // Keep the existing dependency lock; allow a rebuild with the legacy
  // surface renderer if device acceptance finds a TextureView regression.
  static const androidTextureView = bool.fromEnvironment(
    'CARE360_ANDROID_MAP_TEXTURE_VIEW',
    defaultValue: true,
  );
  static bool get enabled => isValid(style, attribution);

  static bool isValid(String style, String attribution) {
    final uri = Uri.tryParse(style);
    return uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty &&
        attribution.trim().isNotEmpty;
  }
}
