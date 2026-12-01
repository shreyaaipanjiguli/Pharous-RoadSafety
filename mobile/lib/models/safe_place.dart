class SafePlace {
  final String id;
  final String name;
  final String category;
  final double latitude;
  final double longitude;
  final String? address;
  final double distanceM;

  const SafePlace({
    required this.id,
    required this.name,
    required this.category,
    required this.latitude,
    required this.longitude,
    this.address,
    required this.distanceM,
  });

  factory SafePlace.fromJson(Map<String, dynamic> json) {
    return SafePlace(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      address: json['address'] as String?,
      distanceM: (json['distance_m'] as num).toDouble(),
    );
  }

  String get formattedDistance {
    if (distanceM < 1000) {
      return '${distanceM.round()} m away';
    }
    return '${(distanceM / 1000).toStringAsFixed(1)} km away';
  }
}
