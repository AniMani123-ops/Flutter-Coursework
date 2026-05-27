String weatherDescription(int code) {
  if (code == 0) return 'Clear Sky';
  if (code == 1) return 'Mainly Clear';
  if (code == 2) return 'Partly Cloudy';
  if (code == 3) return 'Overcast';
  if (code == 45 || code == 48) return 'Foggy';
  if (code == 51) return 'Light Drizzle';
  if (code == 53) return 'Moderate Drizzle';
  if (code == 55) return 'Dense Drizzle';
  if (code == 61) return 'Slight Rain';
  if (code == 63) return 'Moderate Rain';
  if (code == 65) return 'Heavy Rain';
  if (code == 71) return 'Slight Snowfall';
  if (code == 73) return 'Moderate Snowfall';
  if (code == 75) return 'Heavy Snowfall';
  if (code == 80) return 'Slight Rain Showers';
  if (code == 81) return 'Moderate Rain Showers';
  if (code == 82) return 'Violent Rain Showers';
  if (code == 95) return 'Thunderstorm';
  if (code == 96 || code == 99) return 'Thunderstorm with Hail';
  return 'Unknown';
}

String weatherEmoji(int code) {
  if (code == 0) return '☀️';
  if (code == 1) return '🌤️';
  if (code == 2) return '⛅';
  if (code == 3) return '☁️';
  if (code == 45 || code == 48) return '🌫️';
  if (code >= 51 && code <= 55) return '🌦️';
  if (code >= 61 && code <= 65) return '🌧️';
  if (code >= 71 && code <= 75) return '❄️';
  if (code >= 80 && code <= 82) return '🌨️';
  if (code == 95) return '⛈️';
  if (code == 96 || code == 99) return '🌩️';
  return '🌡️';
}

String formatDate(String dateStr) {
  final parts = dateStr.split('-');
  if (parts.length != 3) return dateStr;
  final months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];
  final month = int.tryParse(parts[1]) ?? 0;
  return '${parts[2]} ${months[month]} ${parts[0]}';
}
