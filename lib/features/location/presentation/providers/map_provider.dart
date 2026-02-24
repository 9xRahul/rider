import 'dart:async';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:rider/core/services/location_service.dart';
import 'package:rider/features/location/domain/usecases/get_route_usecase.dart';
import 'package:rider/features/location/domain/usecases/search_place_usecase.dart';

class MapProvider extends ChangeNotifier {
  final LocationService locationService;
  final GetRouteUseCase getRouteUseCase;
  final SearchPlaceUseCase searchPlaceUseCase;

  MapProvider({
    required this.locationService,
    required this.getRouteUseCase,
    required this.searchPlaceUseCase,
  });

  GoogleMapController? mapController;

  LatLng? currentLocation;
  LatLng? _previousLocation;

  Set<Polyline> polylines = {};
  Set<Marker> markers = {};

  BitmapDescriptor? bikeIcon;

  StreamSubscription? _positionSubscription;

  /// Search state
  List<String> suggestions = [];
  bool isSearching = false;

  //map controller
  void setMapController(GoogleMapController controller) {
    mapController = controller;
    _startLocationStream();
  }

  //loading bike icon route
  Future<void> _loadBikeIcon() async {
    const int targetWidth = 80; //

    final ByteData data = await rootBundle.load("assets/png/bike.png");

    final ui.Codec codec = await ui.instantiateImageCodec(
      data.buffer.asUint8List(),
      targetWidth: targetWidth,
    );

    final ui.FrameInfo frameInfo = await codec.getNextFrame();

    final ByteData? byteData = await frameInfo.image.toByteData(
      format: ui.ImageByteFormat.png,
    );

    bikeIcon = BitmapDescriptor.fromBytes(byteData!.buffer.asUint8List());
  }

  // gps streaming  to the destination
  Future<void> _startLocationStream() async {
    await locationService.checkPermission();
    await _loadBikeIcon();

    _positionSubscription = locationService.getPositionStream().listen((
      position,
    ) {
      final newLocation = LatLng(position.latitude, position.longitude);
      _updateBikePosition(newLocation);
    });
  }

  //update bike icon positon
  void _updateBikePosition(LatLng newLocation) {
    final double rotation = _previousLocation == null
        ? 0
        : _calculateBearing(_previousLocation!, newLocation);

    currentLocation = newLocation;
    _previousLocation = newLocation;

    markers.removeWhere((m) => m.markerId.value == "bike");

    markers.add(
      Marker(
        markerId: const MarkerId("bike"),
        position: newLocation,
        icon: bikeIcon ?? BitmapDescriptor.defaultMarker,
        rotation: rotation,
        anchor: const Offset(0.5, 0.5),
      ),
    );

    if (mapController != null) {
      mapController!.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(target: newLocation, zoom: 17),
        ),
      );
    }

    notifyListeners();
  }

  //create route to the location
  Future<void> createRoute(LatLng destination) async {
    if (currentLocation == null) return;

    final result = await getRouteUseCase(
      originLat: currentLocation!.latitude,
      originLng: currentLocation!.longitude,
      destLat: destination.latitude,
      destLng: destination.longitude,
    );

    polylines.clear();
    markers.removeWhere(
      (m) => m.markerId.value == "start" || m.markerId.value == "destination",
    );

    polylines.add(
      Polyline(
        polylineId: const PolylineId("route"),
        points: result.points,
        width: 6,
        color: Colors.blue,
      ),
    );

    //start marker
    markers.add(
      Marker(
        markerId: const MarkerId("start"),
        position: currentLocation!,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      ),
    );

    //destination marker
    markers.add(
      Marker(
        markerId: const MarkerId("destination"),
        position: destination,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
      ),
    );

    notifyListeners();

    _startLocationStream();
  }

  //get suggestions when searchinh
  Future<void> getSuggestions(String query) async {
    if (query.isEmpty) {
      suggestions = [];
      notifyListeners();
      return;
    }

    isSearching = true;
    notifyListeners();

    final results = await searchPlaceUseCase.getSuggestions(query);

    suggestions = results;
    isSearching = false;

    notifyListeners();
  }

  //create the outes to the destination
  Future<void> searchAndRoute(String query) async {
    print(query);
    final place = await searchPlaceUseCase.call(query);

    final destination = LatLng(place.latitude, place.longitude);

    await createRoute(destination);
  }

  //calcute bearing - used for rotaion of bike when the orientaion changes
  double _calculateBearing(LatLng start, LatLng end) {
    final double lat1 = start.latitude * pi / 180;
    final double lon1 = start.longitude * pi / 180;
    final double lat2 = end.latitude * pi / 180;
    final double lon2 = end.longitude * pi / 180;

    final double dLon = lon2 - lon1;

    final double y = sin(dLon) * cos(lat2);
    final double x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(dLon);

    final double bearing = atan2(y, x);

    return (bearing * 180 / pi + 360) % 360;
  }

  //clear suggestions after clicking on any destination
  void clearSuggestions() {
    suggestions = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    super.dispose();
  }
}
