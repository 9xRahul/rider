import '../entities/place_entity.dart';

abstract class SearchRepository {
  Future<PlaceEntity> searchPlace(String query);
  Future<List<String>> getSuggestions(String query);
}
