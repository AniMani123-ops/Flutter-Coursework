#!/usr/bin/env python3
"""
preprocess_gtfs.py — Convert BMTC GTFS static data to Flutter-ready JSON assets.

Usage:
    python3 preprocess_gtfs.py <path_to_bmtc_extracted_folder> <output_folder>

Example:
    python3 preprocess_gtfs.py ./bmtc_data ./assets/data

Outputs:
    routes_data.json  — All routes with stop lists (no shape points)
    shapes_data.json  — Route shape polylines (decimated to max 200 pts)
"""

import csv
import json
import os
import sys


def decimate(points: list, max_points: int = 200) -> list:
    """Simple uniform decimation of a list of points."""
    if len(points) <= max_points:
        return points
    step = len(points) / max_points
    return [points[int(i * step)] for i in range(max_points)]


def main(gtfs_dir: str, out_dir: str):
    os.makedirs(out_dir, exist_ok=True)

    print("Loading stops…")
    stops = {}
    with open(os.path.join(gtfs_dir, 'stops.txt')) as f:
        for row in csv.DictReader(f):
            stops[row['stop_id']] = {
                'stop_id':   row['stop_id'],
                'stop_name': row['stop_name'],
                'stop_desc': row.get('stop_desc', ''),
                'lat':       float(row['stop_lat']),
                'lon':       float(row['stop_lon']),
            }
    print(f"  {len(stops)} stops")

    print("Loading routes…")
    routes = {}
    with open(os.path.join(gtfs_dir, 'routes.txt')) as f:
        for row in csv.DictReader(f):
            routes[row['route_id']] = row
    print(f"  {len(routes)} routes")

    print("Loading trips…")
    route_to_trips = {}
    trip_to_shape = {}
    with open(os.path.join(gtfs_dir, 'trips.txt')) as f:
        for row in csv.DictReader(f):
            rid = row['route_id']
            route_to_trips.setdefault(rid, []).append(row)
            trip_to_shape[row['trip_id']] = row['shape_id']

    # Identify one UP and one DOWN trip per route
    needed_trips = set()
    for rid, trip_rows in route_to_trips.items():
        up = down = False
        for t in trip_rows:
            if t['direction_id'] == '0' and not up:
                needed_trips.add(t['trip_id']); up = True
            elif t['direction_id'] == '1' and not down:
                needed_trips.add(t['trip_id']); down = True
            if up and down:
                break
    print(f"  Need stop_times for {len(needed_trips)} trips")

    print("Loading stop_times (large file)…")
    trip_stops: dict[str, list] = {}
    with open(os.path.join(gtfs_dir, 'stop_times.txt')) as f:
        for row in csv.DictReader(f):
            tid = row['trip_id']
            if tid in needed_trips:
                trip_stops.setdefault(tid, []).append({
                    'stop_id':       row['stop_id'],
                    'stop_sequence': int(row['stop_sequence']),
                })
    print(f"  Loaded for {len(trip_stops)} trips")

    print("Loading shapes (large file)…")
    shape_points: dict[str, list] = {}
    with open(os.path.join(gtfs_dir, 'shapes.txt')) as f:
        for row in csv.DictReader(f):
            sid = row['shape_id']
            shape_points.setdefault(sid, []).append({
                'lat': float(row['shape_pt_lat']),
                'lon': float(row['shape_pt_lon']),
                'seq': int(row['shape_pt_sequence']),
            })
    print(f"  {len(shape_points)} shapes")

    print("Building output data structures…")
    routes_out = {}
    shapes_out = {}

    for rid, rinfo in routes.items():
        short_name = rinfo['route_short_name']
        trip_rows = route_to_trips.get(rid, [])

        directions = []
        for t in trip_rows[:2]:
            tid = t['trip_id']
            raw_stops = sorted(
                trip_stops.get(tid, []), key=lambda s: s['stop_sequence'])

            stop_list = []
            for s in raw_stops:
                sid = s['stop_id']
                if sid in stops:
                    stop_list.append({
                        'stop_id':   sid,
                        'stop_name': stops[sid]['stop_name'],
                        'stop_desc': stops[sid]['stop_desc'],
                        'lat':       stops[sid]['lat'],
                        'lon':       stops[sid]['lon'],
                        'sequence':  s['stop_sequence'],
                    })

            shape_id = t['shape_id']
            raw_shape = sorted(
                shape_points.get(shape_id, []), key=lambda p: p['seq'])
            decimated_shape = decimate(
                [[p['lat'], p['lon']] for p in raw_shape])

            shapes_out[f"{short_name}_{t['direction_id']}"] = decimated_shape
            directions.append({
                'direction_id': t['direction_id'],
                'headsign':     t['trip_headsign'],
                'stops':        stop_list,
            })

        routes_out[short_name] = {
            'route_id':         rid,
            'route_short_name': short_name,
            'route_long_name':  rinfo['route_long_name'],
            'directions':       directions,
        }

    routes_path = os.path.join(out_dir, 'routes_data.json')
    shapes_path = os.path.join(out_dir, 'shapes_data.json')

    print(f"Writing {routes_path}…")
    with open(routes_path, 'w') as f:
        json.dump(routes_out, f, separators=(',', ':'))
    print(f"  {os.path.getsize(routes_path) / 1024 / 1024:.1f} MB")

    print(f"Writing {shapes_path}…")
    with open(shapes_path, 'w') as f:
        json.dump(shapes_out, f, separators=(',', ':'))
    print(f"  {os.path.getsize(shapes_path) / 1024 / 1024:.1f} MB")

    print("Done!")


if __name__ == '__main__':
    if len(sys.argv) != 3:
        print(__doc__)
        sys.exit(1)
    main(sys.argv[1], sys.argv[2])
