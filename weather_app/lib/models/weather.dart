class CurrentWeather {
  final double temperature;
  final double apparentTemperature;
  final int weatherCode;
  final double windspeed;
  final int relativeHumidity;

  CurrentWeather({
    required this.temperature,
    required this.apparentTemperature,
    required this.weatherCode,
    required this.windspeed,
    required this.relativeHumidity,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return CurrentWeather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      apparentTemperature:
          (current['apparent_temperature'] as num).toDouble(),
      weatherCode: current['weather_code'] as int,
      windspeed: (current['wind_speed_10m'] as num).toDouble(),
      relativeHumidity: current['relative_humidity_2m'] as int,
    );
  }
}

class DailyForecast {
  final String date;
  final double maxTemperature;
  final double minTemperature;
  final double maxApparentTemperature;
  final double minApparentTemperature;
  final int weatherCode;
  final double precipitationSum;

  DailyForecast({
    required this.date,
    required this.maxTemperature,
    required this.minTemperature,
    required this.maxApparentTemperature,
    required this.minApparentTemperature,
    required this.weatherCode,
    required this.precipitationSum,
  });
}

class WeatherData {
  final CurrentWeather current;
  final List<DailyForecast> dailyForecast; // today + next day

  WeatherData({required this.current, required this.dailyForecast});

  factory WeatherData.fromJson(Map<String, dynamic> json) {
    final current = CurrentWeather.fromJson(json);

    final daily = json['daily'] as Map<String, dynamic>;
    final dates = daily['time'] as List<dynamic>;
    final maxTemps = daily['temperature_2m_max'] as List<dynamic>;
    final minTemps = daily['temperature_2m_min'] as List<dynamic>;
    final maxApparent = daily['apparent_temperature_max'] as List<dynamic>;
    final minApparent = daily['apparent_temperature_min'] as List<dynamic>;
    final codes = daily['weather_code'] as List<dynamic>;
    final precip = daily['precipitation_sum'] as List<dynamic>;

    final forecasts = <DailyForecast>[];
    // Index 0 = today, index 1 = tomorrow
    for (int i = 0; i < dates.length && i < 2; i++) {
      forecasts.add(DailyForecast(
        date: dates[i].toString(),
        maxTemperature: (maxTemps[i] as num).toDouble(),
        minTemperature: (minTemps[i] as num).toDouble(),
        maxApparentTemperature: (maxApparent[i] as num).toDouble(),
        minApparentTemperature: (minApparent[i] as num).toDouble(),
        weatherCode: codes[i] as int,
        precipitationSum: (precip[i] as num).toDouble(),
      ));
    }

    return WeatherData(current: current, dailyForecast: forecasts);
  }
}
