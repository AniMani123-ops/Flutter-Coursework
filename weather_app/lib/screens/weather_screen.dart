import 'package:flutter/material.dart';
import '../models/city.dart';
import '../models/weather.dart';
import '../services/city_service.dart';
import '../services/weather_service.dart';
import '../utils/weather_utils.dart';

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final CityService _cityService = CityService();
  final WeatherService _weatherService = WeatherService();
  final TextEditingController _searchController = TextEditingController();

  List<City> _allCities = [];
  List<City> _filteredCities = [];
  City? _selectedCity;
  WeatherData? _weatherData;
  bool _loadingCities = true;
  bool _loadingWeather = false;
  String? _error;
  bool _showDropdown = false;

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCities() async {
    try {
      final cities = await _cityService.loadCities();
      setState(() {
        _allCities = cities;
        _filteredCities = cities;
        _loadingCities = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to load cities: $e';
        _loadingCities = false;
      });
    }
  }

  void _onSearchChanged(String query) {
    setState(() {
      _filteredCities = _cityService.searchCities(_allCities, query);
      _showDropdown = query.isNotEmpty;
      if (query.isEmpty) {
        _selectedCity = null;
        _weatherData = null;
      }
    });
  }

  Future<void> _selectCity(City city) async {
    setState(() {
      _selectedCity = city;
      _showDropdown = false;
      _searchController.text = city.name;
      _weatherData = null;
      _loadingWeather = true;
      _error = null;
    });

    try {
      final weather =
          await _weatherService.fetchWeather(city.latitude, city.longitude);
      setState(() {
        _weatherData = weather;
        _loadingWeather = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Failed to fetch weather: $e';
        _loadingWeather = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a237e), Color(0xFF0d47a1), Color(0xFF006064)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: _loadingCities
                    ? const Center(
                        child: CircularProgressIndicator(color: Colors.white))
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            _buildSearchBar(),
                            if (_showDropdown && _filteredCities.isNotEmpty)
                              _buildDropdown(),
                            const SizedBox(height: 16),
                            if (_loadingWeather)
                              const Padding(
                                padding: EdgeInsets.only(top: 40),
                                child: CircularProgressIndicator(
                                    color: Colors.white),
                              ),
                            if (_error != null) _buildError(),
                            if (_weatherData != null && _selectedCity != null)
                              _buildWeatherContent(),
                            if (_selectedCity == null && !_loadingWeather)
                              _buildPlaceholder(),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          const Icon(Icons.wb_sunny, color: Colors.amber, size: 28),
          const SizedBox(width: 10),
          const Text(
            'India Weather',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const Spacer(),
          Text(
            '${_allCities.length} cities',
            style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.3)),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: _onSearchChanged,
        style: const TextStyle(color: Colors.white, fontSize: 16),
        decoration: InputDecoration(
          hintText: 'Search for a city...',
          hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
          prefixIcon: const Icon(Icons.search, color: Colors.white70),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear, color: Colors.white70),
                  onPressed: () {
                    _searchController.clear();
                    _onSearchChanged('');
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      constraints: const BoxConstraints(maxHeight: 250),
      decoration: BoxDecoration(
        color: const Color(0xFF0d47a1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4))
        ],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: _filteredCities.length > 20 ? 20 : _filteredCities.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.white.withOpacity(0.1)),
        itemBuilder: (context, index) {
          final city = _filteredCities[index];
          return ListTile(
            dense: true,
            leading: const Icon(Icons.location_on, color: Colors.white54, size: 18),
            title: Text(city.name,
                style: const TextStyle(color: Colors.white, fontSize: 15)),
            subtitle: Text(city.state,
                style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 12)),
            onTap: () => _selectCity(city),
          );
        },
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Icon(Icons.travel_explore,
              size: 80, color: Colors.white.withOpacity(0.3)),
          const SizedBox(height: 16),
          Text(
            'Search for an Indian city\nto get current weather',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white.withOpacity(0.5),
                fontSize: 16,
                height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildError() {
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, color: Colors.redAccent),
          const SizedBox(width: 10),
          Expanded(
              child: Text(_error!,
                  style: const TextStyle(color: Colors.redAccent))),
        ],
      ),
    );
  }

  Widget _buildWeatherContent() {
    final weather = _weatherData!;
    final city = _selectedCity!;
    return Column(
      children: [
        _buildCurrentWeatherCard(weather.current, city),
        if (weather.dailyForecast.length >= 2) ...[
          const SizedBox(height: 16),
          _buildForecastSection(weather.dailyForecast),
        ],
      ],
    );
  }

  Widget _buildCurrentWeatherCard(CurrentWeather current, City city) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // City name & location
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on, color: Colors.white70, size: 18),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(city.name,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.bold)),
                    Text(city.state,
                        style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 13)),
                  ],
                ),
              ),
              Text(
                weatherEmoji(current.weatherCode),
                style: const TextStyle(fontSize: 48),
              ),
            ],
          ),
          const SizedBox(height: 20),
          // Temperature
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${current.temperature.toStringAsFixed(1)}°C',
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 56,
                    fontWeight: FontWeight.w200,
                    height: 1),
              ),
            ],
          ),
          Text(
            weatherDescription(current.weatherCode),
            style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
                fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 20),
          // Details row
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDetailItem(
                  icon: Icons.thermostat,
                  label: 'Feels Like',
                  value: '${current.apparentTemperature.toStringAsFixed(1)}°C',
                ),
                _buildDetailDivider(),
                _buildDetailItem(
                  icon: Icons.water_drop,
                  label: 'Humidity',
                  value: '${current.relativeHumidity}%',
                ),
                _buildDetailDivider(),
                _buildDetailItem(
                  icon: Icons.air,
                  label: 'Wind',
                  value: '${current.windspeed.toStringAsFixed(1)} km/h',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem(
      {required IconData icon,
      required String label,
      required String value}) {
    return Column(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(height: 4),
        Text(value,
            style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600)),
        Text(label,
            style: TextStyle(
                color: Colors.white.withOpacity(0.6), fontSize: 11)),
      ],
    );
  }

  Widget _buildDetailDivider() {
    return Container(
        height: 40, width: 1, color: Colors.white.withOpacity(0.2));
  }

  Widget _buildForecastSection(List<DailyForecast> forecasts) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            'Next Day Forecast',
            style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5),
          ),
        ),
        // Show today + tomorrow
        ...forecasts.asMap().entries.map((entry) {
          final i = entry.key;
          final f = entry.value;
          final label = i == 0 ? 'Today' : 'Tomorrow';
          return _buildForecastCard(f, label);
        }),
      ],
    );
  }

  Widget _buildForecastCard(DailyForecast forecast, String label) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          // Day label + date
          SizedBox(
            width: 90,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15)),
                Text(formatDate(forecast.date),
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.6), fontSize: 11)),
              ],
            ),
          ),
          // Weather emoji + description
          Text(weatherEmoji(forecast.weatherCode),
              style: const TextStyle(fontSize: 28)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(weatherDescription(forecast.weatherCode),
                style: TextStyle(
                    color: Colors.white.withOpacity(0.8), fontSize: 13)),
          ),
          // Temp range
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${forecast.maxTemperature.toStringAsFixed(0)}° / ${forecast.minTemperature.toStringAsFixed(0)}°',
                style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15),
              ),
              Text(
                'Feels ${forecast.maxApparentTemperature.toStringAsFixed(0)}° / ${forecast.minApparentTemperature.toStringAsFixed(0)}°',
                style: TextStyle(
                    color: Colors.white.withOpacity(0.6), fontSize: 11),
              ),
              if (forecast.precipitationSum > 0)
                Text(
                  '💧 ${forecast.precipitationSum.toStringAsFixed(1)} mm',
                  style: TextStyle(
                      color: Colors.lightBlueAccent.withOpacity(0.9),
                      fontSize: 11),
                ),
            ],
          )
        ],
      ),
    );
  }
}
