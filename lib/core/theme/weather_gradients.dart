import 'package:flutter/material.dart';

/// Provides dynamic background gradients based on weather condition and time of day.
enum WeatherCategory { clear, cloudy, rain, snow, thunderstorm, fog }

class WeatherGradients {
  WeatherGradients._();

  static LinearGradient getGradient(WeatherCategory category, bool isDay) {
    if (!isDay) {
      return const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          Color(0xFF0F2027),
          Color(0xFF203A43),
          Color(0xFF2C5364),
        ],
      );
    }

    switch (category) {
      case WeatherCategory.clear:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF4A90E2),
            Color(0xFF50E3C2),
          ],
        );
      case WeatherCategory.cloudy:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF616161),
            Color(0xFF9BC53D),
            Color(0xFF424242),
          ],
        );
      case WeatherCategory.rain:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF3A6073),
            Color(0xFF16222A),
          ],
        );
      case WeatherCategory.snow:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF83A4D4),
            Color(0xFFB6FBFF),
          ],
        );
      case WeatherCategory.thunderstorm:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF141E30),
            Color(0xFF243B55),
          ],
        );
      case WeatherCategory.fog:
        return const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF757F9A),
            Color(0xD3D7D6D6),
          ],
        );
    }
  }
}
