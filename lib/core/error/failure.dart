/// Sealed class hierarchy representing typed application failures.
sealed class Failure {
  final String message;
  const Failure(this.message);
}

class NoInternetFailure extends Failure {
  const NoInternetFailure([super.message = 'No internet connection. Please check your network.']);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure([super.message = 'Request timed out. Please try again.']);
}

class CityNotFoundFailure extends Failure {
  final String cityName;
  const CityNotFoundFailure(this.cityName)
      : super('No weather data found for "$cityName". Please check the spelling.');
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Too many requests. Please wait a moment and try again.']);
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure({this.statusCode, String? message})
      : super(message ?? 'Server error occurred (${statusCode ?? "unknown"}).');
}

class LocationPermissionFailure extends Failure {
  const LocationPermissionFailure([super.message = 'Location permission was denied.']);
}

class LocationServiceFailure extends Failure {
  const LocationServiceFailure([super.message = 'Location services are disabled on your device.']);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'An unexpected error occurred. Please try again.']);
}
