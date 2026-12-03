import '../../domain/entities/weather.dart';

/// Weather model with JSON serialization support.
class WeatherModel extends Weather {
  const WeatherModel({
    required super.cityName,
    required super.latitude,
    required super.longitude,
    required super.temperature,
    required super.apparentTemperature,
    required super.humidity,
    required super.windSpeed,
    required super.pressure,
    required super.weatherCode,
    required super.isDay,
    required super.maxTemperature,
    required super.minTemperature,
    required super.lastUpdated,
  });

  /// Factory constructor for parsing Open-Meteo Forecast API response.
  factory WeatherModel.fromOpenMeteoJson(Map<String, dynamic> json, String cityName) {
    final current = json['current'] as Map<String, dynamic>? ?? {};
    final daily = json['daily'] as Map<String, dynamic>? ?? {};

    final maxTempList = (daily['temperature_2m_max'] as List?)?.cast<num>() ?? [];
    final minTempList = (daily['temperature_2m_min'] as List?)?.cast<num>() ?? [];

    final double temp = (current['temperature_2m'] as num?)?.toDouble() ?? 0.0;
    final double maxTemp = maxTempList.isNotEmpty ? maxTempList.first.toDouble() : temp;
    final double minTemp = minTempList.isNotEmpty ? minTempList.first.toDouble() : temp;

    final isDayInt = (current['is_day'] as num?)?.toInt() ?? 1;

    return WeatherModel(
      cityName: cityName,
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      temperature: temp,
      apparentTemperature: (current['apparent_temperature'] as num?)?.toDouble() ?? temp,
      humidity: (current['relative_humidity_2m'] as num?)?.toInt() ?? 0,
      windSpeed: (current['wind_speed_10m'] as num?)?.toDouble() ?? 0.0,
      pressure: (current['pressure_msl'] as num?)?.toDouble() ?? 1013.25,
      weatherCode: (current['weather_code'] as num?)?.toInt() ?? 0,
      isDay: isDayInt == 1,
      maxTemperature: maxTemp,
      minTemperature: minTemp,
      lastUpdated: DateTime.now(),
    );
  }

  /// Converts model to JSON map for local cache storage.
  Map<String, dynamic> toJson() {
    return {
      'cityName': cityName,
      'latitude': latitude,
      'longitude': longitude,
      'temperature': temperature,
      'apparentTemperature': apparentTemperature,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'pressure': pressure,
      'weatherCode': weatherCode,
      'isDay': isDay,
      'maxTemperature': maxTemperature,
      'minTemperature': minTemperature,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Restores model from cached JSON map.
  factory WeatherModel.fromCacheJson(Map<String, dynamic> json) {
    return WeatherModel(
      cityName: json['cityName'] as String? ?? 'Unknown',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      temperature: (json['temperature'] as num?)?.toDouble() ?? 0.0,
      apparentTemperature: (json['apparentTemperature'] as num?)?.toDouble() ?? 0.0,
      humidity: (json['humidity'] as num?)?.toInt() ?? 0,
      windSpeed: (json['windSpeed'] as num?)?.toDouble() ?? 0.0,
      pressure: (json['pressure'] as num?)?.toDouble() ?? 1013.25,
      weatherCode: (json['weatherCode'] as num?)?.toInt() ?? 0,
      isDay: json['isDay'] as bool? ?? true,
      maxTemperature: (json['maxTemperature'] as num?)?.toDouble() ?? 0.0,
      minTemperature: (json['minTemperature'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.tryParse(json['lastUpdated'] as String) ?? DateTime.now()
          : DateTime.now(),
    );
  }
}
