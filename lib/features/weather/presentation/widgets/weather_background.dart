import 'package:flutter/material.dart';
import '../../../../core/theme/weather_gradients.dart';

/// Container that renders a dynamic background gradient corresponding to weather conditions.
class WeatherBackground extends StatelessWidget {
  final WeatherCategory category;
  final bool isDay;
  final Widget child;

  const WeatherBackground({
    super.key,
    required this.category,
    required this.isDay,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 600),
      decoration: BoxDecoration(
        gradient: WeatherGradients.getGradient(category, isDay),
      ),
      child: child,
    );
  }
}
