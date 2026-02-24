import 'package:rider/features/location/data/data_source/search_remote_datasource.dart';
import 'package:rider/features/location/data/models/place_mode.dart';

import '../../domain/entities/place_entity.dart';
import '../../domain/repositories/search_repository.dart';

class SearchRepositoryImpl implements SearchRepository {
  final SearchRemoteDataSource remoteDataSource;

  SearchRepositoryImpl(this.remoteDataSource);

  @override
  Future<PlaceEntity> searchPlace(String query) async {
    final PlaceModel model = await remoteDataSource.searchPlace(query);

    return model.toEntity();
  }

  @override
  Future<List<String>> getSuggestions(String query) {
    return remoteDataSource.getSuggestions(query);
  }
}
