# BMTC Bus Route Explorer

A Flutter app that lets users search BMTC (Bangalore Metropolitan Transport Corporation) bus routes and view all stops along a route, including an interactive map.

## Features

- **Route Search**: Type a route number (e.g. `500C`, `KBS-3C`, `244-C VSD`) with live autocomplete
- **All Routes List**: Browse all 4,210 BMTC routes
- **Stop Information**: See every stop along a route in a beautiful timeline view, with coordinates and terminal badges
- **Direction Support**: Switch between UP/DOWN directions for each route
- **Interactive Map** (Extra Effort): Uses `flutter_map` + OpenStreetMap tiles to display:
  - The route polyline (from GTFS shapes data)
  - All bus stop markers
  - Terminal flags for origin/destination stops
  - Auto-fit camera to the route bounds

## Data Source

Uses BMTC GTFS static data (`bmtc.zip`) containing:
- `routes.txt` — 4,210 routes
- `trips.txt` — 55,091 trips
- `stop_times.txt` — 1.4 million entries
- `shapes.txt` — 2.1 million shape points (decimated to 200 pts/direction for performance)
- `stops.txt` — 9,454 stops

Pre-processed into two asset files:
- `assets/data/routes_data.json` — All route + stop data (~22 MB)
- `assets/data/shapes_data.json` — Route shape polylines (~17 MB)

## Getting Started

### Prerequisites

- Flutter SDK ≥ 3.10.0 (Dart ≥ 3.0.0)
- Android SDK or iOS Xcode configured

### Running

```bash
flutter pub get
flutter run
```

### Building APK

```bash
flutter build apk --release
```

## Project Structure

```
lib/
  main.dart                  # App entry point + loading splash
  models/
    route_models.dart        # BusStop, RouteDirection, BusRoute models
  services/
    gtfs_service.dart        # Singleton data loader + query service
  screens/
    home_screen.dart         # Search + route list
    route_detail_screen.dart # Stops tab + Map tab
  widgets/
    stop_list_tile.dart      # Timeline-styled stop row
assets/
  data/
    routes_data.json         # Pre-processed GTFS route+stop data
    shapes_data.json         # Pre-processed GTFS shape polylines
```

## Dependencies

| Package | Purpose |
|---------|---------|
| `flutter_map ^6.1.0` | Interactive map (Extra effort feature) |
| `latlong2 ^0.9.0` | LatLng coordinate type for flutter_map |
| `cupertino_icons ^1.0.6` | iOS-style icons |

## Notes

- The app loads `routes_data.json` on startup (shows a loading splash). This takes a few seconds on first launch.
- Shape data (`shapes_data.json`) is lazy-loaded only when the Map tab is first opened.
- The map requires an internet connection to load OpenStreetMap tiles.
- GTFS shapes are decimated to 200 points per direction (from ~300 avg) to keep the file size manageable while preserving route accuracy.
