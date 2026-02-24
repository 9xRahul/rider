import '../entities/place_entity.dart';
import '../repositories/search_repository.dart';

class SearchPlaceUseCase {
  final SearchRepository repository;

  SearchPlaceUseCase(this.repository);

  Future<PlaceEntity> call(String query) {
    return repository.searchPlace(query);
  }
  Future<List<String>> getSuggestions(String query) {
    return repository.getSuggestions(query);
  }
}
