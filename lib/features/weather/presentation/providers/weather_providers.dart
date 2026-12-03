import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/failure.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/weather_local_datasource.dart';
import '../../data/datasources/weather_remote_datasource.dart';
import '../../data/repositories/weather_repository_impl.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/repositories/weather_repository.dart';
import 'weather_state.dart';

/// Provider for [SharedPreferences]. Must be overridden in ProviderScope.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden in main()');
});

/// Provider for HTTP DioClient.
final dioClientProvider = Provider<DioClient>((ref) {
  return DioClient();
});

/// Remote data source provider.
final weatherRemoteDataSourceProvider = Provider<WeatherRemoteDataSource>((ref) {
  final dioClient = ref.watch(dioClientProvider);
  return WeatherRemoteDataSourceImpl(dio: dioClient.dio);
});

/// Local data source provider.
final weatherLocalDataSourceProvider = Provider<WeatherLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return WeatherLocalDataSourceImpl(prefs: prefs);
});

/// Repository provider.
final weatherRepositoryProvider = Provider<WeatherRepository>((ref) {
  return WeatherRepositoryImpl(
    remoteDataSource: ref.watch(weatherRemoteDataSourceProvider),
    localDataSource: ref.watch(weatherLocalDataSourceProvider),
  );
});

/// Riverpod Notifier managing application weather state.
class WeatherNotifier extends Notifier<WeatherState> {
  @override
  WeatherState build() {
    return WeatherState.initial();
  }

  WeatherRepository get _repository => ref.read(weatherRepositoryProvider);

  /// Initializes weather data by checking cache first then triggering a refresh.
  Future<void> loadInitialWeather() async {
    // 1. Try loading cache
    final cached = await _repository.getCachedWeather();
    if (cached != null) {
      state = state.copyWith(
        weather: cached,
        isLoading: false,
        isFromCache: true,
        clearFailure: true,
      );
      // Background refresh
      await refreshWeather();
      return;
    }

    // 2. No cache - fetch default city (London)
    state = state.copyWith(isLoading: true, clearFailure: true);
    await _fetchCityWeather(AppConstants.defaultCityName);
  }

  /// Refreshes weather data without clearing existing data.
  Future<void> refreshWeather() async {
    final current = state.weather;
    if (current == null) {
      await loadInitialWeather();
      return;
    }

    state = state.copyWith(isRefreshing: true, clearFailure: true);
    try {
      final updated = await _repository.getWeatherByCoordinates(
        latitude: current.latitude,
        longitude: current.longitude,
        cityName: current.cityName,
      );
      state = state.copyWith(
        weather: updated,
        isRefreshing: false,
        isFromCache: false,
        clearFailure: true,
      );
    } on Failure catch (failure) {
      state = state.copyWith(
        isRefreshing: false,
        failure: failure,
      );
    } catch (e) {
      state = state.copyWith(
        isRefreshing: false,
        failure: UnknownFailure(e.toString()),
      );
    }
  }

  /// Selects a new location and fetches weather.
  Future<void> selectLocation(GeoLocation location) async {
    state = state.copyWith(
      isLoading: true,
      searchResults: [],
      isSearching: false,
      clearFailure: true,
    );
    try {
      final weather = await _repository.getWeatherByCoordinates(
        latitude: location.latitude,
        longitude: location.longitude,
        cityName: location.name,
      );
      state = state.copyWith(
        weather: weather,
        isLoading: false,
        isFromCache: false,
        clearFailure: true,
      );
    } on Failure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        failure: failure,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: UnknownFailure(e.toString()),
      );
    }
  }

  /// Fetches weather for a city by name.
  Future<void> searchAndSelectCity(String cityName) async {
    if (cityName.trim().isEmpty) return;
    state = state.copyWith(
      isLoading: true,
      searchResults: [],
      isSearching: false,
      clearFailure: true,
    );
    await _fetchCityWeather(cityName);
  }

  Future<void> _fetchCityWeather(String cityName) async {
    try {
      final weather = await _repository.getWeatherByCity(cityName);
      state = state.copyWith(
        weather: weather,
        isLoading: false,
        isFromCache: false,
        clearFailure: true,
      );
    } on Failure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        failure: failure,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: UnknownFailure(e.toString()),
      );
    }
  }

  /// Searches for city suggestions for auto-complete.
  Future<void> searchCities(String query) async {
    if (query.trim().isEmpty) {
      state = state.copyWith(searchResults: [], isSearching: false);
      return;
    }
    state = state.copyWith(isSearching: true);
    try {
      final results = await _repository.searchCities(query);
      state = state.copyWith(searchResults: results, isSearching: false);
    } catch (_) {
      state = state.copyWith(searchResults: [], isSearching: false);
    }
  }

  /// Clears active search suggestions.
  void clearSearch() {
    state = state.copyWith(searchResults: [], isSearching: false);
  }

  /// Uses current GPS position to load weather.
  Future<void> useCurrentLocation() async {
    state = state.copyWith(isLoading: true, clearFailure: true);
    try {
      final location = await _repository.getCurrentLocation();
      final weather = await _repository.getWeatherByCoordinates(
        latitude: location.latitude,
        longitude: location.longitude,
        cityName: location.name,
      );
      state = state.copyWith(
        weather: weather,
        isLoading: false,
        isFromCache: false,
        clearFailure: true,
      );
    } on Failure catch (failure) {
      state = state.copyWith(
        isLoading: false,
        failure: failure,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        failure: UnknownFailure(e.toString()),
      );
    }
  }

  /// Clears failure banner/snackbar state after user dismisses or acknowledges it.
  void clearFailure() {
    state = state.copyWith(clearFailure: true);
  }
}

/// Provider exposing [WeatherNotifier].
final weatherNotifierProvider =
    NotifierProvider<WeatherNotifier, WeatherState>(WeatherNotifier.new);
