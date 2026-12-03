import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../models/location_model.dart';
import '../models/weather_model.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherModel> fetchWeather({
    required double latitude,
    required double longitude,
    required String cityName,
  });

  Future<List<LocationModel>> searchCities(String query);

  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  });
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;

  WeatherRemoteDataSourceImpl({required this.dio});

  @override
  Future<WeatherModel> fetchWeather({
    required double latitude,
    required double longitude,
    required String cityName,
  }) async {
    final response = await dio.get(
      ApiConstants.forecastEndpoint,
      queryParameters: {
        'latitude': latitude,
        'longitude': longitude,
        'current': ApiConstants.currentForecastFields,
        'daily': ApiConstants.dailyForecastFields,
        'timezone': 'auto',
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      return WeatherModel.fromOpenMeteoJson(
        response.data as Map<String, dynamic>,
        cityName,
      );
    } else {
      throw DioException(
        requestOptions: response.requestOptions,
        response: response,
        type: DioExceptionType.badResponse,
      );
    }
  }

  @override
  Future<List<LocationModel>> searchCities(String query) async {
    final response = await dio.get(
      ApiConstants.geocodingSearchEndpoint,
      queryParameters: {
        'name': query,
        'count': ApiConstants.defaultGeocodeCount,
      },
    );

    if (response.statusCode == 200 && response.data != null) {
      final data = response.data as Map<String, dynamic>;
      final results = data['results'] as List?;
      if (results == null || results.isEmpty) {
        return [];
      }
      return results
          .map((item) => LocationModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }

  @override
  Future<String?> reverseGeocode({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final response = await dio.get(
        'https://api.bigdatacloud.net/data/reverse-geocode-client',
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'localityLanguage': 'en',
        },
      );
      if (response.statusCode == 200 && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        final city = data['city'] as String?;
        final locality = data['locality'] as String?;
        final principalSubdivision = data['principalSubdivision'] as String?;

        if (city != null && city.isNotEmpty) return city;
        if (locality != null && locality.isNotEmpty) return locality;
        if (principalSubdivision != null && principalSubdivision.isNotEmpty) {
          return principalSubdivision;
        }
      }
    } catch (_) {
      // Return null on reverse geocode error
    }
    return null;
  }
}
