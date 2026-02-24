import 'package:rider/features/location/domain/entities/route_entiry.dart';

abstract class MapRepository {
  Future<RouteEntity> getRoute({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  });
}
