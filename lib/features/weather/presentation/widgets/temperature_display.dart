import 'package:flutter/material.dart';

/// Renders the main city title, large current temperature, condition text, and high/low range.
class TemperatureDisplay extends StatelessWidget {
  final String cityName;
  final double temperature;
  final String conditionText;
  final double maxTemperature;
  final double minTemperature;

  const TemperatureDisplay({
    super.key,
    required this.cityName,
    required this.temperature,
    required this.conditionText,
    required this.maxTemperature,
    required this.minTemperature,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          cityName,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${temperature.round()}°',
          style: const TextStyle(
            fontSize: 84,
            fontWeight: FontWeight.w200,
            color: Colors.white,
            height: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          conditionText,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: Colors.white70,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'H: ${maxTemperature.round()}°',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
            const SizedBox(width: 16),
            Text(
              'L: ${minTemperature.round()}°',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      ],
    );
  }
}
