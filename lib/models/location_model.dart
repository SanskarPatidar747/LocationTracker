class LocationModel {
  final double latitude;
  final double longitude;
  final String name;

  LocationModel({
    required this.latitude,
    required this.longitude,
    required this.name,
  });

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'name': name,
    };
  }

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      latitude: json['latitude'] ?? 0.0,
      longitude: json['longitude'] ?? 0.0,
      name: json['name'] ?? '',
    );
  }
}
