import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapSample extends StatefulWidget {
  const MapSample({super.key});

  @override
  State<MapSample> createState() => MapSampleState();
}

class MapSampleState extends State<MapSample> {
  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  String _mapStyle = '';

  static const String googleApiKey = 'AIzaSyAhtliJkLk-XE-YBLSi4_smZTJxLbh2nwg';

  static const CameraPosition _initialPosition = CameraPosition(
    target: LatLng(-23.550520, -46.633308),
    zoom: 13.8,
  );

  LatLng? _currentPosition;
  BitmapDescriptor? _driverIcon;
  StreamSubscription<Position>? _positionStream;

  final List<Map<String, dynamic>> _deliveries = [
    {
      'id': '1',
      'title': 'Mercado Municipal',
      'position': const LatLng(-23.541296, -46.629181),
      'color': BitmapDescriptor.hueAzure,
    },
    {
      'id': '2',
      'title': 'Catedral da Sé',
      'position': const LatLng(-23.550309, -46.633983),
      'color': BitmapDescriptor.hueOrange,
    },
    {
      'id': '3',
      'title': 'Theatro Municipal',
      'position': const LatLng(-23.544998, -46.638823),
      'color': BitmapDescriptor.hueOrange,
    },
    {
      'id': '4',
      'title': 'Edifício Copan',
      'position': const LatLng(-23.548943, -46.644316),
      'color': BitmapDescriptor.hueOrange,
    },
    {
      'id': '5',
      'title': 'MASP',
      'position': const LatLng(-23.561414, -46.655881),
      'color': BitmapDescriptor.hueGreen,
    },
  ];

  final Set<Polyline> _polylines = {};

  final Set<Polyline> _blockedRoads = {
    Polyline(
      polylineId: const PolylineId('blocked_1'),
      points: const [
        LatLng(-23.561414, -46.655881),
        LatLng(-23.558200, -46.661000),
        LatLng(-23.555000, -46.667000),
      ],
      color: Colors.red,
      width: 6,
      patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      zIndex: 2,
    ),
    Polyline(
      polylineId: const PolylineId('blocked_2'),
      points: const [
        LatLng(-23.548943, -46.644316),
        LatLng(-23.546000, -46.648000),
        LatLng(-23.544000, -46.652000),
      ],
      color: Colors.red,
      width: 6,
      patterns: [PatternItem.dash(20), PatternItem.gap(10)],
      zIndex: 2,
    ),
  };

  @override
  void initState() {
    super.initState();
    _loadMapStyle();
    _loadDriverIcon();
    _startLocationStream();
  }

  @override
  void dispose() {
    _positionStream?.cancel();
    super.dispose();
  }

  Future<void> _loadMapStyle() async {
    _mapStyle = await rootBundle.loadString('assets/map_style.json');
  }

  /// Carrega o ícone do caminhão com opacity aplicada em memória
  Future<void> _loadDriverIcon() async {
    final ByteData data = await rootBundle.load('assets/car.png');

    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: 96,
      targetHeight: 96,
    );
    final ui.FrameInfo fi = await codec.getNextFrame();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    // Opacity de 60% — visível mas não bloqueia a rota
    canvas.drawImage(
      fi.image,
      Offset.zero,
      Paint()..color = Colors.white.withOpacity(0.6),
    );

    final picture = recorder.endRecording();
    final img = await picture.toImage(96, 96);
    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);

    if (!mounted) return;
    setState(() {
      _driverIcon = BitmapDescriptor.bytes(byteData!.buffer.asUint8List());
    });
  }

  Future<void> _startLocationStream() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.deniedForever) return;

    // Posição inicial — bloqueia até ter o fix
    final initialPosition = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (!mounted) return;
    setState(() {
      _currentPosition = LatLng(
        initialPosition.latitude,
        initialPosition.longitude,
      );
    });

    // Gera rota antes de tentar mover câmera
    await _generateRoute();

    // Só anima câmera depois que onMapCreated tiver completado
    if (_controller.isCompleted) {
      final controller = await _controller.future;
      controller.animateCamera(
        CameraUpdate.newLatLngZoom(_currentPosition!, 15),
      );
    }

    // Stream contínuo de posição
    const locationSettings = LocationSettings(
      accuracy: LocationAccuracy.high,
      distanceFilter: 10,
    );

    _positionStream =
        Geolocator.getPositionStream(locationSettings: locationSettings).listen(
          (Position position) async {
            if (!mounted) return;
            final newPos = LatLng(position.latitude, position.longitude);
            setState(() => _currentPosition = newPos);

            final ctrl = await _controller.future;
            ctrl.animateCamera(CameraUpdate.newLatLng(newPos));
          },
        );
  }

  Future<void> _generateRoute() async {
    if (_currentPosition == null) return;

    final polylinePoints = PolylinePoints(apiKey: googleApiKey);
    final List<LatLng> routeCoordinates = [];

    final List<LatLng> waypoints = [
      _currentPosition!,
      ..._deliveries.map((d) => d['position'] as LatLng),
    ];

    for (int i = 0; i < waypoints.length - 1; i++) {
      final origin = waypoints[i];
      final destination = waypoints[i + 1];

      final response = await polylinePoints.getRouteBetweenCoordinatesV2(
        request: RoutesApiRequest(
          origin: PointLatLng(origin.latitude, origin.longitude),
          destination: PointLatLng(destination.latitude, destination.longitude),
          travelMode: TravelMode.driving,
          routingPreference: RoutingPreference.trafficAware,
        ),
      );

      if (response.routes.isNotEmpty) {
        final route = response.routes.first;
        if (route.polylinePoints != null) {
          routeCoordinates.addAll(
            route.polylinePoints!
                .map((e) => LatLng(e.latitude, e.longitude))
                .toList(),
          );
        }
      }
    }

    if (!mounted) return;
    setState(() {
      _polylines.clear();

      // Borda branca — halo de contraste
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route_outline'),
          points: routeCoordinates,
          color: Colors.white.withOpacity(0.35),
          width: 12,
          zIndex: 0,
        ),
      );

      // Linha azul principal
      _polylines.add(
        Polyline(
          polylineId: const PolylineId('route'),
          points: routeCoordinates,
          color: Colors.blue,
          width: 6,
          zIndex: 1,
        ),
      );
    });
  }

  Set<Marker> _buildMarkers() {
    final markers = _deliveries.asMap().entries.map((entry) {
      final index = entry.key;
      final delivery = entry.value;
      return Marker(
        markerId: MarkerId(delivery['id']),
        position: delivery['position'],
        icon: BitmapDescriptor.defaultMarkerWithHue(delivery['color']),
        infoWindow: InfoWindow(title: '${index + 1}. ${delivery['title']}'),
        zIndex: 3, // acima das polylines
      );
    }).toSet();

    if (_currentPosition != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('driver'),
          position: _currentPosition!,
          icon: _driverIcon ?? BitmapDescriptor.defaultMarker,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          rotation: 0,
          zIndex: 4, // mais alto de todos
        ),
      );
    }

    return markers;
  }

  @override
  Widget build(BuildContext context) {
    return GoogleMap(
      initialCameraPosition: _initialPosition,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      compassEnabled: false,
      mapToolbarEnabled: false,
      buildingsEnabled: true,
      trafficEnabled: false,
      padding: const EdgeInsets.only(top: 120, bottom: 260),
      markers: _buildMarkers(),
      polylines: {..._polylines, ..._blockedRoads},
      onMapCreated: (GoogleMapController controller) async {
        await controller.setMapStyle(_mapStyle);
        _controller.complete(controller);

        // Se a posição já chegou antes do mapa estar pronto, anima agora
        if (_currentPosition != null) {
          controller.animateCamera(
            CameraUpdate.newLatLngZoom(_currentPosition!, 15),
          );
        }
      },
    );
  }
}
