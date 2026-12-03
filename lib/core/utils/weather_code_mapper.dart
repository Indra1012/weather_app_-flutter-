import 'package:flutter/material.dart';
import '../theme/weather_gradients.dart';

/// Info class holding presentation details for a WMO weather code.
class WeatherInfo {
  final String description;
  final IconData iconData;
  final WeatherCategory category;

  const WeatherInfo({
    required this.description,
    required this.iconData,
    required this.category,
  });
}

/// Mapper converting WMO Weather Interpretation Codes (0-99)
/// into user-friendly description strings, Material Icons, and background categories.
class WeatherCodeMapper {
  WeatherCodeMapper._();

  static WeatherInfo getInfo(int code, bool isDay) {
    switch (code) {
      case 0:
        return WeatherInfo(
          description: 'Clear sky',
          iconData: isDay ? Icons.wb_sunny : Icons.nights_stay,
          category: WeatherCategory.clear,
        );
      case 1:
        return WeatherInfo(
          description: 'Mainly clear',
          iconData: isDay ? Icons.wb_sunny_outlined : Icons.nights_stay_outlined,
          category: WeatherCategory.clear,
        );
      case 2:
        return WeatherInfo(
          description: 'Partly cloudy',
          iconData: isDay ? Icons.wb_cloudy : Icons.cloud_queue,
          category: WeatherCategory.cloudy,
        );
      case 3:
        return const WeatherInfo(
          description: 'Overcast',
          iconData: Icons.cloud,
          category: WeatherCategory.cloudy,
        );
      case 45:
      case 48:
        return const WeatherInfo(
          description: 'Foggy',
          iconData: Icons.cloud_outlined,
          category: WeatherCategory.fog,
        );
      case 51:
      case 53:
      case 55:
        return const WeatherInfo(
          description: 'Drizzle',
          iconData: Icons.grain,
          category: WeatherCategory.rain,
        );
      case 56:
      case 57:
        return const WeatherInfo(
          description: 'Freezing Drizzle',
          iconData: Icons.ac_unit,
          category: WeatherCategory.snow,
        );
      case 61:
        return const WeatherInfo(
          description: 'Slight Rain',
          iconData: Icons.water_drop_outlined,
          category: WeatherCategory.rain,
        );
      case 63:
        return const WeatherInfo(
          description: 'Moderate Rain',
          iconData: Icons.water_drop,
          category: WeatherCategory.rain,
        );
      case 65:
        return const WeatherInfo(
          description: 'Heavy Rain',
          iconData: Icons.umbrella,
          category: WeatherCategory.rain,
        );
      case 66:
      case 67:
        return const WeatherInfo(
          description: 'Freezing Rain',
          iconData: Icons.ac_unit,
          category: WeatherCategory.snow,
        );
      case 71:
      case 73:
      case 75:
      case 77:
        return const WeatherInfo(
          description: 'Snowfall',
          iconData: Icons.ac_unit,
          category: WeatherCategory.snow,
        );
      case 80:
      case 81:
      case 82:
        return const WeatherInfo(
          description: 'Rain Showers',
          iconData: Icons.grain,
          category: WeatherCategory.rain,
        );
      case 85:
      case 86:
        return const WeatherInfo(
          description: 'Snow Showers',
          iconData: Icons.ac_unit,
          category: WeatherCategory.snow,
        );
      case 95:
        return const WeatherInfo(
          description: 'Thunderstorm',
          iconData: Icons.thunderstorm,
          category: WeatherCategory.thunderstorm,
        );
      case 96:
      case 99:
        return const WeatherInfo(
          description: 'Thunderstorm with Hail',
          iconData: Icons.thunderstorm,
          category: WeatherCategory.thunderstorm,
        );
      default:
        return WeatherInfo(
          description: 'Unknown',
          iconData: isDay ? Icons.wb_sunny : Icons.nights_stay,
          category: WeatherCategory.clear,
        );
    }
  }
}
