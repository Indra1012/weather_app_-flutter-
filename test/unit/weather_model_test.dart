import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/data/models/weather_model.dart';

void main() {
  group('WeatherModel', () {
    test('parses Open-Meteo JSON payload correctly', () {
      final json = {
        'latitude': 51.5,
        'longitude': -0.12,
        'current': {
          'temperature_2m': 18.5,
          'apparent_temperature': 17.2,
          'relative_humidity_2m': 65,
          'wind_speed_10m': 14.2,
          'weather_code': 3,
          'is_day': 1,
          'pressure_msl': 1015.4,
        },
        'daily': {
          'temperature_2m_max': [21.0],
          'temperature_2m_min': [12.5],
        },
      };

      final model = WeatherModel.fromOpenMeteoJson(json, 'London');

      expect(model.cityName, equals('London'));
      expect(model.temperature, equals(18.5));
      expect(model.apparentTemperature, equals(17.2));
      expect(model.humidity, equals(65));
      expect(model.windSpeed, equals(14.2));
      expect(model.weatherCode, equals(3));
      expect(model.isDay, isTrue);
      expect(model.pressure, equals(1015.4));
      expect(model.maxTemperature, equals(21.0));
      expect(model.minTemperature, equals(12.5));
    });

    test('serializes to cache JSON and back seamlessly', () {
      final now = DateTime.now();
      final original = WeatherModel(
        cityName: 'Tokyo',
        latitude: 35.6762,
        longitude: 139.6503,
        temperature: 22.0,
        apparentTemperature: 21.0,
        humidity: 50,
        windSpeed: 10.0,
        pressure: 1012.0,
        weatherCode: 0,
        isDay: true,
        maxTemperature: 25.0,
        minTemperature: 18.0,
        lastUpdated: now,
      );

      final cachedJson = original.toJson();
      final restored = WeatherModel.fromCacheJson(cachedJson);

      expect(restored.cityName, equals('Tokyo'));
      expect(restored.temperature, equals(22.0));
      expect(restored.humidity, equals(50));
      expect(restored.isDay, isTrue);
      expect(restored.lastUpdated.toIso8601String(), equals(now.toIso8601String()));
    });
  });
}
