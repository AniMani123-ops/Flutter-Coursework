// lib/services/gtfs_service.dart

import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/route_models.dart';

class GtfsService {
  // Singleton
  static final GtfsService _instance = GtfsService._internal();
  factory GtfsService() => _instance;
  GtfsService._internal();

  // Loaded data
  Map<String, dynamic>? _rawRoutes;
  Map<String, dynamic>? _rawShapes;

  bool _routesLoaded = false;
  bool _shapesLoaded = false;

  // Sorted list of route short names for search
  List<String> _routeNames = [];

  /// Load routes data from assets (call once at startup)
  Future<void> loadRoutes() async {
    if (_routesLoaded) return;
    final jsonStr =
        await rootBundle.loadString('assets/data/routes_data.json');
    _rawRoutes = jsonDecode(jsonStr) as Map<String, dynamic>;
    _routeNames = _rawRoutes!.keys.toList()..sort();
    _routesLoaded = true;
  }

  /// Load shapes data from assets (lazy-loaded when map is shown)
  Future<void> loadShapes() async {
    if (_shapesLoaded) return;
    final jsonStr =
        await rootBundle.loadString('assets/data/shapes_data.json');
    _rawShapes = jsonDecode(jsonStr) as Map<String, dynamic>;
    _shapesLoaded = true;
  }

  /// Returns all route short names, sorted.
  List<String> get allRouteNames {
    assert(_routesLoaded, 'Call loadRoutes() first');
    return _routeNames;
  }

  /// Search route names that contain [query] (case-insensitive).
  List<String> searchRoutes(String query) {
    if (!_routesLoaded) return [];
    if (query.isEmpty) return _routeNames;
    final q = query.toUpperCase();
    return _routeNames.where((name) => name.toUpperCase().contains(q)).toList();
  }

  /// Get a fully-parsed BusRoute by short name.
  BusRoute? getRoute(String shortName) {
    if (!_routesLoaded || _rawRoutes == null) return null;
    final raw = _rawRoutes![shortName];
    if (raw == null) return null;
    return BusRoute.fromJson(raw as Map<String, dynamic>);
  }

  /// Get shape points for a route direction.
  /// Key format: "{shortName}_{directionId}" e.g. "244-C VSD_0"
  List<List<double>> getShape(String shortName, String directionId) {
    if (!_shapesLoaded || _rawShapes == null) return [];
    final key = '${shortName}_$directionId';
    final raw = _rawShapes![key];
    if (raw == null) return [];
    return (raw as List<dynamic>)
        .map((pt) => (pt as List<dynamic>)
            .map((v) => (v as num).toDouble())
            .toList())
        .toList();
  }

  bool get isLoaded => _routesLoaded;
  bool get shapesLoaded => _shapesLoaded;
}
