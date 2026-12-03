import '../../../../core/error/failure.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/weather.dart';

/// Immutable UI state holding weather data, loading flags, failures, and search state.
class WeatherState {
  final Weather? weather;
  final bool isLoading;
  final bool isRefreshing;
  final Failure? failure;
  final bool isFromCache;
  final List<GeoLocation> searchResults;
  final bool isSearching;

  const WeatherState({
    this.weather,
    this.isLoading = false,
    this.isRefreshing = false,
    this.failure,
    this.isFromCache = false,
    this.searchResults = const [],
    this.isSearching = false,
  });

  factory WeatherState.initial() => const WeatherState(isLoading: true);

  WeatherState copyWith({
    Weather? weather,
    bool clearWeather = false,
    bool? isLoading,
    bool? isRefreshing,
    Failure? failure,
    bool clearFailure = false,
    bool? isFromCache,
    List<GeoLocation>? searchResults,
    bool? isSearching,
  }) {
    return WeatherState(
      weather: clearWeather ? null : (weather ?? this.weather),
      isLoading: isLoading ?? this.isLoading,
      isRefreshing: isRefreshing ?? this.isRefreshing,
      failure: clearFailure ? null : (failure ?? this.failure),
      isFromCache: isFromCache ?? this.isFromCache,
      searchResults: searchResults ?? this.searchResults,
      isSearching: isSearching ?? this.isSearching,
    );
  }
}
