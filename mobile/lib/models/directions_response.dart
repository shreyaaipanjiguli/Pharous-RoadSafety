class DirectionsCollectionResponse {
  final List<DirectionsRouteOption> routes;

  DirectionsCollectionResponse({required this.routes});

  factory DirectionsCollectionResponse.fromJson(
    Map<String, dynamic> json,
  ) {
    return DirectionsCollectionResponse(
      routes: (json['routes'] as List<dynamic>? ?? [])
          .map(
            (route) => DirectionsRouteOption.fromJson(
              Map<String, dynamic>.from(route as Map),
            ),
          )
          .toList(),
    );
  }
}

class DirectionsRouteOption {
  final double distanceM;
  final double durationS;
  final DirectionsGeometry geometry;

  DirectionsRouteOption({
    required this.distanceM,
    required this.durationS,
    required this.geometry,
  });

  factory DirectionsRouteOption.fromJson(Map<String, dynamic> json) {
    return DirectionsRouteOption(
      distanceM: (json['distance_m'] as num).toDouble(),
      durationS: (json['duration_s'] as num).toDouble(),
      geometry: DirectionsGeometry.fromJson(
        Map<String, dynamic>.from(json['geometry'] as Map),
      ),
    );
  }
}

class DirectionsGeometry {
  final String type;
  final List<List<double>> coordinates;

  DirectionsGeometry({
    required this.type,
    required this.coordinates,
  });

  factory DirectionsGeometry.fromJson(Map<String, dynamic> json) {
    return DirectionsGeometry(
      type: json['type'] as String? ?? 'LineString',
      coordinates: (json['coordinates'] as List<dynamic>)
          .map(
            (point) => (point as List<dynamic>)
                .map((value) => (value as num).toDouble())
                .toList(),
          )
          .toList(),
    );
  }
}
