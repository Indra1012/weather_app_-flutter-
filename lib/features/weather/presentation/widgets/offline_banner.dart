import 'package:flutter/material.dart';
import '../../../../core/utils/date_formatter.dart';

/// Banner displayed when weather data is loaded from local offline cache.
class OfflineBanner extends StatelessWidget {
  final DateTime cachedTime;

  const OfflineBanner({
    super.key,
    required this.cachedTime,
  });

  @override
  Widget build(BuildContext context) {
    final formattedTime = DateFormatter.formatTimeString(cachedTime);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      color: Colors.amber.shade700.withValues(alpha: 0.9),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, size: 16, color: Colors.white),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              'Offline mode — showing cached data from $formattedTime',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
