/// Plain Dart entity representing a geographic search result.
class GeoLocation {
  final String name;
  final double latitude;
  final double longitude;
  final String? country;
  final String? admin1;

  const GeoLocation({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
    this.admin1,
  });

  String get displayName {
    final parts = [name];
    if (admin1 != null && admin1!.isNotEmpty && admin1 != name) {
      parts.add(admin1!);
    }
    if (country != null && country!.isNotEmpty) {
      parts.add(country!);
    }
    return parts.join(', ');
  }
}
