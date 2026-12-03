/// App-wide constants including storage keys, animation durations, and defaults.
class AppConstants {
  AppConstants._();

  static const String appName = 'SkyWatch Weather';

  // Storage Keys
  static const String keyLastWeatherJson = 'last_weather_json';
  static const String keyLastCityName = 'last_city_name';
  static const String keyLastCityLat = 'last_city_lat';
  static const String keyLastCityLon = 'last_city_lon';

  // Default values
  static const String defaultCityName = 'London';
  static const double defaultLatitude = 51.5074;
  static const double defaultLongitude = -0.1278;

  // Durations & Delays
  static const int splashDurationMs = 2000;
  static const int debounceDurationMs = 400;
}
