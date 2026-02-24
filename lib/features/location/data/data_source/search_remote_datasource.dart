import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:rider/core/contants/app_constants.dart';
import 'package:rider/features/location/data/models/place_mode.dart';

class SearchRemoteDataSource {
  Future<PlaceModel> searchPlace(String query) async {
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json"
        "?address=$query"
        "&region=in"
        "&components=country:IN"
        "&key=${AppConstants.googleApiKey}";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      throw Exception("Search failed");
    }

    final data = json.decode(response.body);

    final location = data['results'][0]['geometry']['location'];

    return PlaceModel.fromJson(location);
  }

  Future<List<String>> getSuggestions(String query) async {
    final url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json"
        "?input=$query"
        "&components=country:in"
        "&key=${AppConstants.googleApiKey}";

    final response = await http.get(Uri.parse(url));

    final data = json.decode(response.body);

    final predictions = data['predictions'] as List;

    return predictions.map((p) => p['description'] as String).toList();
  }
}
