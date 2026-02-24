import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rider/features/location/domain/entities/route_entiry.dart';


class RouteModel {
  final List<LatLng> points;

  const RouteModel({required this.points});

  factory RouteModel.fromPoints(List<LatLng> points) {
    return RouteModel(points: points);
  }

  RouteEntity toEntity() {
    return RouteEntity(points: points);
  }
}
