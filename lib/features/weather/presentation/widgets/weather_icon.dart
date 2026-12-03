import 'package:flutter/material.dart';

/// Styled container displaying the weather condition icon.
class WeatherIcon extends StatelessWidget {
  final IconData iconData;
  final double size;

  const WeatherIcon({
    super.key,
    required this.iconData,
    this.size = 96,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Icon(
        iconData,
        size: size,
        color: Colors.white,
      ),
    );
  }
}
