import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:typed_data';
import 'package:mapbox_maps_flutter/mapbox_maps_flutter.dart' as mapbox;
import 'package:geolocator/geolocator.dart' as geo;
import '../services/location_service.dart';

class MapScreen extends StatefulWidget {
  final Function(double, double)? onLocationSelected;
  final double? initialLat;
  final double? initialLng;

  const MapScreen({
    super.key,
    this.onLocationSelected,
    this.initialLat,
    this.initialLng,
  });

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  mapbox.MapboxMap? mapboxMap;
  mapbox.PointAnnotationManager? pointAnnotationManager;
  mapbox.PointAnnotation? currentAnnotation;
  geo.Position? currentPosition;
  double? selectedLat;
  double? selectedLng;

  @override
  void initState() {
    super.initState();
    selectedLat = widget.initialLat;
    selectedLng = widget.initialLng;
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        currentPosition = position;
        if (selectedLat == null || selectedLng == null) {
          selectedLat = position.latitude;
          selectedLng = position.longitude;
        }
      });
    }
  }

  void _onMapCreated(mapbox.MapboxMap mapboxMap) async {
    this.mapboxMap = mapboxMap;

    pointAnnotationManager =
        await mapboxMap.annotations.createPointAnnotationManager();

    // Add initial point if coordinates provided
    if (selectedLat != null && selectedLng != null) {
      _addMarker(selectedLat!, selectedLng!);
    }

    // Set camera position
    final cameraPosition = mapbox.CameraOptions(
      center: mapbox.Point(
        coordinates: mapbox.Position(
          selectedLng ?? currentPosition?.longitude ?? -69.9,
          selectedLat ?? currentPosition?.latitude ?? 18.5,
        ),
      ),
      zoom: 15.0,
    );
    mapboxMap.setCamera(cameraPosition);
  }

  void _onMapTap(mapbox.MapContentGestureContext context) async {
    if (mapboxMap == null || pointAnnotationManager == null) return;

    // Get the map coordinate from the gesture context
    final position = context.point.coordinates;

    setState(() {
      selectedLat = position.lat.toDouble();
      selectedLng = position.lng.toDouble();
    });

    _addMarker(position.lat.toDouble(), position.lng.toDouble());
  }

  Future<void> _addMarker(double lat, double lng) async {
    if (pointAnnotationManager == null) return;

    // Remove previous annotation
    if (currentAnnotation != null) {
      pointAnnotationManager!.delete(currentAnnotation!);
    }

    // Load the image from assets
    final ByteData bytes = await rootBundle.load('assets/map-pin.png');
    final Uint8List imageData = bytes.buffer.asUint8List();

    // Create new annotation
    final point = mapbox.Point(coordinates: mapbox.Position(lng, lat));
    final options = mapbox.PointAnnotationOptions(
      geometry: point,
      image: imageData,
      iconSize: 1.6,
    );

    pointAnnotationManager!.create(options).then((annotation) {
      setState(() {
        currentAnnotation = annotation;
      });
    });
  }

  void _useCurrentLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (position != null) {
      setState(() {
        selectedLat = position.latitude;
        selectedLng = position.longitude;
      });

      final cameraPosition = mapbox.CameraOptions(
        center: mapbox.Point(
          coordinates: mapbox.Position(position.longitude, position.latitude),
        ),
        zoom: 15.0,
      );
      mapboxMap?.setCamera(cameraPosition);
      _addMarker(position.latitude, position.longitude);
    }
  }

  void _confirmLocation() {
    if (selectedLat != null && selectedLng != null) {
      if (widget.onLocationSelected != null) {
        widget.onLocationSelected!(selectedLat!, selectedLng!);
      }
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Seleccionar Ubicación'),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _useCurrentLocation,
            tooltip: 'Usar ubicación actual',
          ),
        ],
      ),
      body: Stack(
        children: [
          mapbox.MapWidget(
            cameraOptions: mapbox.CameraOptions(
              center: mapbox.Point(
                coordinates: mapbox.Position(
                  selectedLng ?? currentPosition?.longitude ?? -69.9,
                  selectedLat ?? currentPosition?.latitude ?? 18.5,
                ),
              ),
              zoom: 15.0,
            ),
            onMapCreated: _onMapCreated,
            onTapListener: _onMapTap,
          ),
          if (selectedLat != null && selectedLng != null)
            Positioned(
              bottom: 20,
              left: 20,
              right: 20,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Ubicación Seleccionada',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Lat: ${selectedLat!.toStringAsFixed(6)}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      Text(
                        'Lng: ${selectedLng!.toStringAsFixed(6)}',
                        style: const TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _confirmLocation,
                          child: const Text('Confirmar Ubicación'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
