import 'package:rider/features/location/domain/entities/route_entiry.dart';
import 'package:rider/features/location/domain/repositories/map_repository.dart';



class GetRouteUseCase {
  final MapRepository repository;

  GetRouteUseCase(this.repository);

  Future<RouteEntity> call({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) {
    return repository.getRoute(
      originLat: originLat,
      originLng: originLng,
      destLat: destLat,
      destLng: destLng,
    );
  }
}
