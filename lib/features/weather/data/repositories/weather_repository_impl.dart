import 'dart:io';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/error/failure.dart';
import '../../domain/entities/geo_location.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_local_datasource.dart';
import '../datasources/weather_remote_datasource.dart';
import '../models/weather_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;
  final WeatherLocalDataSource localDataSource;

  WeatherRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Weather> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
    required String cityName,
  }) async {
    try {
      final weatherModel = await remoteDataSource.fetchWeather(
        latitude: latitude,
        longitude: longitude,
        cityName: cityName,
      );
      await cacheWeather(weatherModel);
      return weatherModel;
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on SocketException {
      throw const NoInternetFailure();
    } catch (e) {
      if (e is Failure) rethrow;
      throw UnknownFailure(e.toString());
    }
  }

  @override
  Future<Weather> getWeatherByCity(String cityName) async {
    try {
      final locations = await remoteDataSource.searchCities(cityName);
      if (locations.isEmpty) {
        throw CityNotFoundFailure(cityName);
      }
      final topLocation = locations.first;
      return await getWeatherByCoordinates(
        latitude: topLocation.latitude,
        longitude: topLocation.longitude,
        cityName: topLocation.name,
      );
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on SocketException {
      throw const NoInternetFailure();
    } catch (e) {
      if (e is Failure) rethrow;
      throw UnknownFailure(e.toString());
    }
  }

  @override
  Future<List<GeoLocation>> searchCities(String query) async {
    if (query.trim().isEmpty) return [];
    try {
      return await remoteDataSource.searchCities(query);
    } on DioException catch (e) {
      throw _mapDioException(e);
    } on SocketException {
      throw const NoInternetFailure();
    } catch (e) {
      if (e is Failure) rethrow;
      throw UnknownFailure(e.toString());
    }
  }

  @override
  Future<Weather?> getCachedWeather() async {
    try {
      return await localDataSource.getCachedWeather();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> cacheWeather(Weather weather) async {
    try {
      final weatherModel = weather is WeatherModel
          ? weather
          : WeatherModel(
              cityName: weather.cityName,
              latitude: weather.latitude,
              longitude: weather.longitude,
              temperature: weather.temperature,
              apparentTemperature: weather.apparentTemperature,
              humidity: weather.humidity,
              windSpeed: weather.windSpeed,
              pressure: weather.pressure,
              weatherCode: weather.weatherCode,
              isDay: weather.isDay,
              maxTemperature: weather.maxTemperature,
              minTemperature: weather.minTemperature,
              lastUpdated: weather.lastUpdated,
            );
      await localDataSource.cacheWeather(weatherModel);
    } catch (_) {
      // Ignore cache write failures silently
    }
  }

  @override
  Future<GeoLocation> getCurrentLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServiceFailure(
        'Location services are disabled. Please turn on GPS in your device settings.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        throw const LocationPermissionFailure('Location permission was denied.');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionFailure(
        'Location permission is permanently denied. Please enable it in system settings.',
      );
    }

    Position? position;
    try {
      position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 8),
      );
    } catch (_) {
      try {
        position = await Geolocator.getLastKnownPosition();
      } catch (_) {
        position = null;
      }
    }

    if (position == null) {
      throw const LocationServiceFailure(
        'Unable to determine current GPS position. Please check your GPS hardware or try again.',
      );
    }

    String cityName = 'My Location';
    try {
      final reverseCity = await remoteDataSource.reverseGeocode(
        latitude: position.latitude,
        longitude: position.longitude,
      );
      if (reverseCity != null && reverseCity.isNotEmpty) {
        cityName = reverseCity;
      }
    } catch (_) {
      // Fall back to 'My Location'
    }

    return GeoLocation(
      name: cityName,
      latitude: position.latitude,
      longitude: position.longitude,
    );
  }

  Failure _mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const TimeoutFailure();
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        if (statusCode == 429) {
          return const RateLimitFailure();
        } else if (statusCode != null && statusCode >= 500) {
          return ServerFailure(statusCode: statusCode);
        }
        return ServerFailure(statusCode: statusCode, message: 'HTTP Error $statusCode');
      case DioExceptionType.connectionError:
        return const NoInternetFailure();
      case DioExceptionType.cancel:
        return const UnknownFailure('Request was cancelled.');
      case DioExceptionType.unknown:
      default:
        if (e.error is SocketException) {
          return const NoInternetFailure();
        }
        return UnknownFailure(e.message ?? 'Network connection error');
    }
  }
}
