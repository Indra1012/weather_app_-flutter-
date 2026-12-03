import '../entities/geo_location.dart';
import '../entities/weather.dart';

/// Abstract contract for weather domain operations.
abstract class WeatherRepository {
  /// Fetches weather for given coordinates and city name.
  Future<Weather> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    required String cityName,
  });

  /// Searches for a city by name and fetches weather for top match.
  Future<Weather> getWeatherByCity(String cityName);

  /// Searches city suggestions matching [query].
  Future<List<GeoLocation>> searchCities(String query);

  /// Gets cached weather from local storage.
  Future<Weather?> getCachedWeather();

  /// Saves weather to local storage.
  Future<void> cacheWeather(Weather weather);

  /// Obtains current GPS location and returns GeoLocation.
  Future<GeoLocation> getCurrentLocation();
}
