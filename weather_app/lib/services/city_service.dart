import 'package:csv/csv.dart';
import 'package:flutter/services.dart';
import '../models/city.dart';

class CityService {
  List<City>? _cities;

  Future<List<City>> loadCities() async {
    if (_cities != null) return _cities!;

    final rawCsv = await rootBundle.loadString('assets/cities.csv');
    final normalized = rawCsv.replaceAll('\r\n', '\n').replaceAll('\r', '\n');
    final rows = const CsvToListConverter(eol: '\n').convert(normalized);

    // Skip header row
    _cities = rows
        .skip(1)
        .where((row) => row.length >= 10)
        .map((row) {
          try {
            return City.fromCsvRow(row);
          } catch (_) {
            return null;
          }
        })
        .whereType<City>()
        .toList();

    _cities!.sort((a, b) => a.name.compareTo(b.name));
    return _cities!;
  }

  List<City> searchCities(List<City> cities, String query) {
    if (query.isEmpty) return cities;
    final q = query.toLowerCase();
    return cities.where((c) {
      if (c.name.toLowerCase().contains(q)) return true;
      if (c.alternativeNames != null &&
          c.alternativeNames!.toLowerCase().contains(q)) return true;
      return false;
    }).toList();
  }
}
