import 'package:latlong2/latlong.dart';

/// Standardized Pakistan city dropdown options used in Create Account and Edit Profile.
const List<String> kPakistanCities = [
  'Islamabad',
  'Rawalpindi',
  'Lahore',
  'Karachi',
  'Peshawar',
  'Quetta',
  'Multan',
  'Faisalabad',
  'Sialkot',
  'Hyderabad',
  'Gujranwala',
  'Abbottabad',
  'Other',
];

/// Fallback coordinates when GPS permission is denied or disabled (prevents map crashes).
const Map<String, LatLng> kCityCoordinates = {
  'Islamabad': LatLng(33.6844, 73.0479),
  'Rawalpindi': LatLng(33.5651, 73.0169),
  'Lahore': LatLng(31.5204, 74.3587),
  'Karachi': LatLng(24.8607, 67.0011),
  'Peshawar': LatLng(34.0151, 71.5249),
  'Quetta': LatLng(30.1798, 66.9750),
  'Multan': LatLng(30.1575, 71.5249),
  'Faisalabad': LatLng(31.4504, 73.1350),
  'Sialkot': LatLng(32.4945, 74.5229),
  'Hyderabad': LatLng(25.3960, 68.3578),
  'Gujranwala': LatLng(32.1877, 74.1945),
  'Abbottabad': LatLng(34.1688, 73.2215),
  'Other': LatLng(33.6844, 73.0479),
};

LatLng fallbackCityLatLng(String? city) {
  if (city == null || city.trim().isEmpty) {
    return kCityCoordinates['Islamabad']!;
  }
  return kCityCoordinates[city.trim()] ?? kCityCoordinates['Islamabad']!;
}
