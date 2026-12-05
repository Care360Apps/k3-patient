import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:maplibre_gl/maplibre_gl.dart' as ml;
import 'maplibre_marker_adapter.dart';
import 'maplibre_configuration.dart';

class MapLibreNearbyMap extends StatefulWidget {
  const MapLibreNearbyMap({
    super.key,
    required this.latitude,
    required this.longitude,
    required this.pins,
    this.zoom = 12,
    this.showRecenter = true,
    this.showAttribution = true,
    this.showDeviceLocation = false,
    this.onMapTap,
  });
  final double zoom;
  final bool showRecenter;
  final bool showAttribution;
  final bool showDeviceLocation;
  final ValueChanged<ml.LatLng>? onMapTap;
  final double latitude, longitude;
  final List<NearbyMapPin> pins;

  @override
  State<MapLibreNearbyMap> createState() => _MapLibreNearbyMapState();
}

class _MapLibreNearbyMapState extends State<MapLibreNearbyMap> {
  ml.MapLibreMapController? _controller;
  bool _ready = false;
  bool _styleLoaded = false;
  bool _busy = false;
  bool _dirty = false;
  bool _failed = false;
  Timer? _loadTimeout;
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    // The pinned 0.27.x plugin flag selects TextureView on Android.
    // Keep one renderer choice for all map instances; no global retry toggle.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      ml.MapLibreMap.useHybridComposition = MapLibreConfiguration.androidTextureView;
    }
    if (MapLibreConfiguration.enabled) _startTimeout();
  }

  void _startTimeout() {
    _loadTimeout?.cancel();
    _loadTimeout = Timer(const Duration(seconds: 25), () {
      if (mounted && !_ready) setState(() => _failed = true);
    });
  }

  void _retry() {
    _controller?.onCircleTapped.remove(_tap);
    _controller = null;
    _dirty = false;
    _busy = false;
    _callbacks.clear();
    setState(() {
      _generation++;
      _ready = false;
      _styleLoaded = false;
      _failed = false;
    });
    _startTimeout();
  }

  Future<void> _recenter({bool updateZoom = false}) async {
    final generation = _generation;
    final controller = _controller;
    if (!_ready || _failed || controller == null) return;
    try {
      final center = ml.LatLng(widget.latitude, widget.longitude);
      final update = updateZoom
          ? ml.CameraUpdate.newLatLngZoom(center, widget.zoom)
          : ml.CameraUpdate.newLatLng(center);
      await controller.animateCamera(update).timeout(const Duration(seconds: 10));
    } catch (_) {
      if (mounted && generation == _generation) setState(() => _failed = true);
    }
  }

  final _callbacks = <String, NearbyMapPin>{};

  @override
  void didUpdateWidget(covariant MapLibreNearbyMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    final zoomChanged = oldWidget.zoom != widget.zoom;
    if (_ready &&
        (zoomChanged ||
            oldWidget.latitude != widget.latitude ||
            oldWidget.longitude != widget.longitude)) {
      _recenter(updateZoom: zoomChanged);
    }
    _sync();
  }

  Future<void> _sync() async {
    _dirty = true;
    if (!_ready || _failed || _busy || !mounted || _controller == null) return;
    _busy = true;
    final generation = _generation;
    try {
      while (_dirty && mounted && generation == _generation && !_failed) {
        _dirty = false;
        final controller = _controller!;
        final pins = List<NearbyMapPin>.of(widget.pins);
        _callbacks.clear();
        await controller.clearCircles().timeout(const Duration(seconds: 10));
        for (final pin in pins) {
          if (!mounted || _dirty || _failed || generation != _generation) break;
          if (!validMapCoordinates(pin.latitude, pin.longitude)) continue;
          final circle = await controller.addCircle(
            ml.CircleOptions(
              geometry: ml.LatLng(pin.latitude, pin.longitude),
              circleRadius: 9,
              circleColor: _pinColor(pin.id),
              circleStrokeColor: '#FFFFFF',
              circleStrokeWidth: 2,
            ),
          ).timeout(const Duration(seconds: 10));
          if (mounted && !_dirty && !_failed && generation == _generation) {
            _callbacks[circle.id] = pin;
          }
        }
      }
    } catch (_) {
      if (mounted && generation == _generation) {
        setState(() => _failed = true);
      }
    } finally {
      if (generation == _generation) {
        _busy = false;
        if (mounted && _ready && !_failed && _dirty) {
          unawaited(_sync());
        }
      }
    }
  }

  String _pinColor(String id) {
    if (id == 'user') return '#7952AE';
    if (id.startsWith('on-duty-')) return '#087F8C';
    if (id.startsWith('provider_')) return '#FF8C00';
    if (id.startsWith('hospital_')) return '#E91E63';
    if (id.startsWith('lab_')) return '#16834A';
    return '#1769AA';
  }

  void _tap(ml.Circle circle) {
    if (_busy || _dirty || !mounted || !_ready || _failed) return;
    final pin = _callbacks[circle.id];
    if (pin == null || !widget.pins.any((p) => p.id == pin.id)) return;
    if (widget.onMapTap != null) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (sheet) => SafeArea(
        child: ListTile(
          title: Text(pin.title),
          subtitle: pin.subtitle == null ? null : Text(pin.subtitle!),
          trailing: pin.onTap == null ? null : const Icon(Icons.chevron_right),
          onTap: pin.onTap == null
              ? null
              : () {
                  Navigator.pop(sheet);
                  if (!mounted) return;
                  for (final current in widget.pins) {
                    if (current.id == pin.id) {
                      current.onTap?.call();
                      break;
                    }
                  }
                },
        ),
      ),
    );
  }

  void _finishStyleLoad(int generation) {
    if (!mounted || generation != _generation || _failed || _ready ||
        !_styleLoaded || _controller == null) return;
    _loadTimeout?.cancel();
    setState(() => _ready = true);
    _sync();
  }

  void _openLocations() {
    if (!mounted) return;
    final pins = widget.pins.where((pin) => pin.id != 'user').toList();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(sheet).height * .6,
          child: Column(children: [
            const ListTile(title: Text('Locations'), subtitle: Text('Browse without relying on the map renderer.')),
            Expanded(child: pins.isEmpty
                ? const Center(child: Text('No locations for this selection.'))
                : ListView.builder(
                    itemCount: pins.length,
                    itemBuilder: (_, index) {
                      final pin = pins[index];
                      return ListTile(
                        title: Text(pin.title),
                        subtitle: pin.subtitle == null ? null : Text(pin.subtitle!),
                        trailing: pin.onTap == null ? null : const Icon(Icons.chevron_right),
                        onTap: pin.onTap == null ? null : () {
                          Navigator.pop(sheet);
                          if (!mounted) return;
                          for (final current in widget.pins) {
                            if (current.id == pin.id) {
                              current.onTap?.call();
                              break;
                            }
                          }
                        },
                      );
                    })),
          ]),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _loadTimeout?.cancel();
    _ready = false;
    _controller?.onCircleTapped.remove(_tap);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!MapLibreConfiguration.enabled || _failed) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.map_outlined, size: 32),
              const Text('Map unavailable.', textAlign: TextAlign.center),
              if (widget.onMapTap != null)
                const Text('Use current location or address search if available.',
                    textAlign: TextAlign.center),
              if (MapLibreConfiguration.enabled)
                TextButton(onPressed: _retry, child: const Text('Retry map')),
              if (widget.onMapTap == null && widget.pins.isNotEmpty)
                TextButton(
                  onPressed: _openLocations,
                  child: const Text('View locations as a list'),
                ),
            ],
          ),
        ),
      );
    }
    final generation = _generation;
    return Stack(
      fit: StackFit.expand,
      children: [
        ml.MapLibreMap(
          key: ValueKey(generation),
          styleString: MapLibreConfiguration.style,
          myLocationEnabled: widget.showDeviceLocation,
          onMapClick: (_, point) {
            if (mounted && generation == _generation && _ready && !_failed) {
              widget.onMapTap?.call(point);
            }
          },
          initialCameraPosition: ml.CameraPosition(
            target: ml.LatLng(widget.latitude, widget.longitude),
            zoom: widget.zoom,
          ),
          onMapCreated: (controller) {
            if (!mounted || generation != _generation || _failed) return;
            _controller = controller;
            controller.onCircleTapped.add(_tap);
            _finishStyleLoad(generation);
          },
          onStyleLoadedCallback: () {
            if (!mounted || generation != _generation || _failed) return;
            _styleLoaded = true;
            _finishStyleLoad(generation);
          },
        ),
        if (!_ready)
          const Positioned.fill(
            child: ColoredBox(
              color: Colors.white,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Loading map…'),
                  ],
                ),
              ),
            ),
          ),
        // A style-loaded callback does not prove that pixels are visible.
        // Keep recovery accessible even if the native surface appears blank.
        if (_ready)
          Positioned(
            top: 12,
            left: 12,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: IconButton(
                tooltip: 'Reload map',
                onPressed: _retry,
                icon: const Icon(Icons.refresh),
              ),
            ),
          ),
        if (_ready && widget.showRecenter)
          Positioned(
            top: 12,
            right: 12,
            child: FloatingActionButton.small(
              heroTag: null,
              tooltip: 'Centre on selected location',
              onPressed: _recenter,
              child: const Icon(Icons.my_location),
            ),
          ),
        if (_ready && widget.onMapTap == null && widget.pins.isNotEmpty)
          Positioned(
            bottom: widget.showAttribution ? 44 : 12,
            left: 12,
            child: Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              child: IconButton(tooltip: 'View locations as a list', onPressed: _openLocations, icon: const Icon(Icons.list_alt_rounded)),
            ),
          ),
        if (_ready && widget.showAttribution)
          Positioned(
            bottom: 4,
            left: 4,
            right: 4,
            child: Text(
              MapLibreConfiguration.attribution,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                backgroundColor: Colors.white,
              ),
            ),
          ),
      ],
    );
  }
}
