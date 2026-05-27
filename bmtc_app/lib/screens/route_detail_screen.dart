// lib/screens/route_detail_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../models/route_models.dart';
import '../services/gtfs_service.dart';
import '../widgets/stop_list_tile.dart';

class RouteDetailScreen extends StatefulWidget {
  final BusRoute route;

  const RouteDetailScreen({super.key, required this.route});

  @override
  State<RouteDetailScreen> createState() => _RouteDetailScreenState();
}

class _RouteDetailScreenState extends State<RouteDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _selectedDirection = 0;
  bool _loadingShapes = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadShapes();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadShapes() async {
    if (GtfsService().shapesLoaded) return;
    setState(() => _loadingShapes = true);
    await GtfsService().loadShapes();
    if (mounted) setState(() => _loadingShapes = false);
  }

  BusRoute get route => widget.route;

  RouteDirection get currentDirection =>
      route.directions[_selectedDirection];

  List<List<double>> get currentShape => GtfsService()
      .getShape(route.shortName, currentDirection.directionId);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(route.shortName),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: _showRouteInfo,
            tooltip: 'Route Info',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(icon: Icon(Icons.list_alt_rounded), text: 'Stops'),
            Tab(icon: Icon(Icons.map_outlined), text: 'Map'),
          ],
        ),
      ),
      body: Column(
        children: [
          // Route header
          _RouteHeader(route: route),

          // Direction selector (if >1 direction)
          if (route.directions.length > 1)
            _DirectionSelector(
              directions: route.directions,
              selected: _selectedDirection,
              onChanged: (idx) => setState(() => _selectedDirection = idx),
            ),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                // STOPS TAB
                _StopsTab(direction: currentDirection),

                // MAP TAB
                _MapTab(
                  route: route,
                  direction: currentDirection,
                  shapePoints: currentShape,
                  isLoadingShapes: _loadingShapes,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRouteInfo() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.directions_bus_rounded,
                      color: Color(0xFF1A237E), size: 28),
                  const SizedBox(width: 10),
                  Text(
                    route.shortName,
                    style: const TextStyle(
                        fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(route.longName,
                  style: const TextStyle(fontSize: 15, color: Colors.black87)),
              const SizedBox(height: 16),
              _InfoRow(
                  label: 'Route ID', value: route.routeId),
              _InfoRow(
                  label: 'Directions',
                  value: '${route.directions.length}'),
              for (final d in route.directions)
                _InfoRow(
                  label: 'Dir ${d.directionId} stops',
                  value: '${d.stops.length} stops → ${d.headsign}',
                ),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}

// ─── Sub-widgets ────────────────────────────────────────────────────────────

class _RouteHeader extends StatelessWidget {
  final BusRoute route;
  const _RouteHeader({required this.route});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1A237E),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      child: Row(
        children: [
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              route.shortName,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              route.longName,
              style: TextStyle(
                  color: Colors.white.withOpacity(0.85), fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _DirectionSelector extends StatelessWidget {
  final List<RouteDirection> directions;
  final int selected;
  final ValueChanged<int> onChanged;

  const _DirectionSelector({
    required this.directions,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF283593),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text(
            'Direction:',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children:
                    List.generate(directions.length, (i) {
                  final d = directions[i];
                  final isSelected = i == selected;
                  return GestureDetector(
                    onTap: () => onChanged(i),
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? Colors.white
                            : Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            d.directionId == '0'
                                ? Icons.arrow_upward
                                : Icons.arrow_downward,
                            size: 14,
                            color: isSelected
                                ? const Color(0xFF1A237E)
                                : Colors.white,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            d.headsign,
                            style: TextStyle(
                              color: isSelected
                                  ? const Color(0xFF1A237E)
                                  : Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StopsTab extends StatelessWidget {
  final RouteDirection direction;
  const _StopsTab({required this.direction});

  @override
  Widget build(BuildContext context) {
    final stops = direction.stops;
    if (stops.isEmpty) {
      return const Center(
        child: Text('No stops data available.',
            style: TextStyle(color: Colors.grey)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 12),
      itemCount: stops.length,
      itemBuilder: (context, i) {
        final stop = stops[i];
        final isFirst = i == 0;
        final isLast = i == stops.length - 1;
        return StopListTile(
          stop: stop,
          index: i + 1,
          isFirst: isFirst,
          isLast: isLast,
        );
      },
    );
  }
}

class _MapTab extends StatelessWidget {
  final BusRoute route;
  final RouteDirection direction;
  final List<List<double>> shapePoints;
  final bool isLoadingShapes;

  const _MapTab({
    required this.route,
    required this.direction,
    required this.shapePoints,
    required this.isLoadingShapes,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoadingShapes) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Color(0xFF1A237E)),
            SizedBox(height: 16),
            Text('Loading map data…',
                style: TextStyle(color: Colors.grey)),
          ],
        ),
      );
    }

    final stops = direction.stops;
    if (stops.isEmpty) {
      return const Center(
          child: Text('No location data available.'));
    }

    // Compute center (midpoint of stops)
    double avgLat = stops.fold(0.0, (s, st) => s + st.lat) / stops.length;
    double avgLon = stops.fold(0.0, (s, st) => s + st.lon) / stops.length;

    // Bounds for auto-fit
    double minLat = stops.map((s) => s.lat).reduce((a, b) => a < b ? a : b);
    double maxLat = stops.map((s) => s.lat).reduce((a, b) => a > b ? a : b);
    double minLon = stops.map((s) => s.lon).reduce((a, b) => a < b ? a : b);
    double maxLon = stops.map((s) => s.lon).reduce((a, b) => a > b ? a : b);

    final bounds = LatLngBounds(
      LatLng(minLat - 0.005, minLon - 0.005),
      LatLng(maxLat + 0.005, maxLon + 0.005),
    );

    // Shape polyline
    final polylinePoints = shapePoints
        .map((pt) => LatLng(pt[0], pt[1]))
        .toList();

    // Stop markers
    final markers = stops.asMap().entries.map((e) {
      final i = e.key;
      final stop = e.value;
      final isTerminal = i == 0 || i == stops.length - 1;
      return Marker(
        point: LatLng(stop.lat, stop.lon),
        width: isTerminal ? 32 : 22,
        height: isTerminal ? 32 : 22,
        child: Tooltip(
          message: '${stop.sequence}. ${stop.stopName}',
          child: Container(
            decoration: BoxDecoration(
              color: isTerminal
                  ? const Color(0xFF1A237E)
                  : Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF1A237E),
                width: isTerminal ? 0 : 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: isTerminal
                ? const Icon(Icons.flag_rounded,
                    color: Colors.white, size: 16)
                : null,
          ),
        ),
      );
    }).toList();

    final mapController = MapController();

    return Stack(
      children: [
        FlutterMap(
          mapController: mapController,
          options: MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: bounds,
              padding: const EdgeInsets.all(40),
            ),
          ),
          children: [
            // OSM tile layer
            TileLayer(
              urlTemplate:
                  'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.bmtc.routes',
              maxZoom: 19,
            ),

            // Route shape polyline
            if (polylinePoints.isNotEmpty)
              PolylineLayer(
                polylines: [
                  Polyline(
                    points: polylinePoints,
                    strokeWidth: 4.0,
                    color: const Color(0xFF1565C0),
                    borderStrokeWidth: 1.5,
                    borderColor: Colors.white,
                  ),
                ],
              ),

            // Stop markers
            MarkerLayer(markers: markers),
          ],
        ),

        // Legend card
        Positioned(
          bottom: 16,
          left: 16,
          child: Card(
            elevation: 4,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 20,
                      height: 4,
                      color: const Color(0xFF1565C0),
                    ),
                    const SizedBox(width: 6),
                    const Text('Route', style: TextStyle(fontSize: 12)),
                  ]),
                  const SizedBox(height: 4),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: const Color(0xFF1A237E), width: 2),
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Text('Stop', style: TextStyle(fontSize: 12)),
                  ]),
                  const SizedBox(height: 4),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      width: 14,
                      height: 14,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1A237E),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.flag_rounded,
                          color: Colors.white, size: 8),
                    ),
                    const SizedBox(width: 6),
                    const Text('Terminal', style: TextStyle(fontSize: 12)),
                  ]),
                ],
              ),
            ),
          ),
        ),

        // Stop count badge
        Positioned(
          top: 12,
          right: 12,
          child: Card(
            elevation: 4,
            color: const Color(0xFF1A237E),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Text(
                '${stops.length} stops',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  const _InfoRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(
                    fontWeight: FontWeight.w600, color: Colors.black54)),
          ),
          Expanded(
              child: Text(value,
                  style: const TextStyle(color: Colors.black87))),
        ],
      ),
    );
  }
}
