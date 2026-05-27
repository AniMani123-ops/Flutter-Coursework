// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import '../services/gtfs_service.dart';
import 'route_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  List<String> _suggestions = [];
  bool _showSuggestions = false;

  @override
  void initState() {
    super.initState();
    _searchCtrl.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onQueryChanged() {
    final q = _searchCtrl.text.trim();
    final results = GtfsService().searchRoutes(q);
    setState(() {
      _suggestions = results.take(50).toList();
      _showSuggestions = q.isNotEmpty;
    });
  }

  void _selectRoute(String shortName) {
    _focusNode.unfocus();
    setState(() {
      _searchCtrl.text = shortName;
      _showSuggestions = false;
    });
    _navigateToRoute(shortName);
  }

  void _navigateToRoute(String shortName) {
    final route = GtfsService().getRoute(shortName);
    if (route == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Route "$shortName" not found'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RouteDetailScreen(route: route),
      ),
    );
  }

  void _onSearch() {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) return;
    // Try exact match first
    final exact = GtfsService().getRoute(q);
    if (exact != null) {
      _navigateToRoute(q);
    } else {
      // Partial match — show first suggestion
      final results = GtfsService().searchRoutes(q);
      if (results.isNotEmpty) {
        _navigateToRoute(results.first);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('No routes matching "$q"'),
            backgroundColor: Colors.orange,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final service = GtfsService();
    final totalRoutes = service.isLoaded ? service.allRouteNames.length : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        slivers: [
          // Hero header
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: const Color(0xFF1A237E),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1A237E), Color(0xFF283593)],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.directions_bus_rounded,
                                color: Colors.white, size: 28),
                            const SizedBox(width: 10),
                            const Text(
                              'BMTC Bus Routes',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Text(
                          'Bangalore Metropolitan Transport',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        if (totalRoutes > 0)
                          Text(
                            '$totalRoutes routes available',
                            style: TextStyle(
                                color: Colors.white.withOpacity(0.6),
                                fontSize: 12),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search card
                  Card(
                    elevation: 4,
                    margin: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Find a Bus Route',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 16,
                              color: Color(0xFF1A237E),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _searchCtrl,
                                  focusNode: _focusNode,
                                  textCapitalization:
                                      TextCapitalization.characters,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Enter route number (e.g. 500C, 500CA...)',
                                    prefixIcon: Icon(Icons.search,
                                        color: Color(0xFF1A237E)),
                                    suffixIcon: null,
                                  ),
                                  onSubmitted: (_) => _onSearch(),
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                onPressed: _onSearch,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF1A237E),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18, vertical: 14),
                                  shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(12)),
                                ),
                                child: const Icon(Icons.arrow_forward),
                              ),
                            ],
                          ),

                          // Autocomplete suggestions
                          if (_showSuggestions && _suggestions.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: const Color(0xFFE0E0E0)),
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white,
                              ),
                              constraints:
                                  const BoxConstraints(maxHeight: 220),
                              child: ListView.separated(
                                shrinkWrap: true,
                                padding: EdgeInsets.zero,
                                itemCount: _suggestions.length,
                                separatorBuilder: (_, __) =>
                                    const Divider(height: 1),
                                itemBuilder: (context, i) {
                                  final name = _suggestions[i];
                                  return ListTile(
                                    dense: true,
                                    leading: const Icon(
                                        Icons.directions_bus_rounded,
                                        size: 18,
                                        color: Color(0xFF1A237E)),
                                    title: Text(name,
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w600)),
                                    subtitle: Text(
                                      _getRouteLongName(name),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                    onTap: () => _selectRoute(name),
                                  );
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Popular routes section
                  const Text(
                    'Popular Routes',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: Color(0xFF1A237E),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),

          // Popular route chips
          SliverToBoxAdapter(
            child: SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16),
                children: _popularRoutes.map((r) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.directions_bus_rounded,
                          size: 16),
                      label: Text(r,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600)),
                      backgroundColor: Colors.white,
                      side: const BorderSide(color: Color(0xFF1A237E)),
                      labelStyle:
                          const TextStyle(color: Color(0xFF1A237E)),
                      onPressed: () => _selectRoute(r),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),

          // All routes list header
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'All Routes',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  color: Color(0xFF1A237E),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 8)),

          // Routes list (all routes)
          if (service.isLoaded)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, i) {
                  final name = service.allRouteNames[i];
                  return _RouteListTile(
                    shortName: name,
                    longName: _getRouteLongName(name),
                    onTap: () => _selectRoute(name),
                  );
                },
                childCount: service.allRouteNames.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }

  String _getRouteLongName(String shortName) {
    final raw = GtfsService().getRoute(shortName);
    return raw?.longName ?? '';
  }
}

const List<String> _popularRoutes = [
  '500C', 'KBS-3C', '500', 'G2', 'G3', '335E', '201R', 'V-1', 'V-2', 'KIA-3',
];

class _RouteListTile extends StatelessWidget {
  final String shortName;
  final String longName;
  final VoidCallback onTap;

  const _RouteListTile({
    required this.shortName,
    required this.longName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: const Color(0xFF1A237E).withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(Icons.directions_bus_rounded,
              color: Color(0xFF1A237E), size: 24),
        ),
        title: Text(
          shortName,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
        ),
        subtitle: Text(
          longName,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style:
              const TextStyle(fontSize: 12, color: Colors.black54),
        ),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
        onTap: onTap,
      ),
    );
  }
}
