import '../../domain/entities/place_entity.dart';

class PlaceModel {
  final double latitude;
  final double longitude;

  const PlaceModel({required this.latitude, required this.longitude});

  factory PlaceModel.fromJson(Map<String, dynamic> json) {
    return PlaceModel(latitude: json['lat'], longitude: json['lng']);
  }

  PlaceEntity toEntity() {
    return PlaceEntity(latitude: latitude, longitude: longitude);
  }
}
