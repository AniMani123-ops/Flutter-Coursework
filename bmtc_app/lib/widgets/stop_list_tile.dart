// lib/widgets/stop_list_tile.dart

import 'package:flutter/material.dart';
import '../models/route_models.dart';

class StopListTile extends StatelessWidget {
  final BusStop stop;
  final int index;
  final bool isFirst;
  final bool isLast;

  const StopListTile({
    super.key,
    required this.stop,
    required this.index,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline column
          SizedBox(
            width: 64,
            child: Column(
              children: [
                // Top line
                if (!isFirst)
                  Expanded(
                    flex: 1,
                    child: Center(
                      child: Container(
                        width: 2,
                        color: const Color(0xFF1A237E).withOpacity(0.3),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 8),

                // Dot
                _StopDot(
                  index: index,
                  isFirst: isFirst,
                  isLast: isLast,
                ),

                // Bottom line
                if (!isLast)
                  Expanded(
                    flex: 2,
                    child: Center(
                      child: Container(
                        width: 2,
                        color: const Color(0xFF1A237E).withOpacity(0.3),
                      ),
                    ),
                  )
                else
                  const SizedBox(height: 8),
              ],
            ),
          ),

          // Content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: 16, top: 6, bottom: 6),
              child: Card(
                margin: const EdgeInsets.only(bottom: 4),
                elevation: isFirst || isLast ? 3 : 1,
                color: isFirst || isLast
                    ? const Color(0xFF1A237E).withOpacity(0.05)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                  side: isFirst || isLast
                      ? const BorderSide(
                          color: Color(0xFF1A237E), width: 1.5)
                      : BorderSide.none,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              stop.stopName,
                              style: TextStyle(
                                fontWeight: isFirst || isLast
                                    ? FontWeight.w800
                                    : FontWeight.w600,
                                fontSize: 14,
                                color: isFirst || isLast
                                    ? const Color(0xFF1A237E)
                                    : Colors.black87,
                              ),
                            ),
                          ),
                          if (isFirst)
                            _Badge(
                                label: 'Origin',
                                color: Colors.green.shade700),
                          if (isLast)
                            _Badge(
                                label: 'Destination',
                                color: const Color(0xFF1A237E)),
                        ],
                      ),
                      if (stop.stopDesc.isNotEmpty &&
                          stop.stopDesc != stop.stopName) ...[
                        const SizedBox(height: 3),
                        Text(
                          stop.stopDesc,
                          style: const TextStyle(
                              fontSize: 12, color: Colors.black45),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined,
                              size: 12, color: Colors.grey),
                          const SizedBox(width: 2),
                          Text(
                            '${stop.lat.toStringAsFixed(4)}, '
                            '${stop.lon.toStringAsFixed(4)}',
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StopDot extends StatelessWidget {
  final int index;
  final bool isFirst;
  final bool isLast;

  const _StopDot(
      {required this.index, required this.isFirst, required this.isLast});

  @override
  Widget build(BuildContext context) {
    if (isFirst || isLast) {
      return Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFF1A237E),
          shape: BoxShape.circle,
        ),
        child: Icon(
          isFirst ? Icons.trip_origin : Icons.location_on_rounded,
          color: Colors.white,
          size: 16,
        ),
      );
    }
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(
            color: const Color(0xFF1A237E).withOpacity(0.6), width: 2),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 3,
              offset: const Offset(0, 1)),
        ],
      ),
      child: Center(
        child: Text(
          index <= 99 ? '$index' : '•',
          style: const TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A237E)),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
