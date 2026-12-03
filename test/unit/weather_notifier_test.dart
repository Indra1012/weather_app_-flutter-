import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/failure.dart';
import 'package:weather_app/features/weather/domain/entities/geo_location.dart';
import 'package:weather_app/features/weather/domain/entities/weather.dart';
import 'package:weather_app/features/weather/domain/repositories/weather_repository.dart';
import 'package:weather_app/features/weather/presentation/providers/weather_providers.dart';

class FakeWeatherRepository implements WeatherRepository {
  Weather? mockWeather;
  Failure? shouldFailWith;

  @override
  Future<Weather> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    required String cityName,
  }) async {
    if (shouldFailWith != null) {
      throw shouldFailWith!;
    }
    return mockWeather!;
  }

  @override
  Future<Weather> getWeatherByCity(String cityName) async {
    if (shouldFailWith != null) {
      throw shouldFailWith!;
    }
    return mockWeather!;
  }

  @override
  Future<List<GeoLocation>> searchCities(String query) async => [];

  @override
  Future<Weather?> getCachedWeather() async => null;

  @override
  Future<void> cacheWeather(Weather weather) async {}

  @override
  Future<GeoLocation> getCurrentLocation() async {
    return const GeoLocation(name: 'Fake Location', latitude: 0, longitude: 0);
  }
}

void main() {
  late FakeWeatherRepository fakeRepository;
  late ProviderContainer container;

  final initialTestWeather = Weather(
    cityName: 'London',
    latitude: 51.5074,
    longitude: -0.1278,
    temperature: 15.0,
    apparentTemperature: 14.0,
    humidity: 70,
    windSpeed: 10.0,
    pressure: 1013.0,
    weatherCode: 1,
    isDay: true,
    maxTemperature: 18.0,
    minTemperature: 12.0,
    lastUpdated: DateTime.now(),
  );

  setUp(() {
    fakeRepository = FakeWeatherRepository();
    fakeRepository.mockWeather = initialTestWeather;

    container = ProviderContainer(
      overrides: [
        weatherRepositoryProvider.overrideWithValue(fakeRepository),
      ],
    );
  });

  tearDown(() {
    container.dispose();
  });

  test('refreshWeather preserves previous weather data when refresh fails', () async {
    final notifier = container.read(weatherNotifierProvider.notifier);

    // Initial successful load
    await notifier.loadInitialWeather();
    var state = container.read(weatherNotifierProvider);

    expect(state.weather, equals(initialTestWeather));
    expect(state.failure, isNull);

    // Configure repository to fail on refresh
    fakeRepository.shouldFailWith = const NoInternetFailure();

    // Trigger refresh
    await notifier.refreshWeather();
    state = container.read(weatherNotifierProvider);

    // Assert previous data is retained and failure is captured
    expect(state.weather, equals(initialTestWeather), reason: 'Previous weather data must remain');
    expect(state.isRefreshing, isFalse);
    expect(state.failure, isA<NoInternetFailure>());
  });
}
