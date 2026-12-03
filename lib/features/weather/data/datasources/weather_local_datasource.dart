import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/weather_model.dart';

abstract class WeatherLocalDataSource {
  Future<WeatherModel?> getCachedWeather();
  Future<void> cacheWeather(WeatherModel weather);
}

class WeatherLocalDataSourceImpl implements WeatherLocalDataSource {
  final SharedPreferences prefs;

  WeatherLocalDataSourceImpl({required this.prefs});

  @override
  Future<WeatherModel?> getCachedWeather() async {
    final jsonString = prefs.getString(AppConstants.keyLastWeatherJson);
    if (jsonString == null || jsonString.isEmpty) {
      return null;
    }
    try {
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      return WeatherModel.fromCacheJson(jsonMap);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheWeather(WeatherModel weather) async {
    final jsonString = jsonEncode(weather.toJson());
    await prefs.setString(AppConstants.keyLastWeatherJson, jsonString);
    await prefs.setString(AppConstants.keyLastCityName, weather.cityName);
    await prefs.setDouble(AppConstants.keyLastCityLat, weather.latitude);
    await prefs.setDouble(AppConstants.keyLastCityLon, weather.longitude);
  }
}
