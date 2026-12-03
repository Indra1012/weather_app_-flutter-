import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/theme/weather_gradients.dart';
import 'package:weather_app/core/utils/weather_code_mapper.dart';

void main() {
  group('WeatherCodeMapper', () {
    test('maps WMO code 0 to Clear sky', () {
      final info = WeatherCodeMapper.getInfo(0, true);
      expect(info.description, equals('Clear sky'));
      expect(info.category, equals(WeatherCategory.clear));
      expect(info.iconData, equals(Icons.wb_sunny));
    });

    test('maps WMO code 0 at night to night icon', () {
      final info = WeatherCodeMapper.getInfo(0, false);
      expect(info.description, equals('Clear sky'));
      expect(info.iconData, equals(Icons.nights_stay));
    });

    test('maps WMO code 63 to Moderate Rain', () {
      final info = WeatherCodeMapper.getInfo(63, true);
      expect(info.description, equals('Moderate Rain'));
      expect(info.category, equals(WeatherCategory.rain));
    });

    test('maps WMO code 95 to Thunderstorm', () {
      final info = WeatherCodeMapper.getInfo(95, true);
      expect(info.description, equals('Thunderstorm'));
      expect(info.category, equals(WeatherCategory.thunderstorm));
    });

    test('maps unknown WMO code to fallback Unknown', () {
      final info = WeatherCodeMapper.getInfo(999, true);
      expect(info.description, equals('Unknown'));
      expect(info.category, equals(WeatherCategory.clear));
    });
  });
}
