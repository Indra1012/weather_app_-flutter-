import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/weather_code_mapper.dart';
import '../providers/weather_providers.dart';
import '../providers/weather_state.dart';
import '../widgets/city_search_bar.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_skeleton.dart';
import '../widgets/offline_banner.dart';
import '../widgets/temperature_display.dart';
import '../widgets/weather_background.dart';
import '../widgets/weather_detail_tile.dart';
import '../widgets/weather_icon.dart';

/// Main weather screen supporting pull-to-refresh, city search, and failure banners.
class WeatherScreen extends ConsumerWidget {
  const WeatherScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(weatherNotifierProvider);
    final notifier = ref.read(weatherNotifierProvider.notifier);

    // Listen for refresh or secondary failures and display a SnackBar while preserving existing UI
    ref.listen<WeatherState>(weatherNotifierProvider, (previous, next) {
      if (next.failure != null && next.weather != null) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.failure!.message),
            backgroundColor: Colors.redAccent.shade700,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Retry',
              textColor: Colors.white,
              onPressed: () {
                notifier.refreshWeather();
              },
            ),
          ),
        );
        notifier.clearFailure();
      }
    });

    final weather = state.weather;

    // Initial Loading State (no weather available)
    if (state.isLoading && weather == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF1E293B),
        body: SafeArea(child: LoadingSkeleton()),
      );
    }

    // Initial Error State (no cached or existing weather)
    if (state.failure != null && weather == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1E293B),
        body: SafeArea(
          child: ErrorView(
            message: state.failure!.message,
            onRetry: () => notifier.loadInitialWeather(),
          ),
        ),
      );
    }

    // Success / Presentational State
    if (weather == null) {
      return Scaffold(
        backgroundColor: const Color(0xFF1E293B),
        body: SafeArea(
          child: ErrorView(
            message: 'No weather data found.',
            onRetry: () => notifier.loadInitialWeather(),
          ),
        ),
      );
    }

    final weatherInfo = WeatherCodeMapper.getInfo(weather.weatherCode, weather.isDay);

    return Scaffold(
      body: WeatherBackground(
        category: weatherInfo.category,
        isDay: weather.isDay,
        child: SafeArea(
          child: Stack(
            children: [
              RefreshIndicator(
                color: Colors.white,
                backgroundColor: const Color(0xFF1E293B),
                onRefresh: () async {
                  await notifier.refreshWeather();
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          if (state.isFromCache)
                            OfflineBanner(cachedTime: weather.lastUpdated),
                          CitySearchBar(
                            suggestions: state.searchResults,
                            isSearching: state.isSearching,
                            onChanged: (query) => notifier.searchCities(query),
                            onSelectLocation: (loc) => notifier.selectLocation(loc),
                            onUseCurrentLocation: () => notifier.useCurrentLocation(),
                          ),
                          const SizedBox(height: 20),
                          WeatherIcon(iconData: weatherInfo.iconData),
                          const SizedBox(height: 16),
                          TemperatureDisplay(
                            cityName: weather.cityName,
                            temperature: weather.temperature,
                            conditionText: weatherInfo.description,
                            maxTemperature: weather.maxTemperature,
                            minTemperature: weather.minTemperature,
                          ),
                          const SizedBox(height: 28),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                            child: GridView.count(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 1.4,
                              children: [
                                WeatherDetailTile(
                                  icon: Icons.thermostat,
                                  label: 'FEELS LIKE',
                                  value: '${weather.apparentTemperature.round()}°',
                                ),
                                WeatherDetailTile(
                                  icon: Icons.water_drop,
                                  label: 'HUMIDITY',
                                  value: '${weather.humidity}%',
                                ),
                                WeatherDetailTile(
                                  icon: Icons.air,
                                  label: 'WIND',
                                  value: '${weather.windSpeed.round()} km/h',
                                ),
                                WeatherDetailTile(
                                  icon: Icons.compress,
                                  label: 'PRESSURE',
                                  value: '${weather.pressure.round()} hPa',
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Last updated at ${DateFormatter.formatTimeString(weather.lastUpdated)}',
                            style: const TextStyle(
                              color: Colors.white60,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 32),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isRefreshing)
                const Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: LinearProgressIndicator(
                    backgroundColor: Colors.transparent,
                    color: Colors.white,
                    minHeight: 3,
                  ),
                ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.small(
        heroTag: 'refresh_fab',
        backgroundColor: Colors.white.withValues(alpha: 0.3),
        elevation: 0,
        onPressed: () => notifier.refreshWeather(),
        child: const Icon(Icons.refresh, color: Colors.white),
      ),
    );
  }
}
