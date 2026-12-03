import 'package:dio/dio.dart';
import '../constants/api_constants.dart';

/// Configured [Dio] HTTP client instance.
class DioClient {
  late final Dio _dio;

  DioClient({Dio? dio}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            connectTimeout: const Duration(milliseconds: ApiConstants.connectTimeoutMs),
            receiveTimeout: const Duration(milliseconds: ApiConstants.receiveTimeoutMs),
            sendTimeout: const Duration(milliseconds: ApiConstants.connectTimeoutMs),
            headers: {'Content-Type': 'application/json'},
          ),
        );
  }

  Dio get dio => _dio;
}
