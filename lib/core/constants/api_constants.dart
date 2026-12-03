/// API constants for Open-Meteo weather and geocoding services.
class ApiConstants {
  ApiConstants._();

  static const String geocodingBaseUrl = 'https://geocoding-api.open-meteo.com/v1';
  static const String forecastBaseUrl = 'https://api.open-meteo.com/v1';

  static const String geocodingSearchEndpoint = '$geocodingBaseUrl/search';
  static const String forecastEndpoint = '$forecastBaseUrl/forecast';

  static const int connectTimeoutMs = 10000;
  static const int receiveTimeoutMs = 10000;
  static const int defaultGeocodeCount = 5;

  static const String currentForecastFields =
      'temperature_2m,apparent_temperature,relative_humidity_2m,wind_speed_10m,weather_code,is_day,pressure_msl';

  static const String dailyForecastFields = 'temperature_2m_max,temperature_2m_min';
}
