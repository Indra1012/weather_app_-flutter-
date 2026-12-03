/// Plain Dart entity representing current weather conditions and daily summary.
class Weather {
  final String cityName;
  final double latitude;
  final double longitude;
  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final double windSpeed;
  final double pressure;
  final int weatherCode;
  final bool isDay;
  final double maxTemperature;
  final double minTemperature;
  final DateTime lastUpdated;

  const Weather({
    required this.cityName,
    required this.latitude,
    required this.longitude,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherCode,
    required this.isDay,
    required this.maxTemperature,
    required this.minTemperature,
    required this.lastUpdated,
  });

  Weather copyWith({
    String? cityName,
    double? latitude,
    double? longitude,
    double? temperature,
    double? apparentTemperature,
    int? humidity,
    double? windSpeed,
    double? pressure,
    int? weatherCode,
    bool? isDay,
    double? maxTemperature,
    double? minTemperature,
    DateTime? lastUpdated,
  }) {
    return Weather(
      cityName: cityName ?? this.cityName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      temperature: temperature ?? this.temperature,
      apparentTemperature: apparentTemperature ?? this.apparentTemperature,
      humidity: humidity ?? this.humidity,
      windSpeed: windSpeed ?? this.windSpeed,
      pressure: pressure ?? this.pressure,
      weatherCode: weatherCode ?? this.weatherCode,
      isDay: isDay ?? this.isDay,
      maxTemperature: maxTemperature ?? this.maxTemperature,
      minTemperature: minTemperature ?? this.minTemperature,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}
