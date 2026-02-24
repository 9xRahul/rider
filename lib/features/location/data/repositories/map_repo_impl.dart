
import 'package:rider/features/location/data/data_source/remote_data_source.dart';
import 'package:rider/features/location/domain/entities/route_entiry.dart';

import '../../domain/repositories/map_repository.dart';

import '../models/route_model.dart';

class MapRepositoryImpl implements MapRepository {
  final MapRemoteDataSource remoteDataSource;

  MapRepositoryImpl(this.remoteDataSource);

  @override
  Future<RouteEntity> getRoute({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final RouteModel model = await remoteDataSource.fetchRoute(
      originLat,
      originLng,
      destLat,
      destLng,
    );

    return model.toEntity();
  }
}
