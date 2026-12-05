import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Map renderer and recovery controls are wired', () {
    final source = File('lib/nearby/maplibre_nearby_map.dart').readAsStringSync();
    expect(source, contains('MapLibreMap.useHybridComposition = MapLibreConfiguration.androidTextureView'));
    expect(source, contains("tooltip: 'Reload map'"));
    expect(source, contains("View locations as a list"));
    expect(source, contains('if (generation == _generation)'));
    expect(source, contains('controller.animateCamera(update).timeout'));
    expect(source, contains('!_ready || _failed || _busy'));
    expect(source, contains('StackFit.expand'));
    expect(source, contains('_finishStyleLoad(generation)'));
    expect(source, contains('!_styleLoaded || _controller == null'));
    expect(source, contains("tooltip: 'View locations as a list'"));
    final config = File('lib/nearby/maplibre_configuration.dart').readAsStringSync();
    expect(config, contains('CARE360_ANDROID_MAP_TEXTURE_VIEW'));
  });
}
