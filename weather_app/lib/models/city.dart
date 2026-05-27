class City {
  final int sno;
  final String name;
  final String? alternativeNames;
  final double latitude;
  final double longitude;
  final String state;

  City({
    required this.sno,
    required this.name,
    this.alternativeNames,
    required this.latitude,
    required this.longitude,
    required this.state,
  });

  factory City.fromCsvRow(List<dynamic> row) {
    return City(
      sno: int.tryParse(row[0].toString()) ?? 0,
      name: row[1].toString().trim(),
      alternativeNames:
          row[2].toString().trim().isEmpty ? null : row[2].toString().trim(),
      latitude: double.tryParse(row[4].toString()) ?? 0.0,
      longitude: double.tryParse(row[5].toString()) ?? 0.0,
      state: row[9].toString().trim(),
    );
  }

  @override
  String toString() => name;
}
