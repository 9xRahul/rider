import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rider/core/contants/app_constants.dart';
import 'package:rider/features/location/data/models/route_model.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';

class MapRemoteDataSource {
  Future<RouteModel> fetchRoute(
    double originLat,
    double originLng,
    double destLat,
    double destLng,
  ) async {
    final String url =
        "https://maps.googleapis.com/maps/api/directions/json"
        "?origin=$originLat,$originLng"
        "&destination=$destLat,$destLng"
        "&mode=driving"
        "&key=${AppConstants.googleApiKey}";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception("Failed to fetch route");
    }

    final data = json.decode(response.body);

    if (data['routes'].isEmpty) {
      throw Exception("No routes found");
    }

    final String encodedPolyline =
        data['routes'][0]['overview_polyline']['points'];

  
    List<PointLatLng> decodedPoints = PolylinePoints.decodePolyline(
      encodedPolyline,
    );

    List<LatLng> routeCoordinates = decodedPoints
        .map((point) => LatLng(point.latitude, point.longitude))
        .toList();

    return RouteModel.fromPoints(routeCoordinates);
  }
}
