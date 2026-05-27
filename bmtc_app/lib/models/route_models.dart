// lib/models/route_models.dart

class BusStop {
  final String stopId;
  final String stopName;
  final String stopDesc;
  final double lat;
  final double lon;
  final int sequence;

  const BusStop({
    required this.stopId,
    required this.stopName,
    required this.stopDesc,
    required this.lat,
    required this.lon,
    required this.sequence,
  });

  factory BusStop.fromJson(Map<String, dynamic> json) {
    return BusStop(
      stopId: json['stop_id'] as String,
      stopName: json['stop_name'] as String,
      stopDesc: json['stop_desc'] as String? ?? '',
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      sequence: (json['sequence'] as num).toInt(),
    );
  }
}

class RouteDirection {
  final String directionId;
  final String headsign;
  final List<BusStop> stops;

  const RouteDirection({
    required this.directionId,
    required this.headsign,
    required this.stops,
  });

  factory RouteDirection.fromJson(Map<String, dynamic> json) {
    final stopList = (json['stops'] as List<dynamic>)
        .map((s) => BusStop.fromJson(s as Map<String, dynamic>))
        .toList();
    return RouteDirection(
      directionId: json['direction_id'] as String,
      headsign: json['headsign'] as String,
      stops: stopList,
    );
  }
}

class BusRoute {
  final String routeId;
  final String shortName;
  final String longName;
  final List<RouteDirection> directions;

  const BusRoute({
    required this.routeId,
    required this.shortName,
    required this.longName,
    required this.directions,
  });

  factory BusRoute.fromJson(Map<String, dynamic> json) {
    final dirList = (json['directions'] as List<dynamic>)
        .map((d) => RouteDirection.fromJson(d as Map<String, dynamic>))
        .toList();
    return BusRoute(
      routeId: json['route_id'] as String,
      shortName: json['route_short_name'] as String,
      longName: json['route_long_name'] as String,
      directions: dirList,
    );
  }

  /// Return a human-readable label: "244-C VSD"
  String get displayName => shortName;
}
